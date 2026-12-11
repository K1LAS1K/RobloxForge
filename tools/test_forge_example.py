import json
import tempfile
import unittest
from pathlib import Path
from forge_pack import ROOT, write_zip
from forge_verify import verify
from forge_example import EXAMPLES, generate_example


class ExampleTests(unittest.TestCase):
    def test_all_examples_standalone(self):
        with tempfile.TemporaryDirectory() as tmp:
            for name in EXAMPLES:
                with self.subTest(example=name):
                    manifest, payload = generate_example(ROOT, name)
                    project = json.loads(payload["default.project.json"])
                    def walk(node):
                        if "$path" in node:
                            self.assertIn(node["$path"], payload)
                            self.assertTrue(node["$path"].startswith("sources/"))
                        for key, child in node.items():
                            if not key.startswith("$"):
                                walk(child)
                    walk(project["tree"])
                    out = Path(tmp) / (name + ".zip")
                    write_zip(out, manifest, payload)
                    self.assertEqual(verify(out)["filesVerified"], len(payload))

    def test_deterministic(self):
        self.assertEqual(generate_example(ROOT, "control-arena"),
                         generate_example(ROOT, "control-arena"))

    def test_grid_assets_included(self):
        manifest, payload = generate_example(ROOT, "grid-world")
        assets = [m for m in manifest["installed"] if m["authority"] == "asset"]
        self.assertEqual(len(assets), 3)
        self.assertTrue(all(payload[m["path"]].startswith(b"<roblox") for m in assets))

    def test_unknown(self):
        with self.assertRaises(ValueError):
            generate_example(ROOT, "../other")

    def test_unapproved_path_and_authority(self):
        # Minimal copy of real allowlisted files, then modify only the project.
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            manifest, payload = generate_example(ROOT, "framework-starter")
            paths = ["registry.json", "LICENSE", "templates/framework-starter/default.project.json",
                     "templates/framework-starter/README.md"]
            paths.extend(m["source"] for m in manifest["installed"])
            for path in paths:
                dst = root / path
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.write_bytes((ROOT / path).read_bytes())
            file = root / "templates/framework-starter/default.project.json"
            original = json.loads(file.read_text())
            node = original["tree"]["ServerScriptService"]["SmokeTest"]
            node["$path"] = "../../src/server/Forge/Inventory.spec.luau"
            file.write_text(json.dumps(original))
            with self.assertRaisesRegex(ValueError, "unapproved"):
                generate_example(root, "framework-starter")
            original = json.loads((ROOT / "templates/framework-starter/default.project.json").read_text())
            original["tree"]["ReplicatedStorage"] = original["tree"].pop("ServerScriptService")
            file.write_text(json.dumps(original))
            with self.assertRaisesRegex(ValueError, "authority"):
                generate_example(root, "framework-starter")


if __name__ == "__main__":
    unittest.main()
