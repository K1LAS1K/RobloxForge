"""Compile original registered modules and execute explicitly tagged pure CLI specs."""
import argparse,json,subprocess
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--luau',required=True,type=Path)
    p.add_argument('--compiler',required=True,type=Path)
    a=p.parse_args()
    cli=a.luau.resolve();compiler=a.compiler.resolve()
    registry=json.loads((ROOT/'registry.json').read_text(encoding='utf-8'))
    compiled=0;passed=0
    for m in registry['modules']:
        rel=Path(m['path']);source=(ROOT/rel).resolve()
        if not source.is_relative_to(ROOT) or rel.parts[0] not in ('library','src') or 'third-party' in rel.parts or source.suffix!='.luau':
            raise ValueError('not an original registered module')
        subprocess.run([str(compiler),str(source)],check=True,stdout=subprocess.DEVNULL,timeout=15,cwd=ROOT)
        compiled+=1
        if m.get('testEnvironment')=='luau-cli':
            spec=(ROOT/m['test']).resolve()
            if not spec.is_relative_to(source.parent) or not spec.name.endswith('.spec.luau'):
                raise ValueError('test outside module directory')
            subprocess.run([str(cli),str(spec)],check=True,timeout=15,cwd=source.parent)
            passed+=1
            print(m['id'],': CLI spec passed',flush=True)
    print(f'{compiled} original module syntax checks; {passed} pure CLI specs passed. No Roblox Studio execution.')
if __name__=='__main__':main()
