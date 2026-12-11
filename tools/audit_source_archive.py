"""Static, non-executing source archive survey. No extraction or imported code execution."""
import argparse, collections, ctypes, hashlib, io, json, re, struct, zipfile
from defusedxml.ElementTree import iterparse
from pathlib import Path, PurePosixPath
import lz4.block
LIMIT=128*1024*1024
CHUNK_LIMIT=64*1024*1024
TOTAL_DECODE_LIMIT=256*1024*1024
PATTERNS={
 'numeric_require': rb'\brequire\s*\(\s*\d',
 'dynamic_eval': rb'\bloadstring\b',
 'http_api': rb'\b(?:HttpService|HttpGet|HttpPost|GetAsync|PostAsync|RequestAsync)\b',
 'insert_asset': rb'\b(?:LoadAsset|LoadAssetVersion|GetObjects)\b',
 'linked_source': rb'\bLinkedSource\b',
 'obfuscation_hint': rb'\b(?:getfenv|setfenv|string\s*\.\s*char)\b',
 'purchase_api': rb'\bMarketplaceService\b',
 'persistent_api': rb'\bDataStoreService\b',
}
REGEX={k:re.compile(v,re.I) for k,v in PATTERNS.items()}
def u32(b,i): return struct.unpack_from('<I',b,i)[0]
def string(b,i):
 n=u32(b,i);i+=4
 if n>len(b)-i: raise ValueError('bad string length')
 return b[i:i+n],i+n

def decompress(v,n):
 if v[:4]!=b'\x28\xb5\x2f\xfd': return lz4.block.decompress(v,uncompressed_size=n)
 lib=ctypes.CDLL('libzstd.so.1');lib.ZSTD_decompress.restype=ctypes.c_size_t
 b=ctypes.create_string_buffer(n);out=lib.ZSTD_decompress(b,n,v,len(v))
 if out!=n: raise ValueError('zstd size mismatch')
 return b.raw

def audit(raw):
 if not raw.startswith(b'<roblox!'):
  if not raw.lstrip(b'\xef\xbb\xbf \r\n\t').startswith((b'<roblox',b'<?xml')):return {'status':'unsupported-format'}
  stack=[];count=nonempty=links=0;flags=collections.Counter()
  for event,node in iterparse(io.BytesIO(raw),events=('start','end'),forbid_dtd=True,forbid_entities=True,forbid_external=True):
   if event=='start':
    stack.append(node)
    if len(stack)==1 and node.tag!='roblox':raise ValueError('not Roblox XML')
    if node.tag=='Item' and node.get('class') in ('Script','LocalScript','ModuleScript'):count+=1
   else:
    if len(stack)>=3 and stack[-2].tag=='Properties' and stack[-3].tag=='Item' and stack[-3].get('class') in ('Script','LocalScript','ModuleScript'):
     v=(node.text or '').encode('utf-8')
     if node.get('name')=='Source' and v.strip():nonempty+=1;flags.update(k for k,rx in REGEX.items() if rx.search(v))
     if node.get('name')=='LinkedSource' and v.strip():links+=1
    stack.pop()
    if stack:stack[-1].remove(node)
    node.clear()
  return dict(status='parsed-xml',scriptSlots=count,nonemptyScripts=nonempty,linkedSources=links,signals=dict(flags))
 pos=32; decoded=0;classes={};source={};linked={};ended=False
 while pos<len(raw):
  tag,c,n,res=struct.unpack_from('<4sIII',raw,pos);pos+=16
  size=c or n
  if n>CHUNK_LIMIT or size>len(raw)-pos or decoded+n>TOTAL_DECODE_LIMIT: raise ValueError('chunk bound')
  v=raw[pos:pos+size];pos+=size;decoded+=n
  if tag not in (b'INST',b'PROP',b'END\0'):continue
  b=decompress(v,n) if c else v
  if len(b)!=n:raise ValueError('bad decompressed size')
  if tag==b'END\0':ended=True;break
  i=u32(b,0);name,q=string(b,4)
  if tag==b'INST':
   if i in classes:raise ValueError('duplicate class')
   classes[i]=(name,u32(b,q+1))
  elif name in (b'Source',b'LinkedSource'):
   if q>=len(b):raise ValueError('missing property type')
   dest=source if name==b'Source' else linked
   if i in dest:raise ValueError('duplicate property')
   dest[i]=(b[q],b[q+1:])
 if not ended:raise ValueError('missing end chunk')
 count=0;nonempty=0;flags=collections.Counter();linked_nonempty=0
 for i,(name,n) in classes.items():
  if name not in (b'Script',b'LocalScript',b'ModuleScript'):continue
  count+=n
  if i not in source:raise ValueError('missing source property')
  for prop,kind in ((source,'code'),(linked,'linked')):
   if i not in prop:continue
   t,b=prop[i];q=0
   if t!=1:raise ValueError('unsupported source encoding')
   for _ in range(n):
    s,q=string(b,q)
    if not s.strip():continue
    if kind=='linked':linked_nonempty+=1;continue
    nonempty+=1
    flags.update(k for k,rx in REGEX.items() if rx.search(s))
   if q!=len(b):raise ValueError('source property trailing data')
 return dict(status='parsed',scriptSlots=count,nonemptyScripts=nonempty,linkedSources=linked_nonempty,signals=dict(flags))

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);p.add_argument('--output',type=Path,required=True);a=p.parse_args();rows=[];seen=set()
 with zipfile.ZipFile(a.archive) as z:
  revision=z.comment.decode('ascii',errors='replace')
  def members(z, prefix='', nested=False):
   for f in z.infolist():
    path=prefix+(f.filename if nested else f.filename.split('/',1)[-1])
    if f.filename.lower().endswith(('.rbxl','.rbxlx')):yield z,f,path
    elif not nested and f.filename.lower().endswith('.zip') and f.file_size<=LIMIT:
     with zipfile.ZipFile(io.BytesIO(z.read(f))) as child:
      yield from members(child,path+'/',True)
  for owner,f,path in members(z):
   safe=PurePosixPath(path)
   if path in seen or safe.is_absolute() or '..' in safe.parts or '\\' in path:raise ValueError('ambiguous entry path')
   seen.add(path);row={'path':path,'bytes':f.file_size}
   if f.file_size>LIMIT:row['status']='file-cap';rows.append(row);continue
   try:
    raw=owner.read(f);row['sha256']=hashlib.sha256(raw).hexdigest();row.update(audit(raw))
   except Exception as e:row.update(status='parse-failed',reason=type(e).__name__+': '+str(e)[:120])
   rows.append(row)
 groups=collections.defaultdict(list)
 for row in rows:
  if row.get('sha256'):groups[row['sha256']].append(row['path'])
 summary={'entries':len(rows),'statusCounts':dict(collections.Counter(r['status'] for r in rows)),'scriptSlots':sum(r.get('scriptSlots',0) for r in rows),'nonemptyScripts':sum(r.get('nonemptyScripts',0) for r in rows),'filesWithSignals':sum(bool(r.get('signals') or r.get('linkedSources')) for r in rows),'signalFiles':{k:sum(k in r.get('signals',{}) for r in rows) for k in REGEX},'duplicateGroups':sum(len(g)>1 for g in groups.values())}
 a.output.write_text(json.dumps({'revision':revision,'notice':'Binary and XML entries, including one nested ZIP level. Lexical indicators are not malware verdicts. No rights or runtime clearance.','summary':summary,'rows':rows,'duplicateGroups':[g for g in groups.values() if len(g)>1]},indent=2,ensure_ascii=False)+'\n');print(json.dumps(summary))
if __name__=='__main__':main()
