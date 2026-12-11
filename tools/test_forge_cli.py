import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path
from forge_pack import ROOT
from forge_cli import export, main, overview, wizard
from forge_verify import verify


class CLITests(unittest.TestCase):
    def test_list(self):
        info = overview(ROOT)
        self.assertGreaterEqual(info["moduleCount"], 57)
        self.assertEqual(len(info["genres"]), 13)
        self.assertIn("control-arena", info["examples"])

    def test_search(self):
        with contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(main(["search", "capture point"], ROOT), 0)
        data = json.loads(out.getvalue())
        self.assertEqual(data["results"][0]["id"], "capture-point")

    def test_three_export_modes(self):
        with tempfile.TemporaryDirectory() as d:
            for i, kwargs in enumerate([{"genre": "farming"},
                                         {"example": "control-arena"},
                                         {"modules": ["shop-catalog"]}]):
                path = Path(d) / f"{i}.zip"
                manifest = export(ROOT, **kwargs, output=path)
                self.assertEqual(verify(path)["filesVerified"], len(manifest["files"]))
                with self.assertRaises(FileExistsError):
                    export(ROOT, **kwargs, output=path)

    def test_invalid_selection(self):
        for kwargs in ({}, {"genre":"rpg","example":"control-arena"},
                       {"example":"grid-world","extras":["inventory"]},
                       {"example":"grid-world","name":"Other"},
                       {"modules":["missing"]}):
            with self.subTest(kwargs=kwargs), self.assertRaises(ValueError):
                export(ROOT, **kwargs)
        with self.assertRaises(ValueError):
            export(ROOT, modules=["inventory"], output="bad.txt")

    def test_wizard_cancel_and_export(self):
        self.assertIsNone(wizard(ROOT, read=lambda _: "q", say=lambda _: None))
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "sample.zip"
            number = overview(ROOT)["examples"].index("control-arena") + 1
            answers = iter([str(number), str(path)])
            result = wizard(ROOT, read=lambda _: next(answers), say=lambda _: None)
            self.assertEqual(result["example"], "control-arena")
            self.assertTrue(path.is_file())
            self.assertGreater(verify(path)["filesVerified"], 0)

    def test_wizard_invalid(self):
        with self.assertRaises(ValueError):
            wizard(ROOT, read=lambda _: "999", say=lambda _: None)


if __name__ == "__main__":
    unittest.main()
