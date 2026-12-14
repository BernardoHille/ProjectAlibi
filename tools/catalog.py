"""Inventory only. Does not import third-party packs into Godot."""
from pathlib import Path
from collections import Counter
import subprocess,zipfile,json,re
root=Path('PSX Assets Packs')
cache=Path('builds/catalog')
cache.mkdir(exist_ok=True,parents=True)
packs={}
for f in sorted(root.rglob('*')):
    if f.suffix.lower() not in ['.zip','.rar']: continue
    if f.suffix.lower()=='.zip': files=[n for n in zipfile.ZipFile(f).namelist() if not n.endswith('/')]
    else:
        p=subprocess.run(['tar','-tf',f],capture_output=True)
        files=[s for s in p.stdout.decode('utf8','replace').splitlines() if not s.endswith('/')]
        if p.returncode:print(p.stderr[:180])
    packs[f.name]=files
    kinds=Counter(Path(n).suffix.lower() for n in files)
    models=[n for n in files if Path(n).suffix.lower() in ['.glb','.obj','.gltf','.fbx','.blend','.dae','.3ds']]
    notes=[n for n in files if re.search(r'licen|readme|credit|terms|attribution|copyri|\.txt$|\.md$|\.url$|\.pdf$',n,re.I)]
    print(f.name,dict(kinds.most_common(5)),models[:2])
    for n in notes[:5]:
        b=zipfile.ZipFile(f).read(n) if f.suffix=='.zip' else subprocess.run(['tar','-xOf',f,n],capture_output=True).stdout
        print(n,repr(b.decode('utf8','replace')[:360]))
        (cache/(f.stem+'_'+Path(n).name)).write_bytes(b)
packs['loose']=[str(f.relative_to(root)) for f in root.rglob('*') if f.suffix in ['.png','.blend','.fbx']]
(cache/'index.json').write_text(json.dumps(packs,ensure_ascii=False,indent=1),encoding='utf8')
