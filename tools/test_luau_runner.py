"""Test the original CLI runner without invoking a third-party executable."""
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from forge_pack import ROOT
from test_luau import prepare, run


class RunnerTests(unittest.TestCase):
    def test_real_registry_coverage(self):
        sources, specs = prepare(ROOT)
        self.assertGreaterEqual(len(sources), 50)
        self.assertEqual(len({source for _, source in sources}), len(sources))
        kit = [ids for path, ids in specs.items() if path.name == "GameplayKit.spec.luau"]
        self.assertEqual(len(kit), 1)
        self.assertEqual(set(kit[0]), {"weighted-pool", "checkpoint-state", "spectator-roster"})
        covered = {mid for ids in specs.values() for mid in ids}
        self.assertTrue({"inventory", "progression", "rate-limiter", "payload-schema", "session-gate", "replay-window"} <= covered)
        self.assertFalse({"launch-pad-rules", "storm-plan"} & covered)

    def test_commands_once_per_source_and_spec(self):
        sources, specs = prepare(ROOT)
        with patch("test_luau.subprocess.run") as call:
            result = run(ROOT, "luau", "luau-compile")
        self.assertEqual(call.call_count, len(sources) + len(specs))
        self.assertEqual(result["uniquePassedSpecs"], len(specs))
        self.assertEqual(result["modulesWithPassedSpecs"], sum(map(len, specs.values())))

    def test_invalid_environment(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            (root / "LICENSE").write_text("fixture")
            (root / "library").mkdir()
            (root / "library/x.luau").write_text("return {}")
            reg = {"schemaVersion": 1, "modules": [{"id": "x", "path": "library/x.luau",
                   "authority": "server", "status": "implemented", "dependencies": [],
                   "testEnvironment": "unknown"}]}
            (root / "registry.json").write_text(json.dumps(reg))
            with self.assertRaisesRegex(ValueError, "environment"):
                prepare(root)


if __name__ == "__main__":
    unittest.main()
