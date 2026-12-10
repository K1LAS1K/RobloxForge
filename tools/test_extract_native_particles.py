import math
import struct
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path
from extract_native_particles import adapted,decode,xml_asset,inspect,export_archive

class ParticleTests(unittest.TestCase):
    def test_decode(self):
        self.assertEqual(decode(struct.pack("<ffff",.25,.5,1,2),2,23),[[.25,.5],[1.,2.]])
        data=struct.pack("<Iffffff",2,0,0,0,1,1,0)
        self.assertEqual(decode(data,1,21),[[[0.,0.,0.],[1.,1.,0.]]])
        with self.assertRaises(ValueError):decode(data[:-1],1,21)
        with self.assertRaises(ValueError):decode(struct.pack("<ff",math.inf,2),1,23)
        with self.assertRaises(ValueError):inspect(b"not a binary")
        encoded=((0x7f800000<<1)&0xffffffff).to_bytes(4,"big")
        with self.assertRaises(ValueError):decode(encoded,1,4)
        self.assertEqual(decode(encoded,1,4,True),["Infinity"])
    def test_adapt(self):
        src={"Enabled":True,"Rate":1000,"Lifetime":[1,100],"LightEmission":3,
             "SpreadAngle":[-360,360],"FlipbookLayout":2,
             "Color":[[0,1,0,0,0],[1,1,1,1,0]],"Size":[[0,0,0],[1,100,10]],
             "Transparency":[[0,.5,1],[1,1,0]]}
        p=adapted(src)
        self.assertFalse(p["Enabled"]);self.assertEqual(p["Rate"],50)
        self.assertEqual(adapted({**src,"Rate":"Infinity"})["Rate"],50)
        self.assertEqual(adapted({**src,"Transparency":[[0,0,0],[0,.4,0],[1,1,0]]})["Transparency"],[[0,.4,0],[1,1,0]])
        self.assertEqual(p["Lifetime"],[1,8]);self.assertEqual(p["SpreadAngle"],[-180,180])
        self.assertNotIn("FlipbookLayout",p);self.assertEqual(p["Transparency"][0],[0,.5,.5])
        root=ET.fromstring(xml_asset("test",p))
        self.assertEqual([i.get("class") for i in root.iter("Item")],["Part","ParticleEmitter"])
        self.assertIsNotNone(root.find(".//Content[@name='Texture']/null"))
        self.assertEqual(root.findtext(".//bool[@name='Enabled']"),"false")
    def test_rights(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(ValueError):export_archive(Path(tmp)/"x.zip",Path(tmp)/"out",False)
            self.assertFalse((Path(tmp)/"out").exists())
if __name__=="__main__":unittest.main()
