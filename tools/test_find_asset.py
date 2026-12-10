import json
import tempfile
import unittest
from pathlib import Path
from find_asset import search

class FindAssetTests(unittest.TestCase):
    def test_filters_and_merge(self):
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            for name,rows in {
                "one":[{"id":"42","uses":{"Sound.SoundId":3,"Script.Source":1},"placeCount":2,"examplePlace":"a"},{"id":"99","uses":{"Animation.AnimationId":2},"placeCount":1,"examplePlace":"b"}],
                "two":[{"id":"42","uses":{"Sound.SoundId":2},"placeCount":1,"examplePlace":"c"}]
            }.items():
                d=root/name;d.mkdir();(d/"assets-0001.json").write_text(json.dumps(rows))
            a=search(root,category="audio")
            self.assertEqual(len(a),1)
            self.assertEqual(a[0]["id"],"42")
            self.assertEqual(a[0]["uses"],{"Sound.SoundId":5})
            self.assertEqual(len(a[0]["sources"]),2)
            self.assertEqual(search(root,exact="99")[0]["id"],"99")
            self.assertEqual(search(root,exact="42",category="animation"),[])
            self.assertEqual(search(root,property_text="source")[0]["uses"],{"Script.Source":1})
if __name__=="__main__":unittest.main()
