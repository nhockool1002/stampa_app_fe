"""Đọc / ghi Mapbox Vector Tile ở mức protobuf: chỉ sửa đúng đối tượng cần sửa, phần còn lại giữ nguyên từng byte."""
import math, struct


def _varint(b, i):
    r = s = 0
    while True:
        x = b[i]; i += 1
        r |= (x & 127) << s
        if x < 128: return r, i
        s += 7


def _enc(n):
    o = bytearray()
    while n > 127: o.append(n & 127 | 128); n >>= 7
    o.append(n)
    return bytes(o)


def fields(b):
    """(số trường, kiểu, giá trị, byte gốc)"""
    i = 0
    while i < len(b):
        st = i
        k, i = _varint(b, i)
        f, w = k >> 3, k & 7
        if w == 0: v, i = _varint(b, i)
        elif w == 2: n, i = _varint(b, i); v = b[i:i + n]; i += n
        elif w == 5: v = b[i:i + 4]; i += 4
        elif w == 1: v = b[i:i + 8]; i += 8
        else: raise ValueError(w)
        yield f, w, v, b[st:i]


def ld(f, b): return _enc(f << 3 | 2) + _enc(len(b)) + b


def _packed(b):
    i, o = 0, []
    while i < len(b): v, i = _varint(b, i); o.append(v)
    return o


def value(b):
    for f, w, v, _ in fields(b):
        if f == 1: return v.decode()
        if f == 2: return struct.unpack('<f', v)[0]
        if f == 3: return struct.unpack('<d', v)[0]
        if f == 4: return v - (1 << 64) if v >> 63 else v
        if f == 5: return v
        if f == 6: return v >> 1 ^ -(v & 1)
        if f == 7: return bool(v)


class Feature:
    __slots__ = ('raw', 'type', 'tags', 'geom')

    def __init__(self, raw):
        self.raw, self.type, self.tags, self.geom = raw, 0, [], b''
        for f, w, v, _ in fields(raw):
            if f == 2: self.tags = _packed(v)
            elif f == 3: self.type = v
            elif f == 4: self.geom = v

    def parts(self):
        """Danh sách đường con, toạ độ trong ô (0..extent)."""
        g, i, x, y, out = _packed(self.geom), 0, 0, 0, []
        while i < len(g):
            c, n = g[i] & 7, g[i] >> 3; i += 1
            if c == 7: out[-1].append(out[-1][0]); continue
            for _ in range(n):
                x += g[i] >> 1 ^ -(g[i] & 1); y += g[i + 1] >> 1 ^ -(g[i + 1] & 1); i += 2
                if c == 1: out.append([(x, y)])
                else: out[-1].append((x, y))
        return out

    def encode(self, tags, parts=None):
        o = b''
        for f, w, v, raw in fields(self.raw):
            if f == 2: continue
            if f == 4 and parts is not None: v = _lines(self.type, parts); raw = ld(4, v)
            if f == 4 and tags: o += ld(2, b''.join(map(_enc, tags)))
            o += raw
        return o


def _lines(t, parts):
    """Chỉ dùng cho điểm (1) và đường (2)."""
    zz = lambda n: _enc((n << 1) ^ (n >> 63))
    o, x, y = b'', 0, 0
    if t == 1:
        o += _enc(len(parts) << 3 | 1)
        for (px, py), in parts: o += zz(px - x) + zz(py - y); x, y = px, py
        return o
    for p in parts:
        o += _enc(9) + zz(p[0][0] - x) + zz(p[0][1] - y); x, y = p[0]
        o += _enc((len(p) - 1) << 3 | 2)
        for px, py in p[1:]: o += zz(px - x) + zz(py - y); x, y = px, py
    return o


class Layer:
    def __init__(self, raw):
        self.name, self.extent, self.keys, self.values, self.features, self.version = '', 4096, [], [], [], 2
        for f, w, v, r in fields(raw):
            if f == 1: self.name = v.decode()
            elif f == 2: self.features.append(Feature(v))
            elif f == 3: self.keys.append(v.decode())
            elif f == 4: self.values.append(v)
            elif f == 5: self.extent = v
            elif f == 15: self.version = v

    def props(self, ft):
        t = ft.tags
        return {self.keys[t[i]]: value(self.values[t[i + 1]]) for i in range(0, len(t), 2)}

    def encode(self, items):
        """items: [(feature, drop(key)->bool, parts|None)] — dựng lại bảng khoá / giá trị để không sót chữ nào của đối tượng đã bỏ."""
        ks, vs, body = {}, {}, b''
        for ft, drop, parts in items:
            t = []
            for i in range(0, len(ft.tags), 2):
                k = self.keys[ft.tags[i]]
                if drop and drop(k): continue
                t += [ks.setdefault(k, len(ks)), vs.setdefault(self.values[ft.tags[i + 1]], len(vs))]
            body += ld(2, ft.encode(t, parts))
        return (_enc(15 << 3) + _enc(self.version) + ld(1, self.name.encode()) + body
                + b''.join(ld(3, k.encode()) for k in ks) + b''.join(ld(4, v) for v in vs) + _enc(5 << 3) + _enc(self.extent))


def lonlat(z, x, y, extent, px, py):
    n = 1 << z
    return (x + px / extent) / n * 360 - 180, math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * (y + py / extent) / n))))


def inside(ring, p):
    c, j = False, len(ring) - 1
    for i in range(len(ring)):
        (xi, yi), (xj, yj) = ring[i], ring[j]
        if (yi > p[1]) != (yj > p[1]) and p[0] < (xj - xi) * (p[1] - yi) / (yj - yi) + xi: c = not c
        j = i
    return c
