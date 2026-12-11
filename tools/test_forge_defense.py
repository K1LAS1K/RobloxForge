import json
import unittest
from forge_pack import ROOT
from forge_example import generate_example


class DefenseTests(unittest.TestCase):
    def test_exact_modules_and_authority(self):
        manifest, payload = generate_example(ROOT, "crystal-defense")
        self.assertEqual({m["id"] for m in manifest["modules"]},
                         {"wave-plan", "wave-director", "tower-target", "vitality",
                          "resource-ledger", "cooldowns", "tower-upgrade", "enemy-profile", "splash-targets"})
        tree = json.loads(payload["default.project.json"])["tree"]
        self.assertEqual(set(tree["ServerScriptService"]) - {"$className"},
                         {"Defense", "WavePlan", "WaveDirector", "TowerTarget",
                          "Vitality", "ResourceLedger", "Cooldowns", "TowerUpgrade", "EnemyProfile", "SplashTargets"})
        self.assertEqual(sum(m["authority"] == "server" for m in manifest["installed"]), 10)
        self.assertEqual(sum(m["authority"] == "client" for m in manifest["installed"]), 1)
        self.assertNotIn("ReplicatedStorage", tree)

    def test_deterministic_original_payload(self):
        first = generate_example(ROOT, "crystal-defense")
        self.assertEqual(first, generate_example(ROOT, "crystal-defense"))
        self.assertTrue(all(m["source"].startswith(("library/", "templates/crystal-defense/"))
                            and m["path"] in first[1] for m in first[0]["installed"]))


if __name__ == "__main__":
    unittest.main()
