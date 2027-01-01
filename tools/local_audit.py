"""Audit the local place and its terrain, rights boundary and script provenance."""
import argparse
from collections import Counter
from hashlib import sha256
from pathlib import Path
import json

from assemble import assemble, source_tree
from places import BASELINE, Place, check, strings


def props(place, cls, name):
    chunk,start,ids=place.prop(cls,name)
    return dict(zip(ids,strings(chunk.data[start:],len(ids))))


def audit(base, overlay, candidate):
    original = Place(base)
    result = Place(candidate,pinned=False)
    expected = assemble(base,overlay)
    check(sha256(candidate).digest()==sha256(expected).digest(),"LOCAL_ASSEMBLY_MISMATCH")
    check(len(result.groups)==len(original.groups),"CLASS_SET")
    check(all(result.paths[k]==v for k,v in original.paths.items()),"UPSTREAM_IDENTITY")
    for cls in ("Script","ModuleScript","LocalScript"):
        sources=props(result,cls,"Source")
        for parent,kind,name,source in source_tree(overlay):
            if kind==cls:
                ids=[i for i in sources if result.paths[i]==parent+"."+name]
                check(len(ids)==1 and sources[ids[0]]==source.encode(),"SCRIPT_SOURCE")
    terrain={}
    for key in ("PhysicsGrid","SmoothGrid","VoxelGridAssetContentMap"):
        before=original.prop("Terrain",key)[0].original
        after=result.prop("Terrain",key)[0].original
        check(before==after,"TERRAIN_CHANGED")
        terrain[key]=sha256(before).hexdigest()
    sounds=props(original,"Sound","SoundId")
    check(not any(props(result,"Sound","SoundId").values()),"UPSTREAM_AUDIO")
    check(result.prop("HttpService","HttpEnabled")[0].data[-1]==0,"HTTP")
    top=Counter(p.split(".")[0] for p in result.paths.values())
    return {"schema":1,"mode":"local-assembly","classic":BASELINE,
            "output":sha256(candidate).hexdigest(),"overlay":sha256(overlay.read_bytes()).hexdigest(),
            "original_instances":original.count,"assembled_instances":result.count,
            "original_sound_objects":len(sounds),"cleared_sound_ids":sum(bool(s) for s in sounds.values()),
            "terrain":terrain,"services":dict(sorted(top.items()))}


if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("classic",type=Path)
    cli.add_argument("overlay",type=Path)
    cli.add_argument("output",type=Path)
    args=cli.parse_args()
    check(args.classic.stat().st_size==3300871,"BASELINE_SIZE")
    check(args.output.stat().st_size<30_000_000,"PLACE_LIMIT")
    print(json.dumps(audit(args.classic.read_bytes(),args.overlay,args.output.read_bytes()),indent=2))
