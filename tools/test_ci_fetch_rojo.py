import hashlib
import io
import tempfile
import unittest
import warnings
import zipfile
from pathlib import Path
from ci_fetch_rojo import unpack, PINNED


def zipped(entries):
    output = io.BytesIO()
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UserWarning)
        with zipfile.ZipFile(output, "w") as archive:
            for name, data in entries:
                archive.writestr(name, data)
    return output.getvalue()


class BootstrapTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.target = Path(tmp.name) / "rojo"

    def test_pins(self):
        self.assertIn(("Windows", "AMD64"), PINNED)
        self.assertIn(("Darwin", "arm64"), PINNED)
        self.assertTrue(all(len(v[1]) == 64 for v in PINNED.values()))

    def test_exact_member(self):
        data = zipped([("rojo", b"test"), ("../ignore", b"ignored")])
        digest = hashlib.sha256(data).hexdigest()
        unpack(data, digest, "rojo", self.target)
        self.assertEqual(self.target.read_bytes(), b"test")
        with self.assertRaises(FileExistsError):
            unpack(data, digest, "rojo", self.target)

    def test_hash_mismatch(self):
        data = zipped([("rojo", b"test")])
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            unpack(data, "0"*64, "rojo", self.target)
        self.assertFalse(self.target.exists())

    def test_missing_or_duplicate(self):
        for members in ([("other", b"x")], [("rojo", b"x"), ("rojo", b"y")]):
            data = zipped(members)
            with self.assertRaises(ValueError):
                unpack(data, hashlib.sha256(data).hexdigest(), "rojo", self.target)
        self.assertFalse(self.target.exists())


if __name__ == "__main__":
    unittest.main()
