import struct, unittest, xml.etree.ElementTree as ET
from extract_native_animation import values, export, inspect_sequence

class AnimationTests(unittest.TestCase):
    def test_cframe_identity(self):
        self.assertEqual(values(b"\x02"+bytes(12),1,16),[[0,0,0,1,0,0,0,1,0,0,0,1]])
        with self.assertRaises(ValueError):values(b"\x03"+bytes(12),1,16)
    def test_native_tree(self):
        parsed=({1:"KeyframeSequence",2:"Keyframe",3:"Pose"},
            {1:{"Name":"Clip","Loop":False,"Priority":2},2:{"Name":"Keyframe","Time":0.5},3:{"Name":"Torso","CFrame":[0,0,0,1,0,0,0,1,0,0,0,1],"Weight":1,"EasingStyle":0,"EasingDirection":0}},
            {1:"Clip",2:"Keyframe",3:"Torso"},{2:1,3:2},{1:[2],2:[3],3:[]},[1])
        output,info=export(parsed,0)
        self.assertEqual(info["poses"],1)
        self.assertEqual(info["duration"],0.5)
        self.assertEqual({i.get("class") for i in ET.fromstring(output).iter("Item")},{"KeyframeSequence","Keyframe","Pose"})
        parsed[0][3]="Script"
        with self.assertRaises(ValueError):inspect_sequence(parsed,0)
if __name__=="__main__":unittest.main()
