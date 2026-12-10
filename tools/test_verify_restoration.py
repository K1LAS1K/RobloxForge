import struct
import unittest
from verify_restoration import compare,parse,verify_packt

def chunk(tag,body):
    return struct.pack("<4sIII",tag,0,len(body),0)+body

def text(x):
    return struct.pack("<I",len(x))+x

def fixture(value,other=b"parent"):
    return b"<roblox!\x89\xff\r\n\x1a\n"+bytes(18)+chunk(b"INST",struct.pack("<I",1)+text(b"Script")+b"\0"+struct.pack("<I",1))+chunk(b"PROP",struct.pack("<I",1)+text(b"Source")+b"\x01"+text(value))+chunk(b"PRNT",other)+chunk(b"END\0",b"</roblox>")

class RestorationTests(unittest.TestCase):
    def test_allowlist(self):
        a,b=fixture(b"old"),fixture(b"new")
        self.assertEqual(compare(a,b,["Script.Source"]),["Script.Source"])
        with self.assertRaises(ValueError):compare(a,b,[])
        with self.assertRaises(ValueError):compare(a,fixture(b"new",b"changed"),["Script.Source"])
        with self.assertRaises(ValueError):parse(a+b"extra")
    def test_actual_packt_payload(self):
        m,raw=verify_packt()
        self.assertEqual(m["originalScriptSlots"],9)
        self.assertGreater(len(raw),1000)
if __name__=="__main__":unittest.main()
