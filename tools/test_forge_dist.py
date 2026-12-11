import tempfile
import unittest
from pathlib import Path
from forge_pack import ROOT
from forge_example import EXAMPLES, generate_example
from forge_dist import assemble, check


class DistTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.path = Path(tmp.name) / "dist"

    @staticmethod
    def builder(root, example, output, rojo):
        manifest, _ = generate_example(root, example)
        output.write_bytes(b'<roblox version="4"/>')
        return {"projectVersion": manifest["projectVersion"], "rojoVersion": "fixture",
                "instanceClasses": {}}

    def test_complete_distribution(self):
        result = assemble(ROOT, self.path, builder=self.builder)
        self.assertEqual({x["id"] for x in result["examples"]}, set(EXAMPLES))
        self.assertEqual(check(self.path)["filesVerified"], 2 * len(EXAMPLES) + 2)
        self.assertEqual(len(list(self.path.iterdir())), 2 * len(EXAMPLES) + 4)
        with self.assertRaises(FileExistsError):
            assemble(ROOT, self.path, builder=self.builder)

    def test_tampering(self):
        assemble(ROOT, self.path, builder=self.builder)
        (self.path / "control-arena.rbxlx").write_text("modified")
        with self.assertRaisesRegex(ValueError, "mismatch"):
            check(self.path)

    def test_extra_file(self):
        assemble(ROOT, self.path, builder=self.builder)
        (self.path / "extra").write_text("extra")
        with self.assertRaisesRegex(ValueError, "unexpected"):
            check(self.path)

    def test_build_failure_leaves_no_output(self):
        def failed(*args):
            raise ValueError("fixture failure")
        with self.assertRaises(ValueError):
            assemble(ROOT, self.path, builder=failed)
        self.assertFalse(self.path.exists())

    def test_platform_independent_text(self):
        assemble(ROOT, self.path, builder=self.builder)
        for name in ("README.txt", "distribution.json", "SHA256SUMS"):
            self.assertNotIn(b"\r\n", (self.path / name).read_bytes())

    def test_checksum_tampering(self):
        assemble(ROOT, self.path, builder=self.builder)
        (self.path / "SHA256SUMS").write_text("bad")
        with self.assertRaisesRegex(ValueError, "checksum"):
            check(self.path)


if __name__ == "__main__":
    unittest.main()
