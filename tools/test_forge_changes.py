import copy
import json
import tempfile
import unittest
from pathlib import Path
from forge_pack import ROOT
from forge_changes import snapshot, compare, validate, read_snapshot, write_snapshot


class ChangesTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.original = snapshot(ROOT)

    def test_snapshot_roundtrip(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "baseline.json"
            write_snapshot(path, self.original)
            self.assertEqual(read_snapshot(path), self.original)
            with self.assertRaises(FileExistsError):
                write_snapshot(path, self.original)
        self.assertEqual(compare(self.original, snapshot(ROOT))["changed"], [])

    def test_source_change_propagates(self):
        new = copy.deepcopy(self.original)
        ledger = next(r for r in new["modules"] if r["id"] == "trade-ledger")
        ledger["sha256"] = "0" * 64
        result = compare(self.original, new)
        self.assertEqual([r["id"] for r in result["changed"]], ["trade-ledger"])
        self.assertTrue({"trade-session", "trade-coordinator", "trade-invites"} <= set(result["indirectlyAffected"]))
        self.assertIn("rpg", result["affectedGenres"])
        self.assertFalse(result["reviewRequired"])

    def test_api_removal(self):
        new = copy.deepcopy(self.original)
        row = next(r for r in new["modules"] if r["id"] == "trade-ledger")
        removed = row["api"].pop()
        result = compare(self.original, new)
        self.assertEqual(result["changed"][0]["removedApi"], [removed])
        self.assertTrue(result["reviewRequired"])

    def test_removal_and_addition(self):
        new = copy.deepcopy(self.original)
        row = next(r for r in new["modules"] if r["id"] == "trade-protocol")
        new["modules"].remove(row)
        result = compare(self.original, new)
        self.assertEqual(result["removed"], ["trade-protocol"])
        self.assertTrue(result["reviewRequired"])
        self.assertEqual(compare(new, self.original)["added"], ["trade-protocol"])

    def test_reject_invalid_graph(self):
        new = copy.deepcopy(self.original)
        new["modules"][0]["dependencies"] = ["not-registered"]
        with self.assertRaises(ValueError):
            validate(new)
        new = copy.deepcopy(self.original)
        a, b = new["modules"][:2]
        a["dependencies"], b["dependencies"] = [b["id"]], [a["id"]]
        with self.assertRaisesRegex(ValueError, "cycle"):
            validate(new)

    def test_duplicate_json_keys(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "bad.json"
            path.write_text('{"schemaVersion":1,"schemaVersion":1}')
            with self.assertRaisesRegex(ValueError, "duplicate"):
                read_snapshot(path)


if __name__ == "__main__":
    unittest.main()
