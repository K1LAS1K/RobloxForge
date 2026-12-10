import json
import math
import unittest
import xml.etree.ElementTree as ET
from library_catalog import ROOT, load, safe

class PublishedParticles(unittest.TestCase):
    def test_all_source_instances_and_output(self):
        cases=[("bangla",27,15),("pvp",92,55),("demon",572,326)]
        inventory=load(ROOT,"knowledge/security/modern-particle-inventory.json")
        self.assertEqual(inventory["totalEmitters"],691)
        self.assertEqual(inventory["totalProfiles"],396)
        total=0
        for prefix,count,profiles in cases:
            folder="assets/models/"+prefix+"-particles"
            manifest=load(ROOT,folder+"/manifest.json")
            self.assertEqual(manifest["sourceInstances"],count)
            self.assertEqual(len(manifest["assets"]),profiles)
            indices=[]
            for a in manifest["assets"]:
                with self.subTest(asset=a["id"]):
                    indices.extend(a["sourceClassIndices"])
                    raw=safe(ROOT,a["path"]).read_bytes()
                    self.assertNotIn(b"<!",raw)
                    root=ET.fromstring(raw)
                    self.assertEqual(root.tag,"roblox")
                    self.assertEqual([i.get("class") for i in root.iter("Item")],["Part","ParticleEmitter"])
                    self.assertEqual(root.findtext(".//bool[@name='Enabled']"),"false")
                    self.assertEqual(root.findtext(".//bool[@name='CanCollide']"),"false")
                    self.assertIsNotNone(root.find(".//Content[@name='Texture']/null"))
                    self.assertEqual(len(root.findall(".//Content")),1)
                    self.assertNotIn(b"rbxasset",raw.lower())
                    self.assertLessEqual(float(root.findtext(".//float[@name='Rate']")),50)
                    self.assertGreaterEqual(float(root.findtext(".//float[@name='Rate']")),0)
                    props=root.find(".//Item[@class='ParticleEmitter']/Properties")
                    for child in props:
                        if child.tag in ("NumberRange","NumberSequence","ColorSequence","float"):
                            values=[float(v) for v in child.text.split()]
                            self.assertTrue(all(math.isfinite(v) for v in values))
                        if child.tag in ("NumberSequence","ColorSequence"):
                            step=3 if child.tag=="NumberSequence" else 5
                            times=values[::step]
                            self.assertEqual(times[0],0)
                            self.assertEqual(times[-1],1)
                            self.assertTrue(all(a<b for a,b in zip(times,times[1:])))
                    if a["sourceProperties"]["Rate"]=="Infinity":
                        self.assertEqual(a["adaptedProperties"]["Rate"],50)
            self.assertEqual(sorted(indices),list(range(count)))
            total+=len(manifest["assets"])
        self.assertEqual(total,396)
if __name__=="__main__":unittest.main()
