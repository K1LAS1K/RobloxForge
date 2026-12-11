import json
import unittest
from forge_pack import ROOT, plan


class ControlArenaTests(unittest.TestCase):
    def test_wiring(self):
        folder = ROOT / "templates/control-arena"
        tree = json.loads((folder / "default.project.json").read_text())["tree"]
        self.assertEqual(set(tree["ServerScriptService"]) - {"$className"},
                         {"Arena", "CapturePoint", "TeamRoster", "TeamScore"})
        self.assertEqual(set(tree["StarterPlayer"]["StarterPlayerScripts"]) - {"$className"}, {"ArenaHUD"})
        self.assertNotIn("ReplicatedStorage", tree)
        paths = []
        def walk(node):
            if "$path" in node:
                p = (folder / node["$path"]).resolve()
                self.assertTrue(p.is_relative_to(ROOT) and p.is_file())
                self.assertFalse(p.name.endswith(".spec.luau"))
                paths.append(p)
            for value in node.values():
                if isinstance(value, dict):
                    walk(value)
        walk(tree)
        self.assertEqual(len(paths), 5)

    def test_modules(self):
        manifest, _ = plan(ROOT, ["capture-point", "team-roster", "team-score"])
        self.assertEqual({m["id"] for m in manifest["modules"]},
                         {"capture-point", "team-roster", "team-score"})
        self.assertTrue(all(m["authority"] == "server" for m in manifest["modules"]))


if __name__ == "__main__":
    unittest.main()
