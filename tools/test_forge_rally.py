import json
import unittest
from forge_pack import ROOT
from forge_example import generate_example


class RallyTests(unittest.TestCase):
    def test_wiring_and_dependencies(self):
        manifest, payload = generate_example(ROOT, "checkpoint-rally")
        self.assertEqual({m["id"] for m in manifest["modules"]},
                         {"race-progress", "scoreboard", "player-stats", "race-motion", "race-gate-timing"})
        tree = json.loads(payload["default.project.json"])["tree"]
        self.assertEqual(set(tree["ServerScriptService"]) - {"$className"},
                         {"Rally", "RaceProgress", "Scoreboard", "PlayerStats", "RaceMotion", "RaceGateTiming"})
        self.assertNotIn("ReplicatedStorage", tree)
        self.assertEqual(sum(m["authority"] == "server" for m in manifest["installed"]), 6)
        self.assertEqual(sum(m["authority"] == "client" for m in manifest["installed"]), 1)

    def test_original_sources_only(self):
        manifest, payload = generate_example(ROOT, "checkpoint-rally")
        self.assertTrue(all(m["source"].startswith(("library/", "templates/checkpoint-rally/"))
                            and m["path"] in payload for m in manifest["installed"]))


if __name__ == "__main__":
    unittest.main()
