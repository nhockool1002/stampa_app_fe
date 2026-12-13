"""Sinh bộ dấu Stampa (SVG) theo skill STAMPA_Design_Stamp_Professional.
Chạy: python3 build.py [thư_mục_đầu_ra]   (mặc định: thư mục cha của script)
Ghi ra: <out>/svg/<biến thể>/<quốc gia>/<slug>--<khuôn>.svg, <out>/manifest.json, <out>/gallery/stamps.json
"""
import json, math, os, re, sys, unicodedata
from xml.sax.saxutils import escape as esc
from data import DEST, COUNTRIES, COUNTRY_EN, REGION
from icons import ICONS
import importlib
for _m in ("icons_x1", "icons_x2", "icons_x3", "icons_x4", "icons_x5", "icons_x6", "icons_x7", "icons_x8", "icons_x9", "icons_x10", "icons_x11", "icons_x12", "icons_x13", "icons_x14"):
    try: ICONS.update(importlib.import_module(_m).ICONS)
    except ImportError: pass

ROOT = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATE = "13 DEC 2026"
# Màu mực theo khu vực: (mặc định, màu phụ, nền tối)
INKS = {
    "SEA": ("#1F4D36", "#2B6448", "#7CC49A"),   # Đông Nam Á
    "EA":  ("#9E3B3B", "#3E5B84", "#E8938B"),   # Đông Á
    "NA":  ("#335870", "#4B5E73", "#93BAD6"),   # Bắc Á
    "CA":  ("#1F6A75", "#276B78", "#7CC6D0"),   # Trung Á
    "SA":  ("#B55D2B", "#8F3E3B", "#EDA474"),   # Nam Á
    "WA":  ("#9C5B2D", "#A34832", "#E2AB7C"),   # Tây Á
    "EU":  ("#2E5885", "#4A4E8C", "#8FB1DB"),   # Châu Âu (alt chàm — tương phản 6,6:1 trên nền giấy)
    "AM":  ("#5E4B8A", "#A35C36", "#B3A6DD"),   # Châu Mỹ
    "AF":  ("#8C6B23", "#5F6B2E", "#D9BC74"),   # Châu Phi
    "OC":  ("#1D6B73", "#2D6E5A", "#7FC8CF"),   # Châu Đại Dương
    "PO":  ("#355C7D", "#5A6F8A", "#A9C6DE"),   # Vùng cực (Nam Cực, Bắc Cực, đảo cận cực)
}
# Tiểu vùng (dùng để nhóm trong gallery) → bảng mực của châu lục
REGION_INK = {"AMN": "AM", "AMC": "AM", "AMS": "AM", "AFN": "AF", "AFW": "AF", "AFC": "AF", "AFE": "AF", "AFS": "AF"}
VARIANTS = {  # tên: ghi chú
    "primary": "Mặc định — nền sáng, màu mực khu vực",
    "alt": "Màu phụ khu vực — phân biệt 2 điểm gần nhau",
    "dark": "Nền tối (dark mode) — mực sáng",
    "unvisited": "Chưa đến — đơn sắc xám, chưa có ngày",
}


def ink_for(cc, v="primary"):
    """(màu mực, màu nhấn) của quốc gia cc ở biến thể v."""
    if v == "unvisited": return ("#A3A8A4", "#A3A8A4")
    r = REGION[cc]
    return (INKS[REGION_INK.get(r, r)][("primary", "alt", "dark").index(v)], "#D9553F")
FONT = ("'Be Vietnam Pro', 'Noto Sans', 'Noto Sans Thai', 'Noto Sans Lao', 'Noto Sans Khmer', 'Noto Sans Myanmar', "
        "'Noto Sans SC', 'Noto Sans TC', 'Noto Sans JP', 'Noto Sans KR', 'Noto Sans Arabic', 'Noto Sans Hebrew', "
        "'Noto Sans Devanagari', 'Noto Sans Bengali', 'Noto Sans Sinhala', 'Noto Sans Thaana', 'Noto Serif Tibetan', "
        "'Noto Sans Georgian', 'Noto Sans Armenian', 'Noto Sans Ethiopic', sans-serif")
MONO = "ui-monospace, 'SF Mono', Menlo, monospace"

