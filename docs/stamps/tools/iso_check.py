"""Đối chiếu bộ dấu với đủ 249 mã ISO 3166-1. Dùng: python3 iso_check.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()):
    from data import DEST, COUNTRIES
ISO = """AD AE AF AG AI AL AM AO AQ AR AS AT AU AW AX AZ BA BB BD BE BF BG BH BI BJ BL BM BN BO BQ BR BS BT BV BW BY BZ CA CC CD CF CG CH CI CK CL CM CN CO CR CU CV CW CX CY CZ DE DJ DK DM DO DZ EC EE EG EH ER ES ET FI FJ FK FM FO FR GA GB GD GE GF GG GH GI GL GM GN GP GQ GR GS GT GU GW GY HK HM HN HR HT HU ID IE IL IM IN IO IQ IR IS IT JE JM JO JP KE KG KH KI KM KN KP KR KW KY KZ LA LB LC LI LK LR LS LT LU LV LY MA MC MD ME MF MG MH MK ML MM MN MO MP MQ MR MS MT MU MV MW MX MY MZ NA NC NE NF NG NI NL NO NP NR NU NZ OM PA PE PF PG PH PK PL PM PN PR PS PT PW PY QA RE RO RS RU RW SA SB SC SD SE SG SH SI SJ SK SL SM SN SO SR SS ST SV SX SY SZ TC TD TF TG TH TJ TK TL TM TN TO TR TT TV TW TZ UA UG UM US UY UZ VA VC VE VG VI VN VU WF WS YE YT ZA ZM ZW""".split()
# Vùng có mã ISO riêng nhưng được làm như 1 tỉnh/vùng của nước khác (slug trong khối)
INSIDE = {"AX": ("FI", "aland"), "GP": ("FR_AM", "guadeloupe"), "MQ": ("FR_AM", "martinique"), "GF": ("FR_AM", "guyane"),
          "MF": ("FR_AM", "saint-martin"), "BL": ("FR_AM", "saint-barthelemy"), "PM": ("FR_AM", "saint-pierre-et-miquelon"),
          "RE": ("FR_AF", "la-reunion"), "YT": ("FR_AF", "mayotte"), "TF": ("FR_AF", "terres-australes"),
          "NC": ("FR_OC", "nouvelle-caledonie"), "PF": ("FR_OC", "polynesie-francaise"), "WF": ("FR_OC", "wallis-et-futuna")}
missing = []
for c in ISO:
    if c in INSIDE:
        blk, slug = INSIDE[c]
        if not any(slug in r["slug"] for r in DEST.get(blk, [])): missing.append(f"{c} (thiếu dòng {slug} trong {blk})")
    elif c not in COUNTRIES or c not in DEST: missing.append(c)
extra = sorted(k for k in COUNTRIES if k not in ISO)
print(f"ISO: {len(ISO)} mã · có dấu riêng: {sum(1 for c in ISO if c in COUNTRIES)} · nằm trong nước khác: {len(INSIDE)}")
print("THIẾU:", missing or "không")
print("Ngoài ISO:", extra)
