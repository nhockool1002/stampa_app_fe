"""Làm sạch Hoàng Sa, Trường Sa trong một tệp PMTiles.

Trong hai vùng (archipelagos.json):
  - bỏ mọi đối tượng dạng điểm (địa danh, địa điểm, tên đảo / đá / vùng nước);
  - bỏ mọi đoạn ranh giới có điểm nằm trong vùng;
  - đối tượng còn lại (bờ đảo, rạn, đường…) giữ hình, xoá mọi trường tên.
Nhãn "Quần đảo Hoàng Sa / Trường Sa (Việt Nam)" nằm trong style, luôn hiện ở mọi mức zoom.

Dùng: clean.py <vào.pmtiles> <ra.pmtiles>
"""
import gzip, json, os, re, sys
from pmtiles.reader import MmapSource, Reader, all_tiles
from pmtiles.tile import zxy_to_tileid, TileType, Compression
from pmtiles.writer import Writer
from mvt import Layer, fields, inside, ld, lonlat

HERE = os.path.dirname(os.path.abspath(__file__))
RINGS = [a['ring'] for a in json.load(open(f'{HERE}/archipelagos.json'))['archipelagos']]
BOXES = [(min(p[0] for p in r), min(p[1] for p in r), max(p[0] for p in r), max(p[1] for p in r)) for r in RINGS]
NAMED = re.compile(r'^(name|pgf:|script|ref|network|shield|wikidata|old_name|alt_name|int_name|short_name|official_name)')


# Tên tuyến phà, địa danh nhắc tới "thành phố Tam Sa", "Tây Sa"… bằng chữ Hán ở ngoài hai vùng.
CLAIM = re.compile('三沙市|三亚-西沙|三亞-西沙|西沙群|南沙群|中沙群|南海诸|南海諸')


def hit(p): return any(inside(r, p) for r in RINGS)


def near(z, x, y):
    w, s = lonlat(z, x, y, 1, 0, 1); e, n = lonlat(z, x, y, 1, 1, 0)
    # ô có viền đệm ra ngoài một chút
    m = (e - w) * .1
    return any(w - m < b[2] and e + m > b[0] and s - m < b[3] and n + m > b[1] for b in BOXES)


def crosses(geo):
    """Đường con có điểm nào trong vùng, kể cả đoạn dài chỉ cắt ngang."""
    for a, b in zip(geo, geo[1:] or geo):
        n = max(1, int(max(abs(a[0] - b[0]), abs(a[1] - b[1])) / .05))
        if n > 400: n = 400
        if any(hit((a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n)) for i in range(n + 1)): return True
    return False


def clean(raw, z, x, y, stats):
    claim = CLAIM.search(raw.decode('utf8', 'ignore'))
    out, changed = b'', False
    for f, w, v, r in fields(raw):
        if f != 3: out += r; continue
        L, items, dirty = Layer(v), [], False
        for ft in L.features:
            parts = ft.parts()
            geo = [[lonlat(z, x, y, L.extent, *p) for p in q] for q in parts]
            if ft.type == 1 or L.name == 'boundaries':
                bad = [hit(g[0]) if ft.type == 1 else crosses(g) for g in geo]
                if any(bad):
                    dirty = True; stats[L.name + (' (điểm)' if ft.type == 1 else ' (đường)')] = stats.get(L.name + (' (điểm)' if ft.type == 1 else ' (đường)'), 0) + sum(bad)
                    keep = [p for p, b in zip(parts, bad) if not b]
                    if keep: items.append((ft, None, keep))
                    continue
            elif any(NAMED.match(L.keys[k]) for k in ft.tags[::2]) and any(hit(p) for g in geo for p in g):
                # Đa giác biển lớn phủ ra ngoài vùng không có tên riêng nên xoá tên ở đây không ảnh hưởng nơi khác.
                dirty = True; stats['xoá tên'] = stats.get('xoá tên', 0) + 1
                items.append((ft, NAMED.match, None)); continue
            if claim and any(isinstance(t, str) and CLAIM.search(t) for t in L.props(ft).values()):
                dirty = True; stats['tên yêu sách ngoài vùng'] = stats.get('tên yêu sách ngoài vùng', 0) + 1
                if ft.type != 1: items.append((ft, NAMED.match, None))
                continue
            items.append((ft, None, None))
        if dirty:
            changed = True
            if items: out += ld(3, L.encode(items))
        else: out += r
    return out if changed else None


def main(src, dst):
    stats, n, total = {}, 0, 0
    with open(src, 'rb') as f, open(dst, 'wb') as out:
        s = MmapSource(f); head, meta = Reader(s).header(), Reader(s).metadata()
        w = Writer(out)
        for zxy, data in all_tiles(s):  # đã theo thứ tự tile id
            raw = gzip.decompress(data); total += 1
            if near(*zxy) or CLAIM.search(raw.decode('utf8', 'ignore')):
                c = clean(raw, *zxy, stats)
                if c is not None: data = gzip.compress(c, 9, mtime=0); n += 1
            w.write_tile(zxy_to_tileid(*zxy), data)
        meta.update(name='Stampa Basemap', description='Bản đồ nền Stampa. Nhãn và ranh giới ở Hoàng Sa, Trường Sa đã được thay.',
                    attribution='<a href="https://protomaps.com">Protomaps</a> © <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>')
        for k in [k for k in meta if k.startswith('pgf:')]: meta.pop(k)
        keep = ('min_zoom', 'max_zoom', 'min_lon_e7', 'min_lat_e7', 'max_lon_e7', 'max_lat_e7', 'center_zoom', 'center_lon_e7', 'center_lat_e7')
        w.finalize({'version': 3, 'tile_type': TileType.MVT, 'tile_compression': Compression.GZIP, **{k: head[k] for k in keep}}, meta)
    print(f'{dst}: {total} ô, sửa {n} ô', stats)


if __name__ == '__main__': main(*sys.argv[1:])
