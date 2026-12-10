"""Validate local source-derived primitive assets and exact inactive references."""
import hashlib
import json
import math
import unittest
import xml.etree.ElementTree as ET
from library_catalog import ROOT, load, safe

PACKS=("assets/models/brick-building","assets/models/packt-obby-parts")
PARTS={"Part","WedgePart","CornerWedgePart"}
CLASSES=PARTS|{"Model","Folder","Tool","IntValue","StringValue","Vector3Value"}
PROPS={"Name","Anchored","CanCollide","CanTouch","Material","BrickColor","Color","TopSurface","BottomSurface","shape","size","CFrame","Value","RequiresHandle","CanBeDropped","Enabled"}
TAGS={"string","bool","token","int","int64","Vector3","CoordinateFrame","Color3"}

def git_blob(raw):
    return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()

def finite(node,keys):
    values=[float(node.findtext(k)) for k in keys]
    if not all(math.isfinite(v) for v in values):raise ValueError("nonfinite component")
    return values

class NativeSourcePackTests(unittest.TestCase):
    def test_native_packs(self):
        for folder,count in zip(PACKS,(86,9)):
            manifest=load(ROOT,folder+"/manifest.json")
            self.assertEqual(len(manifest["assets"]),count)
            for asset in manifest["assets"]:
                with self.subTest(asset=asset["id"]):
                    raw=safe(ROOT,asset["path"]).read_bytes()
                    self.assertNotIn(b"<!",raw)
                    root=ET.fromstring(raw)
                    self.assertEqual(root.tag,"roblox")
                    self.assertEqual(len(root.findall("Item")),1)
                    items=list(root.iter("Item"))
                    self.assertEqual(len({i.get("referent") for i in items}),len(items))
                    self.assertEqual(sum(i.get("class") in PARTS for i in items),asset["partCount"])
                    for i in items:
                        self.assertIn(i.get("class"),CLASSES)
                        props=i.find("Properties")
                        self.assertIsNotNone(props)
                        for v in props:
                            self.assertIn(v.tag,TAGS)
                            self.assertIn(v.get("name"),PROPS)
                        if i.get("class") in PARTS:
                            self.assertEqual(props.findtext("bool[@name='CanTouch']"),"false")
                            size=finite(props.find("Vector3[@name='size']"),"XYZ")
                            self.assertTrue(all(0<v<=512 for v in size))
                            cf=props.find("CoordinateFrame[@name='CFrame']")
                            finite(cf,"XYZ")
                            m=finite(cf,[f"R{x}{y}" for x in range(3) for y in range(3)])
                            for x in range(3):
                                for y in range(3):
                                    self.assertAlmostEqual(sum(m[3*x+k]*m[3*y+k] for k in range(3)),float(x==y),places=6)
                            det=m[0]*(m[4]*m[8]-m[5]*m[7])-m[1]*(m[3]*m[8]-m[5]*m[6])+m[2]*(m[3]*m[7]-m[4]*m[6])
                            self.assertAlmostEqual(det,1.0,places=6)
        brick=load(ROOT,PACKS[0]+"/manifest.json")
        self.assertEqual(sum(a["partCount"] for a in brick["assets"]),168)
        self.assertEqual(len({(tuple(a["dimensions"]),a["subtype"]) for a in brick["assets"]}),86)
        self.assertEqual(sum(len(p["colors"]) for p in load(ROOT,PACKS[0]+"/palettes.json")["palettes"]),49)
        obby=load(ROOT,PACKS[1]+"/manifest.json")
        self.assertEqual(len(obby["sourceNodes"]),10)
        self.assertEqual({n["sourceRef"] for n in obby["sourceNodes"]},{5,7,10,14,18,22,26,30,34,49})
        layout=ET.parse(safe(ROOT,PACKS[1]+"/local-obstacle-layout.rbxmx"))
        self.assertEqual({i.findtext("Properties/string[@name='Name']") for i in layout.iter("Item") if i.get("class")=="Folder"},{"KillParts","DamageParts","SpawnParts","RewardParts","ShopParts"})
    def test_reference_bytes(self):
        brick=load(ROOT,PACKS[0]+"/manifest.json")
        for path,digest in brick["sourceFiles"].items():
            self.assertEqual(git_blob(safe(ROOT,PACKS[0]+"/reference/"+path+".txt").read_bytes()),digest)
        folder="library/third-party/packt-reviewed-reference"
        for row in load(ROOT,folder+"/manifest.json")["files"]:
            self.assertEqual(git_blob(safe(ROOT,folder+"/"+row["path"]+".txt").read_bytes()),row["gitBlob"])

if __name__=="__main__":unittest.main()
