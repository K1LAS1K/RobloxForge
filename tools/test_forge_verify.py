import hashlib
import json
import tempfile
import unittest
import warnings
import zipfile
from pathlib import Path
from forge_pack import ROOT, plan, write_zip
from forge_project import generate
from forge_verify import verify, MANIFEST


class VerifyTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.path = Path(tmp.name) / "test.zip"

    def make(self, entries, records=None):
        if records is None:
            records = [{"path": name, "bytes": len(content),
                        "sha256": hashlib.sha256(content).hexdigest()}
                       for name, content in entries]
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", UserWarning)
            with zipfile.ZipFile(self.path, "w") as z:
                for name, data in entries:
                    z.writestr(name, data)
                z.writestr(MANIFEST, json.dumps({"schemaVersion": 1, "files": records}))

    def test_real_outputs(self):
        for builder in (plan, generate):
            manifest, payload = builder(ROOT, ["resource-ledger", "value-label"])
            write_zip(self.path, manifest, payload)
            self.assertEqual(verify(self.path)["filesVerified"], len(payload))
            self.path.unlink()

    def test_tampered_and_unlisted(self):
        entries = [("LICENSE", b"MIT"), ("a.luau", b"changed")]
        records = [{"path": n, "bytes": len(b), "sha256": hashlib.sha256(b).hexdigest()}
                   for n, b in entries]
        records[1]["sha256"] = "0" * 64
        self.make(entries, records)
        with self.assertRaisesRegex(ValueError, "hash"):
            verify(self.path)
        self.make(entries, records[:1])
        with self.assertRaises(ValueError):
            verify(self.path)

    def test_unsafe_paths(self):
        for name in ("../bad", "/bad", "x\\bad", "NUL.txt", "a/../b", "a."):
            self.make([("LICENSE", b"MIT"), (name, b"x")])
            with self.subTest(name=name), self.assertRaises(ValueError):
                verify(self.path)

    def test_duplicates_collisions(self):
        for names in (("A", "a"), ("a", "a"), ("a", "a/b")):
            self.make([("LICENSE", b"MIT"), *((n, b"x") for n in names)])
            with self.assertRaises(ValueError):
                verify(self.path)

    def test_symlink(self):
        with zipfile.ZipFile(self.path, "w") as z:
            info = zipfile.ZipInfo("link")
            info.create_system = 3
            info.external_attr = 0o120777 << 16
            z.writestr(info, b"target")
        with self.assertRaises(ValueError):
            verify(self.path)


if __name__ == "__main__":
    unittest.main()
