import tempfile, unittest
from pathlib import Path
from library_catalog import safe,local_path,query,build,ROOT

class CatalogTests(unittest.TestCase):
    def test_paths(self):
        with tempfile.TemporaryDirectory() as d:
            root=Path(d);(root/"local.txt").write_text("test")
            self.assertEqual(safe(root,"local.txt"),root/"local.txt")
            for name in ("../local.txt","/etc/passwd","missing","a\\b"):
                with self.assertRaises(ValueError):safe(root,name)
        self.assertEqual(local_path("assets/models/legacy/manifest.json","x.rbxmx"),"assets/models/legacy/x.rbxmx")
        self.assertEqual(local_path("assets/manifest.json","assets/models/x.rbxmx"),"assets/models/x.rbxmx")
    def test_repository(self):
        rows,intake=build(ROOT,verify_hashes=True)
        self.assertEqual(len(intake),818)
        self.assertTrue(query(rows,"tower-defense",kind="game"))
        self.assertTrue(query(rows,"remote-router",kind="module"))
        self.assertTrue(query(rows,"dash-whoosh",kind="asset"))
        for term,kind in [("flipfall-obby","game"),("ro-quake-fire","asset"),("packt-snow","asset"),("particle-snowflake","asset"),("flipfall-checkpoint-pad","asset"),("r6-idle-breathe","asset")]:
            self.assertTrue(query(rows,term,kind=kind),term)
        for term,kind in [("modern-lighting","asset"),("photon-atmosphere","asset"),("minestuff-adaptation","game"),("wishing-castle-regeneration","game"),("sparse-voxel-grid","module")]:
            self.assertTrue(query(rows,term,kind=kind),term)
        self.assertEqual(len({r["path"] for r in rows}),len(rows))
        self.assertEqual(sum(bool(r["release"].get("path")) for r in intake),70)
if __name__=="__main__":unittest.main()
