from pathlib import Path
import unittest
from tools.places import Place, references, encode_refs, strings, string, chunks
from tools.assemble import source_tree


class BinaryTests(unittest.TestCase):
    def test_deltas(self):
        refs=[0,2,8,-1,15000,104,20003]
        self.assertEqual(references(encode_refs(refs),len(refs)),refs)

    def test_lengths(self):
        self.assertEqual(strings(string(b"") + string(b"abc"),2),[b"",b"abc"])
        with self.assertRaises(ValueError):
            strings(string(b"a")+b"junk",1)

    def test_unknown_place(self):
        with self.assertRaisesRegex(ValueError,"BASELINE_HASH"):
            Place(b"wrong file")

    def test_truncated_chunk(self):
        with self.assertRaises(ValueError):
            list(chunks(bytes(32)+b"INST"+bytes(4)+bytes([99])+bytes(7)))

    def test_overlay(self):
        base=Path(__file__).resolve().parents[1]
        import tempfile
        import subprocess
        with tempfile.TemporaryDirectory() as tmp:
            f=Path(tmp)/"delta.rbxmx"
            subprocess.run([str(base/".tools/rojo"),"build","-o",str(f)],cwd=base,check=True)
            entries=list(source_tree(f))
        self.assertEqual(len(entries),len(list((base/"src").glob("*/*.lua"))))
        paths={entry[0]+"."+entry[2] for entry in entries}
        self.assertIn("ServerScriptService.Outpost",paths)
        self.assertIn("StarterPlayer.StarterPlayerScripts.Journal",paths)
        self.assertIn("ReplicatedStorage.Chart",paths)
