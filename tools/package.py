"""Package the standalone Windows release and required notices."""
from pathlib import Path
import hashlib, zipfile
root=Path(__file__).resolve().parents[1]
exe=root/"build"/"InfiniteTower.exe"
if not exe.is_file():
    raise SystemExit("Export build/InfiniteTower.exe first")
dist=root/"dist"
dist.mkdir(exist_ok=True)
archive=dist/"InfiniteTower_1.0.0_Windows_x64.zip"
with zipfile.ZipFile(archive,"w",zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    z.write(exe,exe.name)
    z.write(root/"RELEASE_README.md","README.md")
    for name in ["LICENSE.txt","VERSION.txt","THIRD_PARTY_ASSETS.md"]:
        z.write(root/name,name)
    for file in sorted((root/"licenses").rglob("*")):
        if file.is_file(): z.write(file,file.relative_to(root))
digest=hashlib.sha256(archive.read_bytes()).hexdigest()
(dist/"SHA256SUMS.txt").write_text(digest+"  "+archive.name+"\n",encoding="ascii")
print(archive,archive.stat().st_size,digest)
