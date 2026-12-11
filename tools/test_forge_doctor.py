import json
import tempfile
import unittest
from pathlib import Path
from forge_pack import ROOT
from forge_project import generate
from forge_doctor import inspect, MANIFEST


class DoctorTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.manifest, payload = generate(ROOT, ["shop-catalog", "value-label"], "DoctorTest")
        for path, data in payload.items():
            file = self.root / path
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_bytes(data)
        (self.root / MANIFEST).write_text(json.dumps(self.manifest))

    def test_pristine(self):
        result = inspect(self.root)
        self.assertEqual(result["modulesVerified"], 3)
        self.assertEqual(result["projectName"], "DoctorTest")

    def test_modified_source(self):
        file = self.root / self.manifest["modules"][0]["path"]
        file.write_text("return {}")
        with self.assertRaisesRegex(ValueError, "modified"):
            inspect(self.root)

    def test_modified_manifest(self):
        self.manifest["modules"][0]["authority"] = "client"
        (self.root / MANIFEST).write_text(json.dumps(self.manifest))
        with self.assertRaisesRegex(ValueError, "manifest differs"):
            inspect(self.root)

    def test_extra_file(self):
        (self.root / "extra.server.luau").write_text("print('extra')")
        with self.assertRaisesRegex(ValueError, "unexpected"):
            inspect(self.root)

    def test_missing_file(self):
        (self.root / "README.md").unlink()
        with self.assertRaisesRegex(ValueError, "missing"):
            inspect(self.root)


if __name__ == "__main__":
    unittest.main()
