import json
import tempfile
import unittest
from pathlib import Path
from forge_pack import ROOT, plan, write_zip
from forge_project import generate
from forge_genre import load_presets, select


class GenreTests(unittest.TestCase):
    def test_all_presets_resolve_and_generate(self):
        presets = load_presets(ROOT)
        self.assertEqual(len(presets), 13)
        for genre in presets:
            with self.subTest(genre=genre):
                selection = select(ROOT, genre)
                source, _ = plan(ROOT, selection)
                manifest, payload = generate(ROOT, selection)
                self.assertEqual({m["id"] for m in source["modules"]},
                                 {m["id"] for m in manifest["modules"]})
                self.assertIn("default.project.json", payload)
                for m in manifest["modules"]:
                    self.assertIn(m["path"], payload)
                    if m["authority"] == "server":
                        self.assertTrue(m["instance"].startswith("ServerScriptService."))

    def test_extras_and_unknown(self):
        selected = select(ROOT, "farming", ["crop-plot", "party-roster"])
        self.assertEqual(selected.count("crop-plot"), 1)
        self.assertIn("party-roster", selected)
        with self.assertRaises(ValueError):
            select(ROOT, "missing")
        with self.assertRaises(ValueError):
            plan(ROOT, select(ROOT, "farming", ["missing"]))

    def test_malformed_preset(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "templates").mkdir()
            path = root / "templates/genre-presets.json"
            for presets in [
                [{"id": "bad", "description": "test", "modules": ["x", "x"]}],
                [{"id": "../bad", "description": "test", "modules": ["x"]}],
                [{"id": "x", "description": "", "modules": ["x"]}],
                [{"id": "x", "description": "test", "modules": []}],
            ]:
                path.write_text(json.dumps({"schemaVersion": 1, "presets": presets}))
                with self.assertRaises(ValueError):
                    load_presets(root)

    def test_build_archive(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "race.zip"
            manifest, payload = generate(ROOT, select(ROOT, "racing"), "RaceStarter")
            write_zip(out, manifest, payload)
            self.assertTrue(out.is_file())
            with self.assertRaises(FileExistsError):
                write_zip(out, manifest, payload)


if __name__ == "__main__":
    unittest.main()
