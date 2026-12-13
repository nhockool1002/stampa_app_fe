"""Render bảng xem trước icon/dấu. Dùng:
  python3 preview.py icons icon1 icon2 ... -o /đường/dẫn/out.png   # mỗi icon trên khuôn tròn
  python3 preview.py country CN -o out.png [--frame rec|C|R|O|G]     # mọi tỉnh của 1 nước
"""
import os, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build
from icons import ICONS
def ic(name): return name if name in ICONS else "mountains"  # icon chưa vẽ → tạm
from data import DEST, COUNTRIES

args = sys.argv[1:]
out = args[args.index("-o") + 1]
frame = args[args.index("--frame") + 1] if "--frame" in args else "rec"
items = [a for a in args[1:] if a not in ("-o", out, "--frame", frame)]
tmp = tempfile.mkdtemp()
pngs = []
def put(name, svg):
    p = os.path.join(tmp, f"{len(pngs):04d}.svg"); open(p, "w").write(svg)
    subprocess.run(["rsvg-convert", "-w", "220", "-b", "#F4EFE4", p, "-o", p[:-4] + ".png"], check=True)
    pngs.append((name, p[:-4] + ".png"))
if args[0] == "icons":
    for ic in items:
        put(ic, build.stamp_svg("C", ic, "", "VN", ic.upper().replace("_", " "), "#9E3B3B", "#D9553F", "13 DEC 2026"))
else:
    cc = items[0]; ink = build.ink_for(cc)[0]
    for r in DEST[cc]:
        fr = r["frame"] if frame == "rec" else frame
        put(r["slug"], build.stamp_svg(fr, ic(r["icon"]), r["native"], cc, r["name"].upper(), ink, "#D9553F", "13 DEC 2026"))
cmd = ["magick", "montage"]
for n, p in pngs: cmd += ["-label", n, p]
cmd += ["-font", "/System/Library/Fonts/Supplemental/Arial.ttf", "-tile", "6x", "-geometry", "+6+6", "-pointsize", "13", out]
subprocess.run(cmd, check=True); print("→", out, len(pngs), "ảnh")
