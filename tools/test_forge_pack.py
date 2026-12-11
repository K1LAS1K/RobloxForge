import hashlib
import json
import tempfile
import unittest
import zipfile
from pathlib import Path
from forge_pack import plan, write_zip


class ForgePackTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "library").mkdir()
        (self.root / "LICENSE").write_text("MIT test fixture")
        self.modules = []
        for mid, deps in (("base", []), ("feature", ["base"])):
            path = f"library/{mid}.luau"
            (self.root / path).write_text("return {}")
            self.modules.append(dict(id=mid, path=path, status="implemented",
                                     authority="server", dependencies=deps))
        self.save()

    def save(self):
        (self.root / "registry.json").write_text(json.dumps(dict(schemaVersion=1, modules=self.modules)))

    def test_transitive_and_deterministic(self):
        manifest, payload = plan(self.root, ["feature", "feature"])
        self.assertEqual([m["id"] for m in manifest["modules"]], ["base", "feature"])
        a, b = self.root / "a.zip", self.root / "b.zip"
        write_zip(a, manifest, payload)
        write_zip(b, manifest, payload)
        self.assertEqual(a.read_bytes(), b.read_bytes())
        with zipfile.ZipFile(a) as archive:
            for file in manifest["files"]:
                self.assertEqual(hashlib.sha256(archive.read(file["path"])).hexdigest(), file["sha256"])
        with self.assertRaises(FileExistsError):
            write_zip(a, manifest, payload)

    def test_bad_dependency(self):
        self.modules[0]["dependencies"] = ["feature"]
        self.save()
        with self.assertRaisesRegex(ValueError, "cycle"):
            plan(self.root, ["feature"])
        self.modules[0]["dependencies"] = ["missing"]
        self.save()
        with self.assertRaisesRegex(ValueError, "unknown"):
            plan(self.root, ["feature"])

    def test_authority(self):
        self.modules[1]["authority"] = "client"
        self.save()
        with self.assertRaisesRegex(ValueError, "authority"):
            plan(self.root, ["feature"])

    def test_invalid_payloads(self):
        for path in ("../a.luau", "library/third-party/a.luau", "library/missing.luau"):
            self.modules[0]["path"] = path
            self.save()
            with self.assertRaises(ValueError):
                plan(self.root, ["base"])
        self.modules[0]["path"] = "library/base.luau"
        self.save()
        (self.root / "library/base.luau").write_text("version https://git-lfs.github.com/spec/v1\n")
        with self.assertRaisesRegex(ValueError, "LFS pointer"):
            plan(self.root, ["base"])

    def test_tests_opt_in(self):
        self.modules[0].update(test="library/base.spec.luau", testEnvironment="luau-cli")
        (self.root / "library/base.spec.luau").write_text("assert(true)")
        self.save()
        self.assertNotIn("library/base.spec.luau", plan(self.root, ["base"])[1])
        self.assertIn("library/base.spec.luau", plan(self.root, ["base"], True)[1])

    def test_duplicate_id(self):
        self.modules.append(self.modules[0].copy())
        self.save()
        with self.assertRaisesRegex(ValueError, "duplicate"):
            plan(self.root, ["feature"])


if __name__ == "__main__":
    unittest.main()
