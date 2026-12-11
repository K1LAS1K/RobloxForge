import json
import unittest
from forge_pack import ROOT
from forge_example import generate_example


class GuardEscapeTests(unittest.TestCase):
    def test_export_wiring(self):
        manifest, payload = generate_example(ROOT, "guard-escape")
        self.assertEqual({m["id"] for m in manifest["modules"]},
                         {"grid-path", "waypoint-cursor", "npc-decision"})
        tree = json.loads(payload["default.project.json"])["tree"]
        self.assertEqual(set(tree["ServerScriptService"]) - {"$className"},
                         {"GuardEscape", "GridPath", "WaypointCursor", "NpcDecision"})
        self.assertEqual(set(tree["StarterPlayer"]["StarterPlayerScripts"]) - {"$className"},
                         {"GuardHUD"})
        self.assertEqual(len(manifest["installed"]), 5)
        self.assertTrue(all(m["path"] in payload for m in manifest["installed"]))

    def test_original_sources_only(self):
        manifest, _ = generate_example(ROOT, "guard-escape")
        self.assertTrue(all(m["source"].startswith(("library/world/", "templates/guard-escape/"))
                            for m in manifest["installed"]))
        self.assertEqual(sum(m["authority"] == "client" for m in manifest["installed"]), 1)


if __name__ == "__main__":
    unittest.main()
