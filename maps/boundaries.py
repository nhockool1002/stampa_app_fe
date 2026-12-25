#!/usr/bin/env python3
"""Dựng gói ranh giới tỉnh đóng sẵn trong app từ gói của GET_BOUNDARY_PACK.

  python3 maps/boundaries.py <VN.geojson.gz tải từ server> app/assets/map/vn_boundaries.geojson.gz

Gói gốc (geoBoundaries) đặt sai vị trí các đảo ở Hoàng Sa và thiếu phần lớn Trường Sa. Script bỏ các mảnh
trong hai quần đảo rồi thay bằng vùng bán kính 3 km quanh từng đảo, đá đã duyệt trong archipelagos.json.
"""
import gzip, json, math, os, sys

RADIUS_KM = 3
src, out = sys.argv[1:3]
pack = json.loads(gzip.decompress(open(src, 'rb').read()))
arch = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'archipelagos.json')))
rings = {'da-nang': arch['archipelagos'][0]['ring'], 'khanh-hoa': arch['archipelagos'][1]['ring']}


def inside(p, ring):
    s = False
    for a, b in zip(ring, ring[1:] + ring[:1]):
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            s = not s
    return s


def km(a, b):
    return math.hypot((a[0] - b[0]) * math.cos(math.radians(a[1])), a[1] - b[1]) * 111.32


def hull(pts):
    pts = sorted(set(pts))
    def half(seq):
        h = []
        for p in seq:
            while len(h) > 1 and (h[-1][0] - h[-2][0]) * (p[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (p[0] - h[-2][0]) <= 0:
                h.pop()
            h.append(p)
        return h[:-1]
    h = half(pts) + half(pts[::-1])
    return [list(p) for p in h + h[:1]]


def circle(c):
    d = RADIUS_KM / 111.32
    return [(round(c[0] + d * math.cos(t) / math.cos(math.radians(c[1])), 5), round(c[1] + d * math.sin(t), 5))
            for t in (i * math.pi / 8 for i in range(16))]


def islands(points):
    """Các đảo sát nhau gộp thành một vùng để lớp tô màu không chồng lên nhau."""
    groups = []
    for p in points:
        near = [g for g in groups if any(km(p, q) < 2 * RADIUS_KM for q in g)]
        groups = [g for g in groups if g not in near] + [sum(near, []) + [p]]
    return [[hull([v for p in g for v in circle(p)])] for g in groups]


for f in pack['features']:
    ring = rings.get(f['properties']['destination_slug'])
    if not ring:
        continue
    g = f['geometry']
    polys = [g['coordinates']] if g['type'] == 'Polygon' else g['coordinates']
    keep = [p for p in polys if not inside(p[0][0], ring)]
    points = [l['label'] for l in arch['approved_labels'] if inside(l['label'], ring)]
    f['geometry'] = {'type': 'MultiPolygon', 'coordinates': keep + islands(points)}
    print(f['properties']['destination_slug'], 'bỏ', len(polys) - len(keep), 'mảnh, thêm', len(points), 'đảo')

data = json.dumps(pack, ensure_ascii=False, separators=(',', ':')).encode()
open(out, 'wb').write(gzip.compress(data, 9, mtime=0))
print(len(pack['features']), 'tỉnh,', os.path.getsize(out), 'byte')