OCT_OUT = "163.9,120.6 120.6,163.9 59.4,163.9 16.1,120.6 16.1,59.4 59.4,16.1 120.6,16.1 163.9,59.4"
OCT_IN = "157.4,117.9 117.9,157.4 62.1,157.4 22.6,117.9 22.6,62.1 62.1,22.6 117.9,22.6 157.4,62.1"
FRAMES = {
    "C": ('<circle cx="90" cy="90" r="78" stroke-width="2.6"/>', '<circle cx="90" cy="90" r="71" stroke-width="1.2" stroke-dasharray="3 3"/>'),
    "R": ('<rect x="12" y="24" width="156" height="132" rx="14" stroke-width="2.6"/>', '<rect x="18" y="30" width="144" height="120" rx="10" stroke-width="1.2" stroke-dasharray="3 3"/>'),
    "O": ('<ellipse cx="90" cy="90" rx="80" ry="64" stroke-width="2.6"/>', '<ellipse cx="90" cy="90" rx="73" ry="57" stroke-width="1.2" stroke-dasharray="3 3"/>'),
    "G": (f'<polygon points="{OCT_OUT}" stroke-width="2.6"/>', f'<polygon points="{OCT_IN}" stroke-width="1.2" stroke-dasharray="3 3"/>'),
}
FRAME_NAME = {"C": "TRÒN", "R": "CHỮ NHẬT BO GÓC", "O": "OVAL", "G": "BÁT GIÁC"}
FRAME_WHY = {"C": "thành phố / thiên nhiên", "R": "cửa khẩu / điểm cực", "O": "biển đảo / vịnh", "G": "di sản UNESCO / cố đô"}
# (y dòng trên, [y tên...], y ngày) cho tên 1 dòng và 2 dòng
LAYOUT1 = {"C": (46, [128], 146), "R": (46, [128], 144), "O": (57, [118], 133), "G": (46, [128], 146)}
LAYOUT2 = {"C": (46, [116, 131], 147), "R": (46, [116, 131], 146), "O": (57, [109, 123], 134), "G": (46, [116, 131], 146)}
# Thu nhỏ biểu tượng (neo đỉnh vùng vẽ y=54) khi chữ chiếm thêm chỗ: (y đỉnh mới, tỉ lệ)
SHRINK1 = {"O": (61, 0.74)}
SHRINK2 = {"C": (54, 0.82), "R": (54, 0.82), "G": (54, 0.82), "O": (60, 0.6)}


def half(frame, y):
    d = abs(y - 90)
    if frame == "C": return math.sqrt(max(0, 71**2 - d**2))
    if frame == "R": return 72
    if frame == "O": return 73 * math.sqrt(max(0, 1 - (d / 57) ** 2))
    return 67.4 if d <= 27.9 else 67.4 - (d - 27.9)


def safe(frame, y, above):
    yy = y - 8 if above else y + 1  # điểm xa tâm nhất của dòng chữ
    return 2 * (half(frame, yy) - 7)


def est(text, size, spacing=0.0):
    w = 0.0
    for ch in text:
        if unicodedata.category(ch) in ("Mn", "Mc") or ch in "្ั\u00ad": continue
        if ch == " ": w += 0.3 * size
        elif ch in "•·": w += 0.4 * size
        elif "\u1000" <= ch <= "\u109f": w += 0.85 * size       # Myanmar (chữ rộng)
        elif "\u0e00" <= ch <= "\u17ff": w += 0.6 * size        # Thái / Lào / Khmer / Myanmar
        elif "\u0590" <= ch <= "\u07bf": w += 0.55 * size       # Hebrew / Arabic / Thaana
        elif "\u0900" <= ch <= "\u0dff": w += 0.62 * size       # Ấn Độ, Bengal, Sinhala…
        elif "\u0f00" <= ch <= "\u0fff": w += 0.6 * size        # Tây Tạng
        elif "\u1200" <= ch <= "\u139f": w += 0.8 * size        # Ge'ez (Ethiopia, Eritrea)
        elif ord(ch) > 0x2e80: w += 1.0 * size                  # CJK / Hangul
        elif ch.isdigit(): w += 0.62 * size
        elif ch in ".,'–-": w += 0.35 * size
        else: w += 0.7 * size
        w += spacing
    return w


def fit_attr(width, limit):
    return f' textLength="{limit:.0f}" lengthAdjust="spacingAndGlyphs"' if width > limit else ""


# Khoá nhóm phụ trong dữ liệu → mã ISO thật (VD phần châu Âu của Nga nằm ở khối "RU_EU", vẫn là RU)
ISO_ALIAS = {"RU_EU": "RU", "FR_AM": "FR", "FR_AF": "FR", "FR_OC": "FR", "EG_SINAI": "EG"}


def iso_of(cc):
    return ISO_ALIAS.get(cc, cc)


