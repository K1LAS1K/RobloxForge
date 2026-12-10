import unittest
from review_queue import merge

class ReviewQueueTests(unittest.TestCase):
    def test_aliases_and_gates(self):
        prefix="RobloxGames-main/"
        def row(name,sha,n=0):
            return dict(archive="RobloxGames-main.zip",path=prefix+name,sha256=sha,script_slots=n,readable_slots=n,nonempty_scripts=n,linked_sources=0)
        def item(name,release=None):
            return dict(archive="roblox-games",path=name,id=name,release=release or {})
        audit={"rows":[row("a.rbxl","a"*64),row("b.rbxl","a"*64),row("c.rbxl","b"*64,2),row("d.rbxl","c"*64)]}
        intake=[item("a.rbxl"),item("b.rbxl",{"path":"games/local.rbxl"}),item("c.rbxl"),item("d.rbxl")]
        g=merge(audit,intake)
        self.assertEqual([x["tier"] for x in g],["rights-first-scriptless","rights-and-code-review","mapped"])
        self.assertEqual(g[-1]["aliasCount"],2)
        self.assertFalse(any(x["publicationAuthorized"] for x in g))
        with self.assertRaises(ValueError):merge(audit,intake[:-1])
        intake[-1]["sourceSHA256"]="f"*64
        with self.assertRaises(ValueError):merge(audit,intake)
if __name__=="__main__":unittest.main()
