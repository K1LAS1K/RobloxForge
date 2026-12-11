import json
import tempfile
import unittest
import zipfile
from pathlib import Path
from forge_pack import write_zip
from forge_project import generate, SERVICES


class ProjectTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root / "LICENSE").write_text("fixture")
        self.modules = []
        for mid, authority, deps in [
            ("private", "server", ["common"]),
            ("common", "shared", []),
            ("hud", "client", ["common"]),
        ]:
            path = f"library/{authority}/{mid}.luau"
            target = self.root / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text("return {}")
            self.modules.append(dict(id=mid, path=path, authority=authority,
                                     status="implemented", dependencies=deps))
        self.save()

    def save(self):
        (self.root / "registry.json").write_text(json.dumps(
            dict(schemaVersion=1, projectVersion="test", modules=self.modules)))

    def test_authority_mapping_and_dependencies(self):
        manifest, payload = generate(self.root, ["private", "hud"])
        tree = json.loads(payload["default.project.json"])["tree"]
        self.assertEqual(len(manifest["modules"]), 3)
        for module in manifest["modules"]:
            instance = module["instance"].split(".")
            node = tree
            for part in instance:
                node = node[part]
            self.assertEqual(node["$path"], module["path"])
            self.assertIn(module["path"], payload)
            self.assertTrue(module["instance"].startswith(SERVICES[module["authority"]] + "."))
        self.assertNotIn("private", str(tree["ReplicatedStorage"]))
        self.assertNotIn("private", str(tree["StarterPlayer"]))
        self.assertIn("SpawnLocation", tree["Workspace"])

    def test_archive_is_deterministic_and_complete(self):
        manifest, payload = generate(self.root, ["private", "hud"], "Demo")
        a, b = self.root / "one.zip", self.root / "two.zip"
        write_zip(a, manifest, payload)
        write_zip(b, manifest, payload)
        self.assertEqual(a.read_bytes(), b.read_bytes())
        with zipfile.ZipFile(a) as archive:
            self.assertEqual(set(archive.namelist()), set(payload) | {"forge-manifest.json"})
            self.assertEqual(json.loads(archive.read("default.project.json"))["name"], "Demo")
        self.assertFalse(any(p.endswith(".spec.luau") for p in payload))

    def test_name_and_boundary(self):
        with self.assertRaises(ValueError):
            generate(self.root, ["private"], "../Bad")
        self.modules[2]["dependencies"] = ["private"]
        self.save()
        with self.assertRaisesRegex(ValueError, "authority"):
            generate(self.root, ["hud"])

    def test_module_folder_collision(self):
        path = "library/server/private/child.luau"
        target = self.root / path
        target.parent.mkdir()
        target.write_text("return {}")
        self.modules.append(dict(id="zchild", path=path, authority="server",
                                 status="implemented", dependencies=[]))
        self.save()
        with self.assertRaisesRegex(ValueError, "collision"):
            generate(self.root, ["private", "zchild"])


if __name__ == "__main__":
    unittest.main()
