import json
import unittest
from forge_pack import ROOT
from forge_example import generate_example


class HarvestTests(unittest.TestCase):
    def test_modules_and_authority(self):
        manifest, payload = generate_example(ROOT, "harvest-valley")
        self.assertEqual({m["id"] for m in manifest["modules"]},
                         {"farm-session", "farm-plot", "crop-plot", "resource-ledger", "shop-catalog", "objective-set", "quest-reward", "quest-chain"})
        tree = json.loads(payload["default.project.json"])["tree"]
        self.assertEqual(set(tree["ServerScriptService"]) - {"$className"},
                         {"Harvest", "FarmSession", "FarmPlot", "CropPlot", "ResourceLedger", "ShopCatalog", "ObjectiveSet", "QuestReward", "QuestChain"})
        self.assertEqual(sum(m["authority"] == "server" for m in manifest["installed"]), 9)
        self.assertEqual(sum(m["authority"] == "client" for m in manifest["installed"]), 1)
        self.assertNotIn("ReplicatedStorage", tree)

    def test_deterministic_payload(self):
        manifest, payload = generate_example(ROOT, "harvest-valley")
        self.assertEqual((manifest, payload), generate_example(ROOT, "harvest-valley"))
        self.assertTrue(all(m["source"].startswith(("library/", "templates/harvest-valley/"))
                            and m["path"] in payload for m in manifest["installed"]))


if __name__ == "__main__":
    unittest.main()
