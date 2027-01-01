import tempfile
from pathlib import Path
import subprocess
import unittest
from tools.rights import review_tree,review_file,ROOT


class RightsTests(unittest.TestCase):
    def test_audio(self):
        self.assertTrue(review_file(ROOT/"assets/dock.wav").startswith(b"RIFF"))

    def test_overlay(self):
        with tempfile.TemporaryDirectory() as temp:
            file=Path(temp)/"delta.rbxmx"
            subprocess.run([str(ROOT/".tools/rojo"),"build","-o",str(file)],cwd=ROOT,check=True)
            self.assertGreater(review_tree(file),0)
            source=file.read_text()
            file.write_text(source.replace("</roblox>",'<Item class="Sound"></Item></roblox>'))
            with self.assertRaises(ValueError):
                review_tree(file)
            file.write_text(source.replace("Tidewatch","Altered",1))
            with self.assertRaises(ValueError):
                review_tree(file)
