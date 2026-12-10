import unittest
from review_xml import audit

class TestReview(unittest.TestCase):
    def test_numeric_require(self):
        result = audit(b'<roblox><Item class="Script"><Properties><ProtectedString name="Source">require(1234)</ProtectedString></Properties></Item></roblox>')
        self.assertEqual(result["scripts"][0]["signals"], ["numeric_require"])

    def test_primitive(self):
        result = audit(b'<roblox><Item class="Part"/></roblox>')
        self.assertEqual(result["scripts"], [])
        self.assertEqual(result["classCounts"], {"Part": 1})

    def test_missing_source(self):
        result = audit(b'<roblox><Item class="ModuleScript"/></roblox>')
        self.assertEqual(result["scripts"][0]["sourceLength"], 0)

    def test_wrong_root(self):
        with self.assertRaises(ValueError):
            audit(b'<unrelated/>')

if __name__ == "__main__":
    unittest.main()
