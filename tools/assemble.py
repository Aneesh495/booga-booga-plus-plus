"""Local test-place builder. Only the Rojo overlay belongs in a release."""
import argparse
import hashlib
from pathlib import Path
import re
import subprocess
import tempfile
from xml.etree import ElementTree as xml

if __package__:
    from .places import Place, check
    from .rights import review_tree
else:
    from places import Place, check
    from rights import review_tree

ROOT = Path(__file__).resolve().parents[1]
SERVICES = {"Server": "ServerScriptService", "Shared": "ReplicatedStorage",
            "Client": "StarterPlayer.StarterPlayerScripts"}
DISABLED = {
    "Chat.ChatScript", "Chat.BubbleChat", "Chat.ChatServiceRunner",
    "ServerScriptService.Moderator Tools", "ServerScriptService.Shutdown Retention",
    "ServerScriptService.Mailman", "StarterPlayer.StarterPlayerScripts.Client_Mailman",
}
STUDIO = 'assert(game:GetService("RunService"):IsStudio() and game.PlaceId == 0, "LOCAL_STUDIO_ONLY")\n'


def change(source, needle, replacement):
    check(source.count(needle) == 1, "HOOK_MISMATCH: " + needle)
    return source.replace(needle, replacement)


def patch(path, raw):
    if path == "ReplicatedStorage.Modules.Networker":
        source = raw.decode()
        source = change(source, "local module = {}", """
local module = {}
local guarded = {CraftItem=true,PlaceStructure=true,SubmitTrade=true,AcceptTrade=true,SpawnFirst=true}
local gate
if game:GetService("RunService"):IsServer() then
    gate = require(game:GetService("ServerScriptService").ClassicGuard)
end""")
        source = change(source, "Event:FireServer(remote, player, ...)", """
                if guarded[remote] then
                    Event:FireServer(remote, game:GetService("HttpService"):GenerateGUID(false), player, ...)
                else
                    Event:FireServer(remote, player, ...)
                end""")
        source = change(source, "bindings.Event[remote](player, ...)", """
            local callback = bindings.Event[remote]
            if not callback then return end
            if guarded[remote] then
                gate.dispatch(player, remote, callback, ...)
            else
                callback(player, ...)
            end""")
        return source.encode()
    if b":PromptProductPurchase(" in raw:
        return b"return"
    if path == "ServerScriptService.Server_Data_Handler":
        return (STUDIO + "require(script.Parent.LocalProfiles)()").encode()
    if path in ("ServerScriptService.Resource Handler", "ServerScriptService.Big Mama",
                "ServerScriptService.Server_Modules.ServerFunctionBank"):
        source = raw.decode()
        source = re.sub(r"(?m)^local (?:PlayerData|CommandData|BanData) = ds:GetDataStore\(.*$", "", source)
        if path.endswith("ServerFunctionBank"):
            source = change(source, "local requiredLevel = 0 or itemInfo.craftLevel",
                            "local requiredLevel = itemInfo.craftLevel or 0")
        if path.endswith("Big Mama"):
            source = STUDIO + change(source, "market.ProcessReceipt = function(receiptInfo)",
                                     "local function localReceipt(receiptInfo)")
            source = change(source, 'networker.bind("TeleportToTestServer",function(player)',
                            'networker.bind("TeleportToTestServer",function(player) if run:IsStudio() then return end')
        return source.encode()
    if path == "StarterPlayer.StarterPlayerScripts.Local_Handler":
        source = change(raw.decode(), "playerGui:SetTopbarTransparency(1)", "")
        source = change(source, 'starterGui:SetCore("ResetButtonCallback", resetBindable)',
                        'for _ = 1,30 do if pcall(starterGui.SetCore,starterGui,"ResetButtonCallback",resetBindable) then break end task.wait(.25) end')
        source = change(source,"CFB.OpenGui(CFB.mainGui.Panels.Card.Mojo)",
                        "if CFB.mainGui.Panels.Card:FindFirstChild('Mojo') then CFB.OpenGui(CFB.mainGui.Panels.Card.Mojo) end")
        source = change(source,"local num = input.KeyCode.Value-48",
                        "if not _G.Data or not _G.Data.userSettings then return end\n\t\tlocal num = input.KeyCode.Value-48")
        check(source.count("num = tonumber(num)") == 2, "MARKET_INPUTS")
        return source.replace("num = tonumber(num)", "num = tonumber(num) or 0").encode()
    return raw


