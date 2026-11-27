#!/usr/bin/env python3
"""Fail closed: never package an empty/invalid database as a release."""
import argparse, pathlib, re, zipfile, sys
root=pathlib.Path(__file__).resolve().parents[1]
addon=root/'VanitasClassFit'
s=(addon/'Data/BiSData.lua').read_text()
m=re.search(r'count=(\d+),items=\{',s)
ids=re.findall(r'\["id"\]=(\d+)',s)
if not m or int(m[1])<1000 or len(ids)!=int(m[1]) or len(set(ids))!=len(ids) or not re.search(r'sha256="[a-f0-9]{64}"',s):
    sys.exit('Database missing or invalid; release blocked')
version=re.search(r'^## Version: (.+)$',(addon/'VanitasClassFit.toc').read_text(),re.M)[1].strip()
p=argparse.ArgumentParser(); p.add_argument('--release-id'); args=p.parse_args()
release_id=args.release_id or version
if not re.fullmatch(r'\d+\.\d+\.\d+(?:-db\.\d{8}\.[a-f0-9]{10}-[a-f0-9]{12})?',release_id) or not (release_id == version or release_id.startswith(version+'-db.')):
    sys.exit('Invalid release ID or TOC version mismatch')
output=root/'dist'/f'VanitasClassFit-v{release_id}.zip'; output.parent.mkdir(exist_ok=True)
with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED) as z:
    for p in sorted(addon.rglob('*')):
        if p.is_file():
            info=zipfile.ZipInfo(p.relative_to(root).as_posix(),(2020,1,1,0,0,0)); info.compress_type=zipfile.ZIP_DEFLATED
            z.writestr(info,p.read_bytes())
print(output)
