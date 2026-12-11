import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from forge_pack import ROOT
from forge_place import build_place, validate_place, ROJO_VERSION

XML = b'<roblox version="4"><Item class="Workspace"/><Item class="ServerScriptService"/><Item class="Script"/><Item class="ModuleScript"/></roblox>'


class PlaceTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.executable = self.root / "rojo"
        self.executable.write_text("fixture")
        self.out = self.root / "example.rbxlx"
        self.calls = []

    def run_fixture(self, args, **kwargs):
        self.calls.append(args)
        self.assertTrue(kwargs["check"])
        self.assertTrue((kwargs["cwd"] / "default.project.json").is_file())
        if args[1] == "--version":
            return SimpleNamespace(stdout="Rojo " + ROJO_VERSION + "\n")
        Path(args[-1]).write_bytes(XML)
        return SimpleNamespace(stdout="built")

    def test_build_and_no_overwrite(self):
        report = build_place(ROOT, "control-arena", self.out, self.executable, self.run_fixture)
        self.assertEqual(self.out.read_bytes(), XML)
        self.assertEqual(report["instanceClasses"]["Script"], 1)
        self.assertEqual(len(report["sha256"]), 64)
        self.assertEqual(len(self.calls), 2)
        with self.assertRaises(FileExistsError):
            build_place(ROOT, "control-arena", self.out, self.executable, self.run_fixture)

    def test_wrong_version(self):
        with self.assertRaisesRegex(ValueError, "expected Rojo"):
            build_place(ROOT, "control-arena", self.out, self.executable,
                        lambda *a, **k: SimpleNamespace(stdout="Rojo 6.0.0"))
        self.assertFalse(self.out.exists())

    def test_invalid_output(self):
        def malformed(args, **kwargs):
            if args[1] == "--version":
                return SimpleNamespace(stdout="Rojo " + ROJO_VERSION)
            Path(args[-1]).write_text("<roblox/>")
        with self.assertRaises(ValueError):
            build_place(ROOT, "control-arena", self.out, self.executable, malformed)
        self.assertFalse(self.out.exists())

    def test_xml_rejection(self):
        for data in (b"", b"<root/>", b"<!DOCTYPE roblox><roblox/>", b"<roblox/>"):
            with self.subTest(data=data), self.assertRaises(ValueError):
                validate_place(data)

    def test_invalid_extension(self):
        with self.assertRaises(ValueError):
            build_place(ROOT, "control-arena", self.root / "game.zip", self.executable, self.run_fixture)
        self.assertEqual(self.calls, [])


if __name__ == "__main__":
    unittest.main()
