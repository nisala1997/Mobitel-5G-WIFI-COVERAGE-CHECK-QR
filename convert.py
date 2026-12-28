"""Convert the axis-aligned Mobitel v5.1 polygons to merged longitude intervals per latitude strip."""
import json,sys,zipfile,xml.etree.ElementTree as ET
from collections import defaultdict
from decimal import Decimal
from pathlib import Path

def micro(value):
    n=Decimal(value)*1000000
    assert n==int(n)
    return int(n)

with zipfile.ZipFile(sys.argv[1]) as kmz:
    doc=ET.fromstring(kmz.read('doc.kml'))
for node in doc.iter():
    node.tag=node.tag.split('}')[-1]
assert doc.findtext('Document/name')=='Mobitel 5G Coverage v5.1 - RSRP'
bands={'RSRP -112 to -109 dBm':'Weak','RSRP -109 to -105 dBm':'Average','RSRP -105 dBm and above':'Good'}
groups={name:[] for name in bands.values()}
polys=[]
for pm in doc.iter('Placemark'):
    print(pm.findtext('name'),len(list(pm.iter('Polygon'))))
    for poly in pm.iter('Polygon'):
        rings=[]
        for coords in poly.iter('coordinates'):
            ring=[tuple(map(micro,p.split(','))) for p in coords.text.split()]
            assert ring[0]==ring[-1]
            rings.append(ring)
        polys.append(rings)
        groups[bands[pm.findtext('name')]].append(rings)
assert len(polys)==13162
def convert(polys):
    ys=sorted({y for poly in polys for ring in poly for x,y in ring})
    idx={y:i for i,y in enumerate(ys)}
    rows=[[] for y in ys]
    for poly in polys:
        # Even-odd intersections subtract holes before combining signal bands.
        crossings=defaultdict(list)
        for ring in poly:
            for (x,y),(a,b) in zip(ring,ring[1:]):
                assert x==a or y==b
                for i in range(idx[min(y,b)],idx[max(y,b)]):
                    crossings[i].append(x)
        for i,xs in crossings.items():
            xs.sort()
            assert len(xs)%2==0
            rows[i].extend(zip(xs[::2],xs[1::2]))
    strips=[]
    for i,row in enumerate(rows):
        merged=[]
        for left,right in sorted(row):
            if merged and left<=merged[-1]:
                merged[-1]=max(right,merged[-1])
            elif left<right:
                merged.extend([left,right])
        if merged:
            strips.append([ys[i],ys[i+1],*merged])
    return strips

data={'all':convert(polys),**{name:convert(group) for name,group in groups.items()}}
Path('coverage-v5.1.json').write_text(json.dumps(data,separators=(',',':')))
