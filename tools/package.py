"""Create the preview payload from a clean checkout."""
import hashlib
import json
from pathlib import Path
import subprocess
import zipfile

from evidence import hashes, revision, verify
from rights import ROOT, review_file, review_tree, allow

TARGET=ROOT/"build"/"release"
NAMES=("booga-source.zip","BoogaExpansion.rbxmx","dock.wav","acceptance.json","RELEASE.md")


def archive(name):
    files=subprocess.check_output(["git","ls-files","-z"],cwd=ROOT).decode().split("\0")
    with zipfile.ZipFile(name,"w",compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for rel in sorted(filter(None,files)):
            path=Path(rel)
            if path.parts[0]==".github":
                continue
            allow(path.parts[0] in {"docs","tools","tests","src","assets","README.md","LICENSE",
                                    "Makefile","default.project.json",".gitignore"},"ARCHIVE_SCOPE")
            data=review_file(ROOT/path)
            info=zipfile.ZipInfo(rel,(2026,1,1,0,0,0))
            info.external_attr=0o100644<<16
            z.writestr(info,data,compress_type=zipfile.ZIP_DEFLATED,compresslevel=9)


def package():
    rev=revision()
    evidence=ROOT/"build"/"acceptance.json"
    verify(json.loads(evidence.read_text()),hashes(),rev)
    TARGET.mkdir(parents=True,exist_ok=True)
    overlay=TARGET/"BoogaExpansion.rbxmx"
    subprocess.run([str(ROOT/".tools/rojo"),"build","-o",str(overlay)],cwd=ROOT,check=True)
    print("Reviewed scripts",review_tree(overlay))
    archive(TARGET/"booga-source.zip")
    (TARGET/"dock.wav").write_bytes(review_file(ROOT/"assets/dock.wav"))
    (TARGET/"acceptance.json").write_bytes(evidence.read_bytes())
    notes=(ROOT/"docs/release.md").read_text()+"\nSource revision `"+rev+"`\n"
    (TARGET/"RELEASE.md").write_text(notes)
    manifest=[]
    for name in NAMES:
        blob=(TARGET/name).read_bytes()
        manifest.append(hashlib.sha256(blob).hexdigest()+"  "+name)
    (TARGET/"SHA256SUMS").write_text("\n".join(manifest)+"\n")
    print("Preview payload",rev)


if __name__=="__main__":
    package()
