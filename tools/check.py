from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]


def tests():
    cases=sorted(p for p in (ROOT/"tests").glob("*.luau") if not p.name.endswith(".client.luau"))
    if not cases:
        raise ValueError("TESTS_MISSING")
    for case in cases:
        subprocess.run([str(ROOT/".tools/lune"),"run",str(case)],cwd=ROOT,check=True,timeout=30)
    subprocess.run([sys.executable,"-m","unittest","discover","tests"],cwd=ROOT,check=True)
    print("Passed",len(cases),"Luau suites")


if __name__=="__main__":
    tests()
