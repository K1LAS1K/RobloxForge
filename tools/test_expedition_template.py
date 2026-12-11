"""Check local wiring and authority of the original Crystal Expedition template."""
import json
import unittest
from pathlib import Path
from forge_pack import ROOT


class ExpeditionTemplateTests(unittest.TestCase):
    def test_project_wiring(self):
        template = ROOT / "templates/crystal-expedition"
        project = json.loads((template / "default.project.json").read_text())
        tree = project["tree"]
        self.assertEqual(project["name"], "CrystalExpedition")
        self.assertEqual(set(tree["ServerScriptService"]) - {"$className"}, {
            "Expedition", "ResourceLedger", "ObjectiveSet", "Cooldowns", "ResourceNode", "ExpeditionState"})
        self.assertNotIn("ReplicatedStorage", tree)
        scripts = tree["StarterPlayer"]["StarterPlayerScripts"]
        self.assertEqual(set(scripts) - {"$className"}, {"ExpeditionHUD"})
        paths = []
        def walk(node):
            if "$path" in node:
                path = (template / node["$path"]).resolve()
                self.assertTrue(path.is_relative_to(ROOT))
                self.assertTrue(path.is_file())
                self.assertNotIn("third-party", path.parts)
                self.assertFalse(path.name.endswith(".spec.luau"))
                paths.append(path)
            for value in node.values():
                if isinstance(value, dict):
                    walk(value)
        walk(tree)
        self.assertEqual(len(paths), 7)
        self.assertIn("SpawnLocation", tree["Workspace"])

    def test_registered_dependency_closure(self):
        from forge_pack import plan
        manifest, _ = plan(ROOT, ["expedition-state", "resource-node", "cooldowns"])
        self.assertEqual({m["id"] for m in manifest["modules"]}, {
            "expedition-state", "resource-node", "cooldowns", "resource-ledger", "objective-set"})
        self.assertTrue(all(m["authority"] == "server" for m in manifest["modules"]))


if __name__ == "__main__":
    unittest.main()
