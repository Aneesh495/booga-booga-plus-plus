"""Verify a downloaded preview against this checkout and the declared commit."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import zipfile

from package import NAMES
from evidence import hashes, verify
from rights import ROOT, allow, review_file, review_tree


def validate(directory,rev):
    manifest=(directory/"SHA256SUMS").read_text().splitlines()
    allow(len(manifest)==len(NAMES),"MANIFEST_COUNT")
    for entry,name in zip(manifest,NAMES):
        data=(directory/name).read_bytes()
        allow(entry==sha256(data).hexdigest()+"  "+name,"HASH "+name)
    allow((directory/"dock.wav").read_bytes()==review_file(ROOT/"assets/dock.wav"),"AUDIO")
    allow(rev in (directory/"RELEASE.md").read_text(),"NOTES")
    review_tree(directory/"BoogaExpansion.rbxmx")
    verify(json.loads((directory/"acceptance.json").read_text()),hashes(),rev)
    with zipfile.ZipFile(directory/"booga-source.zip") as z:
        allow(z.testzip() is None,"ZIP")
        names=z.namelist()
        allow(len(set(names))==len(names),"DUPLICATE_FILE")
        for name in names:
            path=Path(name)
            allow(not path.is_absolute() and ".." not in path.parts,"PATH")
            allow(z.read(name)==review_file(ROOT/path),"SOURCE "+name)
        allow(set(hashes()).issubset(names),"MISSING_SOURCE")
    print("Verified",len(NAMES),"payloads and manifest",rev)


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("directory",type=Path)
    parser.add_argument("revision")
    opts=parser.parse_args()
    validate(opts.directory,opts.revision)
