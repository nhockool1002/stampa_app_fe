"""Quét tệp PMTiles thành phẩm. Thoát mã 1 nếu trong hai quần đảo còn bất kỳ tên, điểm hay ranh giới nào.
Ngoài hai vùng: liệt kê địa danh nói tới đơn vị hành chính / yêu sách của nước khác ở Biển Đông.

Dùng: scan.py <tệp.pmtiles>"""
import collections, gzip, re, sys
from pmtiles.reader import MmapSource, all_tiles
from clean import NAMED, crosses, hit, near
from mvt import Layer, fields, lonlat

CLAIM = re.compile(r'三沙|西沙|南沙|中沙|南海诸岛|Sansha|Nansha|Xisha|Paracel|Spratly|Kalayaan|Tam Sa|Tây Sa|Nam Sa|Trung Sa')
bad, claims, zooms, tiles = collections.Counter(), {}, collections.Counter(), 0
with open(sys.argv[1], 'rb') as f:
    for (z, x, y), d in all_tiles(MmapSource(f)):
        isle = near(z, x, y)
        if isle: zooms[z] += 1
        raw = gzip.decompress(d)
        if not isle and not CLAIM.search(raw.decode('utf8', 'ignore')): continue
        tiles += 1
        for n, _, v, _ in fields(raw):
            if n != 3: continue
            L = Layer(v)
            for ft in L.features:
                pr = L.props(ft)
                geo = [[lonlat(z, x, y, L.extent, *p) for p in q] for q in ft.parts()]
                if isle:
                    if ft.type == 1 and any(hit(g[0]) for g in geo): bad['điểm ' + L.name] += 1
                    elif L.name == 'boundaries' and any(map(crosses, geo)): bad['ranh giới'] += 1
                    elif any(NAMED.match(k) for k in pr) and any(hit(p) for g in geo for p in g): bad['tên ' + L.name] += 1
                for k, val in pr.items():
                    if isinstance(val, str) and CLAIM.search(val): claims.setdefault((L.name, k, val), (z, [round(c, 2) for c in geo[0][0]]))
print('Ô kiểm theo zoom:', dict(sorted(zooms.items())))
print('Trong hai vùng:', dict(bad) or 'sạch')
print('Ngoài hai vùng, tên liên quan:', len(claims))
for k, v in sorted(claims.items(), key=lambda e: e[1][0])[:40]: print('  ', v, k)
sys.exit(1 if bad else 0)
