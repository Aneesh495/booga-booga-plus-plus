"""Allow only the new overlay and authored sources in public packages."""
from hashlib import sha256
from pathlib import Path
import re
from xml.etree import ElementTree as xml

ROOT = Path(__file__).resolve().parents[1]
DOCK_SHA = "635e4cd99f6f8f5b8f85db95e6b8d9c9b3ab21de4b439674d1097a4527e21bf8"
TYPES = {"Server":("server","Script"),"Client":("client","LocalScript"),"Shared":("shared","ModuleScript")}
SOURCE_EXT = {".lua",".luau",".py",".md",".json",".dot",".svg",".yml"}


def allow(condition, code):
    if not condition:
        raise ValueError(code)


def review_tree(overlay):
    root = xml.parse(overlay).getroot()
    allow(len(root.findall("Item"))==1,"ROOTS")
    primary = root.find("Item")
    allow(primary.attrib["class"]=="Folder","ROOT_TYPE")
    entries = {}
    folders = set()
    for folder in primary.findall("Item"):
        name=folder.find("Properties/*[@name='Name']").text
        allow(folder.attrib["class"]=="Folder" and name in TYPES and name not in folders,"FOLDER")
        folders.add(name)
        subdir, kind=TYPES[name]
        for script in folder.findall("Item"):
            cls=script.attrib["class"]
            allow(cls in ("ModuleScript",kind) and not script.findall("Item"),"SCRIPT_TYPE")
            title=script.find("Properties/*[@name='Name']").text
            suffix={"Script":".server.lua","LocalScript":".client.lua","ModuleScript":".lua"}[cls]
            allow(title.isidentifier(),"SCRIPT_NAME")
            path=ROOT/"src"/subdir/(title+suffix)
            source=script.find("Properties/*[@name='Source']").text
            allow(path not in entries and path.is_file() and path.read_text()==source,"OVERLAY_SOURCE")
            allow(not re.search(r"rbxassetid://\d|https?://|loadstring\(|require\(\s*\d",source),"EXTERNAL_RESOURCE")
            entries[path]=True
    allow(folders==set(TYPES) and set(entries)==set(ROOT.glob("src/*/*.lua")),"MISSING_SCRIPT")
    for node in root.iter():
        allow(node.tag in {"roblox","Item","Properties","string","ProtectedString","bool","int","token"},"UNKNOWN_XML")
        if node.tag not in {"roblox","Item","Properties"}:
            allow(node.attrib.get("name") in {"Name","Source","Disabled","RunContext"},"UNKNOWN_PROPERTY")
    return len(entries)


def review_file(path):
    relative=path.relative_to(ROOT)
    allow(not path.is_symlink() and path.is_file(),"FILE_TYPE")
    data=path.read_bytes()
    allow(len(data)<1_000_000 and not data.startswith(b"<roblox!"),"FILE_LIMIT")
    if relative==Path("assets/dock.wav"):
        allow(sha256(data).hexdigest()==DOCK_SHA,"AUDIO_HASH")
    else:
        allow(path.suffix in SOURCE_EXT or path.name in ("Makefile","LICENSE",".gitignore"),"EXTENSION")
        allow(b"\0" not in data,"BINARY")
        data.decode("utf-8")
    return data
