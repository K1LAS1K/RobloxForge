import unittest
from forge_pack import ROOT
from forge_discover import catalog, search


class DiscoveryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.info = catalog(ROOT)
        cls.rows = cls.info["modules"]

    def test_all_registered_payloads(self):
        self.assertEqual(len(self.rows), self.info["moduleCount"])
        self.assertEqual(self.info["presetCount"], 13)
        self.assertEqual(len({m["id"] for m in self.rows}), len(self.rows))
        self.assertTrue(all(len(m["sha256"]) == 64 and m["bytes"] > 0 for m in self.rows))
        self.assertTrue(all(m["summary"] and m["docs"] and m["api"] for m in self.rows))

    def test_exact_and_dependency(self):
        match = search(self.rows, "shop catalog")[0]
        self.assertEqual(match["id"], "shop-catalog")
        self.assertIn("resource-ledger", match["dependencyClosure"])

    def test_filters_and_unknown(self):
        rows = search(self.rows, authority="client", genre="arena")
        self.assertTrue(rows)
        self.assertTrue(all(m["authority"] == "client" and "arena" in m["genres"] for m in rows))
        self.assertTrue(search(self.rows, category="persistence"))
        self.assertEqual(search(self.rows, "unmatchablefoobar"), [])

    def test_order_is_stable(self):
        self.assertEqual(search(self.rows, "resource"), search(list(reversed(self.rows)), "resource"))


if __name__ == "__main__":
    unittest.main()
