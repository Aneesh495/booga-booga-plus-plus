"""Export only allowlisted, non-identifying playtest records from Studio Output."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import re

ALLOWED = re.compile(r"BB_(?:ACTION|PROFILE|OUTPOST|READY|MIGRATION|HUD|SHORE|CAMP|CAMP_SITE|DISTANCE|DAYLIGHT|ARRIVE|REACH|BACK) [0-9A-Za-z /.,_-]+$")
FAILED = re.compile(r"Error: (?:CommandBar:1: (?:assertion failed!|attempt to index nil with 'Position')|SetCore: ResetButtonCallback has not been registered by the CoreScripts|SoundCue is not a valid member of PlayerScripts)")


def capture(log, commit, place):
    if not re.fullmatch("[a-f0-9]{40}", commit):
        raise ValueError("REVISION")
    events = []
    for line in log.read_text().splitlines():
        if "[FLog::CreatorOutput] " in line:
            text = line.split("[FLog::CreatorOutput] ",1)[1]
            if ALLOWED.fullmatch(text):
                events.append(text)
        elif "[FLog::CreatorError] " in line:
            failed = FAILED.search(line)
            if failed:
                events.append(failed.group())
    if not events:
        raise ValueError("EMPTY_CAPTURE")
    return {"mode":"LocalPlaySolo","driver":"Studio client command bar","studio":"0.751.0.7511608",
            "commit":commit,"place":sha256(place.read_bytes()).hexdigest(),"events":events}


if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("log",type=Path)
    cli.add_argument("commit")
    cli.add_argument("place",type=Path)
    cli.add_argument("output",type=Path)
    args=cli.parse_args()
    result=capture(args.log,args.commit,args.place)
    args.output.write_text(json.dumps(result,indent=2)+"\n")
    print("Captured",len(result["events"]),"records")
