import unittest
from forge_pack import ROOT
from forge_api import audit, audit_module, declarations


class ApiTests(unittest.TestCase):
    def test_nested_types_and_self(self):
        source = """function R.new(clock: (() -> number)?, data: {[string]: number}) end
function R.run(self: R, input: (number, number) -> (), ...: any) end"""
        result = declarations(source)
        self.assertEqual([d["arity"] for d in result], [2, 2])
        self.assertTrue(result[1]["explicitSelf"])
        self.assertTrue(result[1]["variadic"])

    def test_ignores_comments_and_strings(self):
        source = '''-- function X.fake()
--[=[function X.fake2()]=]
local s="function X.fake3()"
local t=[==[function X.fake4()]==]
function X.real(x: number) end'''
        self.assertEqual([x["name"] for x in declarations(source)], ["real"])

    def test_missing_and_ambiguous(self):
        m = {"id": "test", "path": "test.luau", "api": ["a(x)", "b()"]}
        result = audit_module(m, "function R.a(x) end\nfunction S.a(x) end")
        self.assertEqual(len(result["issues"]), 2)

    def test_current_registry(self):
        result = audit(ROOT)
        self.assertGreaterEqual(result["modulesChecked"], 69)
        self.assertGreater(result["signaturesMatched"], 200)
        self.assertEqual(result["issueCount"], 0,
                         [(r["id"], r["issues"]) for r in result["modules"] if r["issues"]])


if __name__ == "__main__":
    unittest.main()