def source_tree(overlay):
    root = xml.parse(overlay).getroot().find("Item")
    seen = set()
    for folder in root.findall("Item"):
        key = folder.find("Properties/*[@name='Name']").text
        check(key in SERVICES and key not in seen, "FOLDER")
        seen.add(key)
        for item in folder.findall("Item"):
            cls = item.attrib["class"]
            name = item.find("Properties/*[@name='Name']").text
            source = item.find("Properties/*[@name='Source']").text
            check(name.isidentifier() and source, "SCRIPT")
            check(not item.findall("Item"), "NESTING")
            yield SERVICES[key], cls, name, source
    check(seen == set(SERVICES), "SERVICES")


def assemble(base, overlay, probe=False):
    place = Place(base)
    review_tree(overlay)
    check(set(DISABLED) <= set(place.paths.values()), "DISABLE_PATH")
    for cls in ("LocalScript", "Script", "ModuleScript"):
        if cls != "ModuleScript":
            place.change(cls, "Disabled", lambda path, val: 1 if path in DISABLED else val)
        place.change(cls, "Source", patch)
    place.change("HttpService", "HttpEnabled", lambda path, value: 0)
    place.change("Sound", "SoundId", lambda path, value: b"")
    for entry in source_tree(overlay):
        place.add(*entry)
    if probe:
        place.add(SERVICES["Client"],"LocalScript","TideProbe",(ROOT/"tests/studio.client.luau").read_text())
    result = place.write()
    check(len(result) < 30_000_000, "ASSEMBLED_LIMIT")
    rebuilt=Place(result,pinned=False)
    check(rebuilt.paths == place.paths,"ROUND_TRIP")
    for name in ("PhysicsGrid","SmoothGrid","VoxelGridAssetContentMap"):
        check(rebuilt.prop("Terrain",name)[0].original==place.prop("Terrain",name)[0].original,"TERRAIN_BYTES")
    changed = set()
    for cls, rows in place.added.items():
        files={path:source.encode() for _,_,source,path in rows}
        def inspect(path,value):
            if path in files:
                check(value==files[path],"SCRIPT_BYTES")
                changed.add(path)
            return value
        rebuilt.change(cls,"Source",inspect)
    check(len(changed)==sum(len(rows) for rows in place.added.values()),"SCRIPT_COUNT")
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("classic", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--overlay", type=Path)
    parser.add_argument("--probe",action="store_true")
    args = parser.parse_args()
    check(args.output.suffix == ".rbxl" and not args.output.exists(), "NEW_LOCAL_RBXL_REQUIRED")
    check(args.classic.stat().st_size == 3300871, "BASELINE_SIZE")
    with tempfile.TemporaryDirectory(dir=args.output.parent) as temp:
        overlay = args.overlay or Path(temp, "Expansion.rbxmx")
        if not args.overlay:
            subprocess.run([str(ROOT / ".tools/rojo") if (ROOT / ".tools/rojo").exists() else "rojo", "build", "-o", str(overlay.resolve())], cwd=ROOT, check=True)
        result = assemble(args.classic.read_bytes(), overlay, args.probe)
        stage = Path(temp, "test.rbxl")
        stage.write_bytes(result)
        stage.replace(args.output)
    print("LOCAL_ONLY", hashlib.sha256(result).hexdigest(), len(result))


if __name__ == "__main__":
    main()
