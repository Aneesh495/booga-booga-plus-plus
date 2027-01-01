"""Install pinned portable tools into a project-local directory."""
import hashlib
import io
from pathlib import Path
import platform
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
TOOLS = ROOT / ".tools"
VERSIONS = {
    "lune": ("lune-org/lune","0.11.2","lune"),
    "rojo": ("rojo-rbx/rojo","7.8.1","rojo"),
    "luau": ("luau-lang/luau","0.751","luau-compile"),
}
PINS = {
    ("Darwin","arm64"): ("macos-aarch64","macos",{
        "lune":"36f4fddf552d1f18d33dfde431085a57a849f4f76b400dcaeca4d81a95557593",
        "rojo":"e593e4745960116d0d869ffd2362d7bda5c2d6ff89ad890867da0f409eac922b",
        "luau":"446153455a46a700fd7edecb3b73df98e773735d4fb8fee7bc50c6af308d7091"}),
    ("Linux","x86_64"): ("linux-x86_64","ubuntu",{
        "lune":"319d7ffaca3a0c18ce3bea918f05a9c4d92baec66b9dde4b497d528bdead6b7e",
        "rojo":"4d451aa970f3c5f2bd28382fab7998c4e4e15c2090ba5dbd59b807d6eeacd863",
        "luau":"5078ded062b0fbc9a9250974b4bcaa6cd10886c24ca4cefa75ef6ab6bd4af1e9"}),
}


def install():
    arch, os_name, pins = PINS[(platform.system(),platform.machine())]
    TOOLS.mkdir(exist_ok=True)
    for name, (repo,version,binary) in VERSIONS.items():
        drop = TOOLS / binary
        tag = version if name=="luau" else "v"+version
        archive = f"luau-{os_name}.zip" if name=="luau" else f"{name}-{version}-{arch}.zip"
        url = f"https://github.com/{repo}/releases/download/{tag}/{archive}"
        data = subprocess.check_output(["curl","-fsSL","--max-filesize","20000000","--max-time","90",url])
        if hashlib.sha256(data).hexdigest()!=pins[name]:
            raise ValueError("TOOL_HASH "+name)
        with zipfile.ZipFile(io.BytesIO(data)) as z:
            info = z.getinfo(binary)
            if info.file_size>50000000:
                raise ValueError("TOOL_SIZE")
            payload = z.read(info)
        stage = TOOLS / (binary+".part")
        stage.write_bytes(payload)
        stage.chmod(0o755)
        stage.replace(drop)
        print(name,version)


if __name__=="__main__":
    install()
