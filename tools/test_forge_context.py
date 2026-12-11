import json
import tempfile
import unittest
from pathlib import Path
from forge_pack import ROOT
from forge_context import generate_context, export_context
from forge_verify import verify
from forge_cli import main
import contextlib
import io


class ContextTests(unittest.TestCase):
    def test_dependencies_and_contract_deduplication(self):
        manifest, payload = generate_context(ROOT, modules=["trade-invites"])
        index = json.loads(payload["context-index.json"])
        self.assertEqual({m["id"] for m in index["modules"]},
                         {"trade-ledger", "trade-session", "trade-coordinator", "trade-invites"})
        self.assertEqual(index["requested"], ["trade-invites"])
        for row in index["modules"]:
            self.assertIn(row["source"], payload)
            self.assertIn(row["contract"], payload)
            self.assertTrue(row["api"])
            self.assertTrue(all(e["line"] >= 1 for e in row["api"]))
        self.assertEqual(len([p for p in payload if p == "library/systems/README.md"]), 1)
        self.assertFalse(any(p.endswith(".spec.luau") for p in payload))
        self.assertEqual(manifest["kind"], "agent-context")

    def test_genre_deterministic(self):
        first = generate_context(ROOT, genre="rpg")
        self.assertEqual(first, generate_context(ROOT, genre="rpg"))
        self.assertEqual(json.loads(first[1]["context-index.json"])["genre"], "rpg")
        self.assertTrue(all(not p.startswith(("assets/", "games/")) for p in first[1]))

    def test_archive_and_no_overwrite(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "context.zip"
            manifest = export_context(ROOT, modules=["npc-decision"], output=path)
            self.assertEqual(verify(path)["filesVerified"], len(manifest["files"]))
            with self.assertRaises(FileExistsError):
                export_context(ROOT, modules=["npc-decision"], output=path)

    def test_invalid_selection(self):
        for kwargs in ({}, {"genre": "rpg", "modules": ["inventory"]},
                       {"genre": "missing"}, {"modules": ["missing"]}, {"modules": []}):
            with self.subTest(kwargs=kwargs), self.assertRaises(ValueError):
                generate_context(ROOT, **kwargs)

    def test_unified_cli(self):
        with contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(main(["context", "--modules", "grid-path"], ROOT), 0)
        self.assertEqual(json.loads(out.getvalue())["requested"], ["grid-path"])


if __name__ == "__main__":
    unittest.main()
