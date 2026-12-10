"""Reconstruct a primitive Roblox XML Model; never copy original scripts or refs."""
import argparse
import collections
import json
import math
import xml.etree.ElementTree as ET
from pathlib import Path
from review_xml import read_input

AXES = ('X', 'Y', 'Z')
ROT = tuple(f'R{i}{j}' for i in range(3) for j in range(3))

def values(prop, names):
    if prop is None:
        raise ValueError('missing geometry property')
    result = [float(prop.findtext(n, 'nan')) for n in names]
    if not all(math.isfinite(x) and abs(x) <= 1e6 for x in result):
        raise ValueError('invalid geometry values')
    return result

def property_node(parent, tag, name, value):
    ET.SubElement(parent, tag, name=name).text = str(value)

def vector_node(parent, tag, name, names, vals):
    p = ET.SubElement(parent, tag, name=name)
    for k, v in zip(names, vals):
        ET.SubElement(p, k).text = format(v, '.9g')

def reconstruct(raw, model_name, index=0):
    root = ET.fromstring(raw)
    if root.tag != 'roblox':
        raise ValueError('not Roblox XML')
    models = [m for m in root.iter('Item') if m.get('class') == 'Model' and m.findtext('./Properties/string[@name="Name"]') == model_name]
    if index < 0 or index >= len(models):
        raise ValueError('model index not found')
    model = models[index]
    descendants = list(model.iter('Item'))[1:]
    parts = [p for p in descendants if p.get('class') == 'Part']
    if not 1 <= len(parts) <= 1000:
        raise ValueError('primitive part count out of bounds')
    out = ET.Element('roblox', version='4')
    result = ET.SubElement(out, 'Item', {'class':'Model','referent':'RBX0'})
    property_node(ET.SubElement(result, 'Properties'), 'string', 'Name', model_name)
    origin = None
    for i, part in enumerate(parts, 1):
        props = part.find('Properties')
        size_prop = props.find('Vector3[@name="size"]')
        if size_prop is None: size_prop = props.find('Vector3[@name="Size"]')
        size = values(size_prop, AXES)
        if not all(0 < x <= 2048 for x in size): raise ValueError('invalid part size')
        frame = values(props.find('CoordinateFrame[@name="CFrame"]'), AXES+ROT)
        r = frame[3:]
        for a in range(3):
            for b in range(3):
                dot = sum(r[a*3+k]*r[b*3+k] for k in range(3))
                if abs(dot - (a == b)) > .01: raise ValueError('invalid rotation')
        det = r[0]*(r[4]*r[8]-r[5]*r[7])-r[1]*(r[3]*r[8]-r[5]*r[6])+r[2]*(r[3]*r[7]-r[4]*r[6])
        if abs(det-1)>.01: raise ValueError('invalid rotation determinant')
        if origin is None: origin = frame[:3]
        local = [x-y for x,y in zip(frame[:3],origin)]
        brick = int(props.findtext('int[@name="BrickColor"]','194'))
        shape = int(props.findtext('token[@name="shape"]','1'))
        if not 0 <= brick <= 65535 or shape not in (0,1,2): raise ValueError('invalid appearance')
        p = ET.SubElement(ET.SubElement(result, 'Item', {'class':'Part','referent':f'RBX{i}'}),'Properties')
        property_node(p,'string','Name',f'Part{i}')
        property_node(p,'bool','Anchored','true')
        property_node(p,'bool','CanCollide','true')
        property_node(p,'bool','CanTouch','false')
        vector_node(p,'Vector3','size',AXES,size)
        vector_node(p,'CoordinateFrame','CFrame',AXES+ROT,local+r)
        property_node(p,'int','BrickColor',brick)
        property_node(p,'token','shape',shape)
    excluded = collections.Counter(p.get('class','unknown') for p in descendants if p.get('class') not in ('Part','Model'))
    return ET.tostring(out,encoding='utf-8'), {'parts':len(parts),'excludedClasses':dict(excluded),'matchingModels':len(models)}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('source');p.add_argument('model');p.add_argument('output');p.add_argument('--member');p.add_argument('--index',type=int,default=0)
    args=p.parse_args()
    output=Path(args.output)
    if output.suffix.lower()!='.rbxmx': p.error('output must be .rbxmx')
    data, report=reconstruct(read_input(args.source,args.member),args.model,args.index)
    with output.open('xb') as f: f.write(data)
    print(json.dumps(report,indent=2))

if __name__=='__main__': main()