def top_line(cc, native, frame, y):
    """Chọn dạng dài nhất còn vừa: bản gốc • QUỐC GIA • ISO → bản gốc • ISO → bản gốc → QUỐC GIA • ISO → ISO.
    Cho phép ép chữ (textLength) tối đa ~25%; khuôn bát giác hẹp nên hay rơi xuống dạng ngắn."""
    lim = safe(frame, y, True)
    iso = iso_of(cc)
    cands = ([f"{native} • {COUNTRY_EN[cc]} • {iso}", f"{native} • {iso}", native] if native else []) + [f"{COUNTRY_EN[cc]} • {iso}", iso]
    for n, t in enumerate(cands):
        w = est(t, 9.5, 1.4)
        if w <= lim / (0.85 if n == 0 else 0.75) or t == cands[-1]:
            return t, fit_attr(w, lim)


def split_name(name):
    """Tách 2 dòng cân nhất, ngắt ở dấu cách hoặc sau dấu gạch nối."""
    import re
    cuts = [m.end() for m in re.finditer(r" |-|\u00ad", name)]
    best = None
    for c in cuts:
        a, b = name[:c].rstrip(), name[c:].lstrip()
        if a.endswith("\u00ad"): a = a[:-1] + "-"   # ngắt mềm → gạch nối hiển thị
        a, b = a.replace("\u00ad", ""), b.replace("\u00ad", "")
        if not a or not b: continue
        if b.startswith("– "): a, b = a + " –", b[2:]
        m = max(est(a, 14), est(b, 14))
        if best is None or m < best[0]: best = (m, a, b)
    return [best[1], best[2]]


def name_lines(name, frame):
    w = est(name, 14)
    y1 = LAYOUT1[frame][1][0]
    lim = safe(frame, y1, False)
    if w <= lim: return [(name.replace("\u00ad", ""), "")], LAYOUT1[frame]
    if not re.search(r" |-|\u00ad", name): return [(name, fit_attr(w, lim))], LAYOUT1[frame]
    lay = LAYOUT2[frame]
    lines = split_name(name)
    out = []
    for t, y in zip(lines, lay[1]):
        out.append((t, fit_attr(est(t, 14), safe(frame, y, False))))
    return out, lay


def stamp_svg(frame, icon, top_native, cc, name, ink, accent, date, gallery=False):
    paths, acc = ICONS[icon]
    names, (ty, nys, dy) = name_lines(name, frame)
    top, top_fit = top_line(cc, top_native, frame, ty)
    two = len(names) == 2
    sh = (SHRINK2 if two else SHRINK1).get(frame)
    tf = f' transform="translate(90 {sh[0]}) scale({sh[1]}) translate(-90 -54)"' if sh else ""
    lm = "".join(f'<path d="{d}"/>' for d in paths)
    a = acc.replace("{A}", accent)
    if tf: a = f'<g{tf}>{a}</g>'
    ntext = "".join(f'<text x="90" y="{y}" font-size="14" font-weight="800"{fit}>{esc(t)}</text>' for (t, fit), y in zip(names, nys))
    o, i = FRAMES[frame]
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 180">'
            f'<g fill="none" stroke="{ink}" stroke-linejoin="round">{o}{i}</g>'
            f'<g id="stamp-landmark" fill="none" stroke="{ink}" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"{tf}>{lm}</g>{a}'
            f'<g text-anchor="middle" fill="{ink}" font-family="{FONT}">'
            f'<text id="stamp-top" x="90" y="{ty}" font-size="9.5" font-weight="700" letter-spacing="1.4"{top_fit}>{esc(top)}</text>'
            f'<g id="stamp-name">{ntext}</g></g>'
            f'<text id="stamp-date" x="90" y="{dy}" text-anchor="middle" font-size="9.5" fill="{accent}" font-family="{MONO}">{date}</text></svg>')


VI_T = ["Đã đóng dấu {n} — {l} vẫn đang chờ bạn kể lại.",
        "Trang mới cho {n}: {l} đã nằm gọn trong hộ chiếu của bạn.",
        "{n} đã có dấu! Lần sau ghé {l} nhớ chụp thêm một tấm nhé.",
        "Thêm một dấu mực mới — {n}, nơi có {l}."]
EN_T = ["{n} stamped — {l} is waiting for your story.",
        "New page for {n}: {l} is now in your passport.",
        "{n} stamped! Grab one more photo of {l} next time.",
        "Fresh ink — {n}, home of {l}."]


