"""Bind the replay to tracked files and reject tampered outcomes."""
import argparse
from copy import deepcopy
from hashlib import sha256
import json
from pathlib import Path
import subprocess
from oracle import replay, require

ROOT=Path(__file__).resolve().parents[1]


def digest(data):
    return sha256(data).hexdigest()


def canonical(value):
    return json.dumps(value,sort_keys=True,separators=(",",":")).encode()


def hashes():
    files = [*ROOT.glob("src/*/*.lua"),*ROOT.glob("tests/*.luau"),*ROOT.glob("tests/*.py"),
             *ROOT.glob("tools/*.py"),*ROOT.glob("tools/*.luau"),*ROOT.glob("docs/*.json"),
             ROOT/"Makefile",ROOT/"default.project.json",ROOT/"assets/dock.wav"]
    return {str(f.relative_to(ROOT)):digest(f.read_bytes()) for f in sorted(files)}


def check_studio():
    baseline=json.loads((ROOT/"docs/observations.json").read_text())
    require(baseline["baseline"]["spawn"] is False,"ORIGINAL")
    require(baseline["adapter"]["events"][-1]==["BB_CAMP",True,1,1],"CAMP")
    require(["BB_COLLECT",True] in baseline["adapter"]["events"],"PICKUP")
    trace=json.loads((ROOT/"docs/recheck.json").read_text())
    events=trace["events"]
    require(trace["mode"]=="LocalPlaySolo" and "BB_HUD true" in events,"STUDIO")
    require("BB_MIGRATION 4 1 1 6" in events and "BB_CAMP true" in events,"PROFILE")
    actions=[x.split() for x in events if x.startswith("BB_ACTION ")]
    expected=[
        ("Classic/fire","embark"),("Tidewatch/shore","gather"),("Tidewatch/grove","gather"),
        ("Tidewatch/keeper","talk"),("Tidewatch/bench","craft"),("Tidewatch/keeper","deliver"),
        ("Tidewatch/dock","sail"),("Saltglass/grove","gather"),("Saltglass/bench","craft"),
        ("Saltglass/mouth","enter"),("Saltglass/exit","rope"),("Saltglass/hazard","clear"),
        ("Saltglass/hazard","rope"),("Saltglass/deep","mine"),("Saltglass/deep","rope"),
        ("Saltglass/hazard","rope"),("Saltglass/exit","leave"),
    ]
    require(len(actions)==len(expected),"STUDIO_COUNT")
    for i,(row,(site,action)) in enumerate(zip(actions,expected),1):
        require(row==["BB_ACTION",str(i),site,action,"OK",
                      "Tidewatch" if i<7 else "Saltglass","true" if 10<=i<=16 else "false"],"STUDIO_ACTION")
    require(any(s.startswith("BB_DAYLIGHT ") for s in events),"DAYLIGHT")
    require("BB_REACH dock 76" in events,"FAILED_WALK")
    probe=json.loads((ROOT/"docs/probe.json").read_text())
    lines=probe["events"]
    require(probe["mode"]=="LocalPlaySolo" and "BB_MIGRATION 4 1 1 6" in lines,"PROBE_MODE")
    require([s for s in lines if s.startswith("BB_ACTION ")]==[
        "BB_ACTION 1 Classic/fire embark OK Tidewatch false",
        "BB_ACTION 2 Classic/return return OK Tidewatch false"],"PROBE_CROSSING")
    require([s for s in lines if s.startswith("BB_PROBE_RECEIPT ")]==[
        "BB_PROBE_RECEIPT 1 OK false","BB_PROBE_RECEIPT 1 OK true","BB_PROBE_RECEIPT 2 OK false"],"PROBE_REPLAY")
    require("BB_DUPLICATE 1 Classic/fire embark" in lines and lines[-1]=="BB_PROBE_RETURN 11 0 Rock","PROBE_RETURN")
    return {"historical_commit":trace["commit"],"actions":len(actions),"mode":"LocalPlaySolo",
            "cave":"Flood Arch","dock_return":"failed","direct_return":"passed",
            "return_commit":probe["commit"]}


def verify(bundle,source,revision):
    require(bundle["schema"]==1 and bundle["source"]==source,"SOURCE")
    require(bundle["revision"]==revision,"REVISION")
    require(bundle["sha256"]==digest(canonical(bundle["trace"])),"HASH")
    require(bundle["summary"]==replay(bundle["trace"]),"SUMMARY")
    require(bundle["studio"]==check_studio(),"STUDIO_RECORD")
    require(bundle["tests"]==sorted(p.name for p in (ROOT/"tests").glob("*.luau") if not p.name.endswith(".client.luau")),"TEST_LIST")


def controls(bundle):
    variants = [
        ("counter",lambda rows:rows[1]["request"].update(seq=1)),
        ("inventory",lambda rows:rows[3]["bag"].update(Timber=90)),
        ("location",lambda rows:rows[21].update(location="Far Lantern")),
        ("wallet",lambda rows:rows[-1].update(coins=100)),
        ("tool",lambda rows:rows[-1]["tools"].pop("Sail")),
        ("hazard",lambda rows:next(r for r in rows if r["request"]["action"]=="clear")["request"].update(arg="cut")),
    ]
    rejected={}
    for name,change in variants:
        mutated=deepcopy(bundle)
        change(mutated["trace"]["steps"])
        mutated["sha256"]=digest(canonical(mutated["trace"]))
        try:
            verify(mutated,bundle["source"],bundle["revision"])
        except ValueError as exc:
            require(str(exc)!="HASH","CONTROL_HASH")
            rejected[name]=str(exc)
        else:
            raise ValueError("CONTROL_ACCEPTED "+name)
    return rejected


def revision():
    value=subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip()
    require(not subprocess.check_output(["git","status","--porcelain"],cwd=ROOT),"DIRTY_SOURCE")
    return value


def capture(path):
    path.mkdir(parents=True,exist_ok=True)
    rev=revision()
    raw=path/"voyage.json"
    subprocess.run([str(ROOT/".tools/lune"),"run","tools/voyage.luau",str(raw.resolve())],cwd=ROOT,check=True,timeout=45)
    trace=json.loads(raw.read_text())
    result={"schema":1,"revision":rev,"source":hashes(),"trace":trace,
            "sha256":digest(canonical(trace)),"summary":replay(trace),"studio":check_studio(),
            "tests":sorted(p.name for p in (ROOT/"tests").glob("*.luau") if not p.name.endswith(".client.luau"))}
    verify(result,hashes(),rev)
    result["controls"]=controls(result)
    (path/"acceptance.json").write_text(json.dumps(result,indent=2,sort_keys=True)+"\n")
    print(result["summary"],result["controls"])


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("action",choices=["capture","verify"])
    parser.add_argument("directory",type=Path)
    parser.add_argument("--revision")
    args=parser.parse_args()
    if args.action=="capture":
        capture(args.directory)
    else:
        bundle=json.loads((args.directory/"acceptance.json").read_text())
        verify(bundle,hashes(),args.revision or revision())
        require(bundle["controls"]==controls(bundle),"CONTROL_RESULTS")
        print("Verified",bundle["revision"],bundle["summary"])


if __name__=="__main__":
    main()
