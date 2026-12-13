"""Kiểm tra dữ liệu / icon. Dùng:
  python3 check.py data data_ea        # kiểm module dữ liệu
  python3 check.py icons icons_x1      # kiểm module icon
"""
import importlib, re, sys, unicodedata
sys.path.insert(0, __file__.rsplit("/", 1)[0])
from icons import ICONS as BASE

NEW = {l.split("|")[0].strip(): l.split("|")[2].strip() for l in open(__file__.rsplit("/", 1)[0] + "/new_icons.md") if "|" in l and not l.startswith("#")}
ALLOWED = set(BASE) | set(NEW)
ALIAS = {"RU_EU", "FR_AM", "FR_AF", "FR_OC", "EG_SINAI"}  # khối phụ của nước đã có dấu quốc gia (build.ISO_ALIAS)
LATIN_OK = {"TR", "UZ", "TM", "AZ", "CX", "CC"}  # chữ Latin — native để trống


def check_data(mod):
    m = importlib.import_module(mod)
    err = []
    regs = m.REGION.values() if isinstance(m.REGION, dict) else [m.REGION]
    assert all(r in ("SEA", "EA", "NA", "CA", "SA", "WA", "EU", "AM", "AF", "OC", "PO", "AMN", "AMC", "AMS", "AFN", "AFW", "AFC", "AFE", "AFS") for r in regs), "REGION sai"
    if isinstance(m.REGION, dict): assert set(m.REGION) == set(m.BLOCKS), "REGION dict phải phủ đúng các nước trong BLOCKS"
    for cc, c in m.COUNTRIES.items():
        for k in ("name", "en", "native", "icon", "lm_vi", "lm_en"):
            if k not in c: err.append(f"{cc} COUNTRIES thiếu {k}")
        if c.get("icon") not in ALLOWED: err.append(f"{cc} COUNTRIES icon lạ: {c.get('icon')}")
        if cc not in m.COUNTRY_EN: err.append(f"{cc} thiếu COUNTRY_EN")
        if cc not in m.BLOCKS: err.append(f"{cc} thiếu BLOCKS")
    tot = 0
    for cc, block in m.BLOCKS.items():
        slugs = set()
        for n, line in enumerate(block.strip().splitlines(), 1):
            f = line.split("|")
            if len(f) != 7: err.append(f"{cc}:{n} cần 7 trường, có {len(f)}: {line}"); continue
            slug, name, native, frame, icon, lvi, len_ = [x.strip() for x in f]
            if f != [x.strip() for x in f]: err.append(f"{cc}:{n} thừa khoảng trắng")
            if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", slug): err.append(f"{cc}:{n} slug sai: {slug}")
            if slug in slugs: err.append(f"{cc}:{n} slug trùng: {slug}")
            slugs.add(slug)
            if frame not in ("C", "R", "O", "G"): err.append(f"{cc}:{n} khuôn sai: {frame}")
            if icon not in ALLOWED: err.append(f"{cc}:{n} icon lạ: {icon}")
            if not name or not lvi or not len_: err.append(f"{cc}:{n} trống tên/địa danh")
            if cc not in LATIN_OK and m.COUNTRIES.get(cc, {}).get("native", "") and not native: err.append(f"{cc}:{n} thiếu tên bản gốc")
            tot += 1
        print(f"  {cc}: {len(slugs)} dòng")
        if cc not in m.COUNTRIES and cc not in ALIAS: err.append(f"{cc} có BLOCKS nhưng thiếu COUNTRIES")
    print(f"{mod}: {len(m.BLOCKS)} nước, {tot} điểm đến, {len(err)} lỗi")
    for e in err: print("  ✗", e)
    return not err


def check_icons(mod):
    m = importlib.import_module(mod)
    err = []
    want = [k for k, v in NEW.items() if v == mod]
    for k in want:
        if k not in m.ICONS: err.append(f"thiếu icon {k}")
    for k, (paths, acc) in m.ICONS.items():
        if k not in want: err.append(f"{k}: không có trong new_icons.md cho {mod}")
        if len(paths) > 12: err.append(f"{k}: {len(paths)} path > 12")
        if "{A}" not in acc: err.append(f"{k}: accent thiếu {{A}}")
        for d in paths:
            if "fill" in d or "<" in d: err.append(f"{k}: path chứa thẻ/fill")
            # toạ độ tuyệt đối: cặp số sau lệnh viết HOA
            for cmd, args in re.findall(r"([MLQCTSHVZA])([^MLQCTSHVZAmlqctshvza]*)", d):
                nums = [float(x) for x in re.findall(r"-?\d+(?:\.\d+)?", args)]
                if cmd in "MLQCTS":
                    for i in range(0, len(nums) - 1, 2):
                        x, y = nums[i], nums[i + 1]
                        if not (44 <= x <= 136 and 50 <= y <= 110): err.append(f"{k}: điểm ({x},{y}) ngoài vùng vẽ")
        ac = re.findall(r'(?:cx|x)="([\d.]+)"[^>]*?(?:cy|y)="([\d.]+)"', acc)
        for x, y in ac:
            if not (44 <= float(x) <= 136 and 50 <= float(y) <= 110): err.append(f"{k}: accent ngoài vùng")
    print(f"{mod}: {len(m.ICONS)}/{len(want)} icon, {len(err)} lỗi")
    for e in err: print("  ✗", e)
    return not err


if __name__ == "__main__":
    ok = (check_data if sys.argv[1] == "data" else check_icons)(sys.argv[2])
    sys.exit(0 if ok else 1)