def lc_first(s):
    return s[0].lower() + s[1:] if s[:1].isupper() and not s[:2].isupper() and s.split()[0] in ("Đồi", "Hồ", "Rừng", "Biển", "Đảo", "Núi", "Thác", "Cầu", "Chợ", "Vườn", "Đồng", "Nhà", "Gốm", "Hang", "Vịnh", "Hoa", "Sen", "Voi", "Cánh", "Đập", "Sông", "Hàng", "Quê", "Ruộng", "Cây", "Tháp", "Xứ", "Rặng", "Vải", "Nhãn", "Chè", "Lễ", "Làng", "Khu", "Cửa", "Thành", "Đền", "Chùa", "Cung", "Bán", "Quần", "Vách", "Dãy", "Cá", "Tượng", "Khởi", "Mũi", "Cột", "Đỉnh", "Cố", "Công", "Hải", "Thánh", "Hoàng", "Đá", "Tam", "Ao", "Phố", "Côn", "Ngọ", "Khuê", "Phong") else s


def upper(cc, name):
    """Viết HOA đúng chính tả: tiếng Thổ / Azerbaijan có i → İ, ı → I."""
    if cc in ("TR", "AZ"): name = name.replace("i", "İ").replace("ı", "I")
    return name.upper()


FSLUG = {"C": "tron", "R": "chu-nhat", "O": "oval", "G": "bat-giac"}


def emit(cc, slug, frame_rec, icon, native, name):
    """Xuất 1 điểm đến ở cả 4 khuôn × 4 biến thể. Trả (files, svgs cho gallery)."""
    files, svgs = {}, {}
    for fr in "CROG":
        files[fr] = {}
        for v in VARIANTS:
            ink, acc = ink_for(cc, v)
            date = "· · ·" if v == "unvisited" else DATE
            p = f"svg/{v}/{iso_of(cc)}/{slug}--{FSLUG[fr]}.svg"
            open(os.path.join(ROOT, p), "w").write(stamp_svg(fr, icon, native, cc, name, ink, acc, date))
            files[fr][v] = p
        svgs[fr] = stamp_svg(fr, icon, native, cc, name, "var(--ink)", "var(--acc)", "§DATE§").replace(FONT, "§F§").replace(MONO, "§M§")  # gallery tự thay lại
    return files, svgs


def main():
    manifest, gallery = [], []
    os.makedirs(os.path.join(ROOT, "gallery"), exist_ok=True)
    for v in VARIANTS:
        for cc in DEST:
            os.makedirs(os.path.join(ROOT, "svg", v, iso_of(cc)), exist_ok=True)
    i = 0
    for cc, c in COUNTRIES.items():
        files, svgs = emit(cc, "_country", "C", c["icon"], c["native"], c["name"])
        nm = "Việt Nam" if cc == "VN" else c["en"]
        item = dict(country=cc, slug=f"{cc.lower()}-country", name=c["en"][4:] if c["en"].startswith("the ") else c["en"], native=c["native"], region=REGION[cc],
                    is_country=True, recommended="C", frame_reason="dấu quốc gia", icon=c["icon"], landmark_vi=c["lm_vi"], landmark_en=c["lm_en"],
                    microcopy_vi=f"Chào mừng đến {nm} — trang hộ chiếu mới của quốc gia này đã mở.",
                    microcopy_en=f"Welcome to {c['en']} — a brand-new country page in your passport.", files=files)
        manifest.append(item); gallery.append(dict({k: item[k] for k in item if k != "files"}, svgs=svgs))
    for cc, rows in DEST.items():
        for r in rows:
            files, svgs = emit(cc, r["slug"], r["frame"], r["icon"], r["native"], upper(cc, r["name"]))
            k = i % 4; i += 1
            item = dict(country=iso_of(cc), **({"group": cc} if cc != iso_of(cc) else {}), region=REGION[cc], slug=r["slug"], name=r["name"].replace("\u00ad", ""), native=r["native"], recommended=r["frame"],
                        frame_reason=FRAME_WHY[r["frame"]], icon=r["icon"], landmark_vi=r["lm_vi"], landmark_en=r["lm_en"],
                        microcopy_vi=VI_T[k].format(n=r["name"].replace("\u00ad", ""), l=lc_first(r["lm_vi"])), microcopy_en=EN_T[k].format(n=r["name"].replace("\u00ad", ""), l=r["lm_en"]), files=files)
            manifest.append(item); gallery.append(dict({k2: item[k2] for k2 in item if k2 != "files"}, svgs=svgs))
    json.dump(manifest, open(os.path.join(ROOT, "manifest.json"), "w"), ensure_ascii=False, indent=1)
    json.dump(gallery, open(os.path.join(ROOT, "gallery", "stamps.json"), "w"), ensure_ascii=False, separators=(",", ":"))
    n = len(manifest)
    print(n, "điểm đến ×", 4, "khuôn ×", len(VARIANTS), "biến thể =", n * 4 * len(VARIANTS), "SVG")


if __name__ == "__main__":
    main()
