import json
import unittest
from forge_pack import ROOT
from forge_example import generate_example


class TradePlazaTests(unittest.TestCase):
    def test_export_authority(self):
        manifest, payload = generate_example(ROOT, "trade-plaza")
        self.assertEqual({m["id"] for m in manifest["modules"]},
                         {"trade-ledger", "trade-session", "trade-coordinator", "trade-invites", "remote-budget", "trade-protocol"})
        tree = json.loads(payload["default.project.json"])["tree"]
        self.assertEqual(tree["ReplicatedStorage"]["TradeRequest"]["$className"], "RemoteEvent")
        self.assertEqual(tree["ReplicatedStorage"]["TradeState"]["$className"], "RemoteEvent")
        self.assertEqual(sum(m["authority"] == "server" for m in manifest["installed"]), 7)
        self.assertEqual(sum(m["authority"] == "client" for m in manifest["installed"]), 1)
        self.assertTrue(all(m["path"] in payload for m in manifest["installed"]))

    def test_original_only(self):
        manifest, _ = generate_example(ROOT, "trade-plaza")
        self.assertTrue(all(m["source"].startswith(("library/", "templates/trade-plaza/"))
                            for m in manifest["installed"]))


if __name__ == "__main__":
    unittest.main()
