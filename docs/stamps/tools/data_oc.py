# Stampa — Châu Đại Dương: AU, NZ, PG, FJ, SB, VU, WS, TO, KI, TV, NR, FM, MH, PW
# + lãnh thổ: AS, GU, MP, UM, CK, NU, TK, NF, PN.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Toàn bộ dùng chữ Latin → cột Tên bản gốc để trống, native="".
# Trung lập: chỉ địa danh du lịch / thiên nhiên / văn hoá (tránh di tích chiến tranh, thử hạt nhân).

REGION = "OC"

COUNTRIES = {
    "AU": dict(name="AUSTRALIA", en="Australia", native="", icon="sydney_opera", lm_vi="Nhà hát Opera Sydney", lm_en="the Sydney Opera House"),
    "NZ": dict(name="NEW ZEALAND", en="New Zealand", native="", icon="fjord", lm_vi="Vịnh hẹp Milford Sound", lm_en="Milford Sound"),
    "PG": dict(name="PAPUA NEW GUINEA", en="Papua New Guinea", native="", icon="river", lm_vi="Sông Sepik", lm_en="the Sepik River"),
    "FJ": dict(name="FIJI", en="Fiji", native="", icon="island", lm_vi="Quần đảo Mamanuca", lm_en="the Mamanuca Islands"),
    "SB": dict(name="SOLOMON ISLANDS", en="Solomon Islands", native="", icon="outrigger", lm_vi="Phá Marovo", lm_en="the Marovo Lagoon"),
    "VU": dict(name="VANUATU", en="Vanuatu", native="", icon="volcano_smoke", lm_vi="Núi lửa Yasur trên đảo Tanna", lm_en="Mount Yasur on Tanna"),
    "WS": dict(name="SAMOA", en="Samoa", native="", icon="beach", lm_vi="Bãi biển Lalomanu", lm_en="Lalomanu Beach"),
    "TO": dict(name="TONGA", en="Tonga", native="", icon="standing_stones", lm_vi="Cổng đá Ha'amonga 'a Maui", lm_en="the Ha'amonga 'a Maui trilithon"),
    "KI": dict(name="KIRIBATI", en="Kiribati", native="", icon="outrigger", lm_vi="Phá Tarawa", lm_en="the Tarawa Lagoon"),
    "TV": dict(name="TUVALU", en="Tuvalu", native="", icon="island", lm_vi="Khu bảo tồn biển Funafuti", lm_en="the Funafuti Conservation Area"),
    "NR": dict(name="NAURU", en="Nauru", native="", icon="beach", lm_vi="Vịnh Anibare", lm_en="Anibare Bay"),
    "FM": dict(name="MICRONESIA", en="Micronesia", native="", icon="ruins", lm_vi="Thành đá Nan Madol", lm_en="the stone city of Nan Madol"),
    "MH": dict(name="MARSHALL ISLANDS", en="Marshall Islands", native="", icon="island", lm_vi="Phá Majuro", lm_en="the Majuro Lagoon"),
    "PW": dict(name="PALAU", en="Palau", native="", icon="karst_bay", lm_vi="Quần đảo Rock Islands", lm_en="the Rock Islands"),
    "AS": dict(name="AMERICAN SAMOA", en="American Samoa", native="", icon="boat", lm_vi="Cảng Pago Pago", lm_en="Pago Pago Harbor"),
    "GU": dict(name="GUAM", en="Guam", native="", icon="beach", lm_vi="Vịnh Tumon", lm_en="Tumon Bay"),
    "MP": dict(name="NORTHERN MARIANA ISLANDS", en="Northern Mariana Islands", native="", icon="island", lm_vi="Đảo Managaha", lm_en="Managaha Island"),
    "UM": dict(name="U.S. MINOR OUTLYING ISLANDS", en="U.S. Minor Outlying Islands", native="", icon="seal", lm_vi="Hải cẩu thầy tu Hawaii ở Midway", lm_en="the Hawaiian monk seals of Midway"),
    "CK": dict(name="COOK ISLANDS", en="Cook Islands", native="", icon="island", lm_vi="Phá Aitutaki", lm_en="the Aitutaki Lagoon"),
    "NU": dict(name="NIUE", en="Niue", native="", icon="whale_tail", lm_vi="Cá voi lưng gù ở Niue", lm_en="the humpback whales of Niue"),
    "TK": dict(name="TOKELAU", en="Tokelau", native="", icon="outrigger", lm_vi="Thuyền độc mộc ở Fakaofo", lm_en="the outrigger canoes of Fakaofo"),
    "NF": dict(name="NORFOLK ISLAND", en="Norfolk Island", native="", icon="pine_hills", lm_vi="Rặng thông Norfolk", lm_en="the Norfolk Island pines"),
    "PN": dict(name="PITCAIRN ISLANDS", en="Pitcairn Islands", native="", icon="boat", lm_vi="Vịnh Bounty ở Pitcairn", lm_en="Bounty Bay on Pitcairn"),
}

COUNTRY_EN = {
    "AU": "AUSTRALIA", "NZ": "NEW ZEALAND", "PG": "PAPUA NEW GUINEA", "FJ": "FIJI", "SB": "SOLOMON ISLANDS",
    "VU": "VANUATU", "WS": "SAMOA", "TO": "TONGA", "KI": "KIRIBATI", "TV": "TUVALU", "NR": "NAURU",
    "FM": "MICRONESIA", "MH": "MARSHALL ISLANDS", "PW": "PALAU", "AS": "AMERICAN SAMOA", "GU": "GUAM",
    "MP": "N. MARIANA ISLANDS", "UM": "U.S. OUTLYING ISLANDS", "CK": "COOK ISLANDS", "NU": "NIUE",
    "TK": "TOKELAU", "NF": "NORFOLK ISLAND", "PN": "PITCAIRN ISLANDS",
}

BLOCKS = {
# Úc: 6 bang + 2 lãnh thổ lục địa chính = 8
"AU": """
new-south-wales|New South Wales||G|sydney_opera|Nhà hát Opera Sydney|the Sydney Opera House
victoria|Victoria||O|cliffs|Mười hai Tông đồ trên Great Ocean Road|the Twelve Apostles on the Great Ocean Road
queensland|Queensland||O|sea_turtle|Rạn san hô Great Barrier|the Great Barrier Reef
western-australia|Western Australia||O|dolphin|Cá heo vịnh Shark Bay|the dolphins of Shark Bay
south-australia|South Australia||C|vineyard|Vườn nho thung lũng Barossa|the vineyards of the Barossa Valley
tasmania|Tasmania||C|mountains|Núi Cradle|Cradle Mountain
australian-capital-territory|Australian Capital Territory||C|lake|Hồ Burley Griffin ở Canberra|Lake Burley Griffin in Canberra
northern-territory|Northern Territory||G|uluru|Núi đá Uluru|Uluru
""",
# New Zealand: 16 vùng + quần đảo Chatham = 17
"NZ": """
northland|Northland||O|island|Vịnh Bay of Islands|the Bay of Islands
auckland|Auckland||C|tv_tower|Tháp Sky Tower|the Sky Tower
waikato|Waikato||C|cave|Hang đom đóm Waitomo|the Waitomo Glowworm Caves
bay-of-plenty|Bay of Plenty||C|geyser|Mạch nước phun Pōhutu ở Rotorua|the Pōhutu Geyser in Rotorua
gisborne|Gisborne||R|lighthouse|Hải đăng East Cape, nơi đón bình minh sớm|the East Cape Lighthouse
hawkes-bay|Hawke's Bay||C|vineyard|Vườn nho Hawke's Bay|the vineyards of Hawke's Bay
taranaki|Taranaki||C|volcano|Núi Taranaki|Mount Taranaki
manawatu-whanganui|Manawatū-Whanganui||G|volcano_smoke|Vườn quốc gia Tongariro|Tongariro National Park
wellington|Wellington||C|cable_car|Cáp treo Wellington|the Wellington Cable Car
tasman|Tasman||O|beach|Vườn quốc gia Abel Tasman|Abel Tasman National Park
nelson|Nelson||C|church|Nhà thờ chính toà Nelson|Nelson Cathedral
marlborough|Marlborough||O|boat|Vịnh hẹp Marlborough Sounds|the Marlborough Sounds
west-coast|West Coast||C|glacier|Sông băng Franz Josef|the Franz Josef Glacier
canterbury|Canterbury||C|mountains|Núi Aoraki / Mount Cook|Aoraki / Mount Cook
otago|Otago||C|lake|Hồ Wakatipu ở Queenstown|Lake Wakatipu at Queenstown
southland|Southland||G|fjord|Vịnh hẹp Milford Sound|Milford Sound
chatham-islands|Chatham Islands||O|island|Quần đảo Chatham|the Chatham Islands
""",
# Papua New Guinea: 20 tỉnh + Bougainville + National Capital District = 22 (ISO 3166-2:PG)
"PG": """
national-capital-district|National Capital District||C|parliament|Toà nhà Quốc hội kiểu Haus Tambaran ở Port Moresby|the Haus Tambaran-style Parliament House in Port Moresby
central|Central||C|waterfall|Thác Rouna|Rouna Falls
chimbu|Chimbu||C|peak_flag|Núi Wilhelm, đỉnh cao nhất PNG|Mount Wilhelm, the highest peak of PNG
eastern-highlands|Eastern Highlands||C|coffee|Vùng cà phê Goroka|the coffee country of Goroka
east-new-britain|East New Britain||O|volcano_smoke|Núi lửa Tavurvur ở vịnh Rabaul|Tavurvur volcano on Rabaul's harbour
east-sepik|East Sepik||C|river|Sông Sepik|the Sepik River
enga|Enga||C|mountains|Thung lũng cao nguyên Enga|the highland valleys of Enga
gulf|Gulf||O|stilt_house|Làng nhà sàn ven vịnh Papua|the stilt villages of the Gulf of Papua
hela|Hela||C|forest|Rừng mây lòng chảo Tari|the cloud forests of the Tari Basin
jiwaka|Jiwaka||C|tea_hills|Đồi chè thung lũng Wahgi|the tea gardens of the Wahgi Valley
madang|Madang||O|island|Phá san hô và các đảo Madang|the lagoon and islands of Madang
manus|Manus||O|beach|Bãi biển quần đảo Admiralty|the beaches of the Admiralty Islands
milne-bay|Milne Bay||O|outrigger|Thuyền độc mộc quần đảo Trobriand|the outrigger canoes of the Trobriand Islands
morobe|Morobe||C|forest|Khu bảo tồn YUS trên bán đảo Huon|the YUS Conservation Area on the Huon Peninsula
new-ireland|New Ireland||O|palm_hut|Làng ven biển dọc đường Boluminski|the coastal villages along the Boluminski Highway
northern|Northern||C|volcano|Núi lửa Lamington|Mount Lamington
bougainville|Bougainville||C|volcano_smoke|Núi lửa Bagana|Mount Bagana
southern-highlands|Southern Highlands||C|lake|Hồ Kutubu|Lake Kutubu
western|Western||C|river|Sông Fly|the Fly River
western-highlands|Western Highlands||C|mountains|Núi Hagen|Mount Hagen
west-new-britain|West New Britain||O|dolphin|Cá heo vịnh Kimbe|the dolphins of Kimbe Bay
west-sepik|West Sepik||O|beach|Bãi lướt sóng Vanimo|the surf beaches of Vanimo
""",
# Fiji: 4 division + Rotuma = 5
"FJ": """
central|Central||C|forest|Công viên rừng Colo-i-Suva|Colo-i-Suva Forest Park
eastern|Eastern||G|colonial_house|Thị trấn cảng lịch sử Levuka|the historic port town of Levuka
northern|Northern||C|waterfall|Thác Tavoro trên đảo Taveuni|the Tavoro Waterfalls on Taveuni
western|Western||O|island|Quần đảo Mamanuca|the Mamanuca Islands
rotuma|Rotuma||O|beach|Bãi biển đảo Rotuma|the beaches of Rotuma
""",
# Quần đảo Solomon: 9 tỉnh + thủ đô Honiara = 10
"SB": """
central|Central||C|volcano|Núi lửa đảo Savo|the Savo Island volcano
choiseul|Choiseul||C|forest|Rừng mưa nhiệt đới Choiseul|the rainforests of Choiseul
guadalcanal|Guadalcanal||C|waterfall|Thác Tenaru|Tenaru Falls
isabel|Isabel||O|sea_turtle|Rùa biển khu bảo tồn Arnavon|the sea turtles of the Arnavon Islands
makira-ulawa|Makira-Ulawa||C|mountains|Núi rừng đảo Makira|the forested mountains of Makira
malaita|Malaita||O|island|Đảo nhân tạo phá Langa Langa|the artificial islands of Langa Langa Lagoon
rennell-and-bellona|Rennell and Bellona||G|lake|Hồ Tegano ở Đông Rennell|Lake Tegano in East Rennell
temotu|Temotu||O|palm_hut|Quần đảo Santa Cruz|the Santa Cruz Islands
western|Western||O|outrigger|Phá Marovo|the Marovo Lagoon
honiara|Honiara||O|boat|Cảng Point Cruz ở Honiara|Point Cruz harbour in Honiara
""",
# Vanuatu: 6 tỉnh
"VU": """
malampa|Malampa||C|fire_crater|Hồ dung nham núi lửa Marum trên đảo Ambrym|the lava lake of Marum on Ambrym
penama|Penama||C|volcano|Núi lửa Manaro trên đảo Ambae|the Manaro volcano on Ambae
sanma|Sanma||O|beach|Bãi biển Champagne trên đảo Espiritu Santo|Champagne Beach on Espiritu Santo
shefa|Shefa||C|waterfall|Thác Mele gần Port Vila|the Mele Cascades near Port Vila
tafea|Tafea||C|volcano_smoke|Núi lửa Yasur trên đảo Tanna|Mount Yasur on Tanna
torba|Torba||C|lake|Hồ Letas trên đảo Gaua|Lake Letas on Gaua
""",
# Samoa: 11 district
"WS": """
aana|A'ana||O|palm_hut|Bãi biển Return to Paradise ở Lefaga|Return to Paradise Beach at Lefaga
aiga-i-le-tai|Aiga-i-le-Tai||O|island|Đảo Manono và Apolima|Manono and Apolima islands
atua|Atua||O|beach|Bãi biển Lalomanu|Lalomanu Beach
faasaleleaga|Fa'asaleleaga||O|boat|Bến phà Salelologa trên đảo Savai'i|the Salelologa ferry wharf on Savai'i
gagaemauga|Gaga'emauga||C|volcano|Cánh đồng dung nham Saleaula|the Saleaula lava fields
gagaifomauga|Gaga'ifomauga||C|cave|Hang ống dung nham Pe'ape'a|the Pe'ape'a lava tube cave
palauli|Palauli||C|waterfall|Thác Afu Aau|Afu Aau Falls
satupaitea|Satupa'itea||C|coconut|Rặng dừa ven biển nam Savai'i|the coconut-lined south coast of Savai'i
tuamasaga|Tuamasaga||C|colonial_house|Biệt thự Vailima của Robert Louis Stevenson|Robert Louis Stevenson's Villa Vailima
vaa-o-fonoti|Va'a-o-Fonoti||O|cliffs|Vịnh Fagaloa|Fagaloa Bay
vaisigano|Vaisigano||R|cape_marker|Mũi Mulinu'u, cực tây Samoa|Cape Mulinu'u, Samoa's westernmost point
""",
# Tonga: 5 division
"TO": """
eua|'Eua||C|cliffs|Vách đá Vườn quốc gia 'Eua|the cliffs of 'Eua National Park
haapai|Ha'apai||O|beach|Bãi biển quần đảo Ha'apai|the beaches of the Ha'apai islands
niuas|Ongo Niua||C|lake|Hồ miệng núi lửa đảo Niuafo'ou|the crater lake of Niuafo'ou
tongatapu|Tongatapu||G|standing_stones|Cổng đá Ha'amonga 'a Maui|the Ha'amonga 'a Maui trilithon
vavau|Vava'u||O|whale_tail|Cá voi lưng gù ở Vava'u|the humpback whales of Vava'u
""",
# Kiribati: 3 nhóm đảo (ISO 3166-2:KI)
"KI": """
gilbert-islands|Gilbert Islands||O|outrigger|Phá Tarawa|the Tarawa Lagoon
phoenix-islands|Phoenix Islands||G|sea_turtle|Khu bảo tồn quần đảo Phoenix|the Phoenix Islands Protected Area
line-islands|Line Islands||O|island|Đảo san hô vòng Kiritimati|Kiritimati Atoll
""",
# Tuvalu: 8 đơn vị ISO (Niulakita gộp vào Niutao)
"TV": """
funafuti|Funafuti||O|island|Khu bảo tồn biển Funafuti|the Funafuti Conservation Area
nanumaga|Nanumaga||C|cave|Hang ngầm Nanumaga|the underwater caves of Nanumaga
nanumea|Nanumea||C|church|Nhà thờ trên đảo Nanumea|the church of Nanumea
niutao|Niutao||C|lake|Hồ nước trong đảo Niutao|the inland lakes of Niutao
nui|Nui||O|palm_hut|Phá đảo Nui|the Nui lagoon
nukufetau|Nukufetau||O|beach|Phá Nukufetau|the Nukufetau lagoon
nukulaelae|Nukulaelae||O|outrigger|Đảo san hô vòng Nukulaelae|Nukulaelae Atoll
vaitupu|Vaitupu||C|coconut|Rặng dừa đảo Vaitupu|the coconut groves of Vaitupu
""",
# Nauru: 14 district
"NR": """
aiwo|Aiwo||O|boat|Bến tàu Aiwo|the Aiwo boat harbour
anabar|Anabar||O|beach|Bãi biển Anabar|Anabar beach
anetan|Anetan||C|coconut|Rặng dừa ven biển Anetan|the coconut palms of Anetan
anibare|Anibare||O|beach|Vịnh Anibare|Anibare Bay
baitsi|Baitsi||C|cliffs|Bờ đá san hô Baitsi|the coral pinnacles of Baitsi
boe|Boe||O|palm_hut|Bờ biển hoàng hôn Boe|the sunset coast of Boe
buada|Buada||C|lake|Phá Buada|Buada Lagoon
denigomodu|Denigomodu||C|forest|Cao nguyên trung tâm Nauru|the central plateau of Nauru
ewa|Ewa||C|cliffs|Bờ biển phía bắc Ewa|the north coast of Ewa
ijuw|Ijuw||O|island|Rạn san hô ven bờ Ijuw|the fringing reef of Ijuw
meneng|Meneng||O|dolphin|Cá heo ngoài khơi Meneng|the dolphins off Meneng
nibok|Nibok||C|forest|Rừng cây trên cao nguyên Nibok|the plateau woodland of Nibok
uaboe|Uaboe||O|outrigger|Thuyền đánh cá ven bờ Uaboe|the fishing canoes of Uaboe
yaren|Yaren||C|cave|Giếng ngầm Moqua|the Moqua Well
""",
# Micronesia: 4 bang
"FM": """
chuuk|Chuuk||O|island|Phá Chuuk|the Chuuk Lagoon
kosrae|Kosrae||C|mountains|Núi Sleeping Lady|the Sleeping Lady mountain
pohnpei|Pohnpei||G|ruins|Thành đá Nan Madol|the stone city of Nan Madol
yap|Yap||C|palm_hut|Làng truyền thống và tiền đá Rai ở Yap|the traditional villages and Rai stone money of Yap
""",
# Quần đảo Marshall: 10 đảo san hô có người ở tiêu biểu (không dùng đủ 24 đơn vị ISO)
"MH": """
majuro|Majuro||O|island|Phá Majuro|the Majuro Lagoon
kwajalein|Kwajalein||O|boat|Phá Kwajalein, một trong những phá lớn nhất thế giới|the Kwajalein Lagoon, one of the world's largest
arno|Arno||O|beach|Bãi biển đảo san hô Arno|the beaches of Arno Atoll
ailinglaplap|Ailinglaplap||C|coconut|Rặng dừa Ailinglaplap|the coconut groves of Ailinglaplap
jaluit|Jaluit||O|sea_turtle|Khu bảo tồn biển Jaluit|the Jaluit Atoll Conservation Area
wotje|Wotje||O|palm_hut|Đảo san hô vòng Wotje|Wotje Atoll
likiep|Likiep||C|colonial_house|Nhà cổ trên đảo Likiep|the historic houses of Likiep
mili|Mili||O|outrigger|Thuyền buồm truyền thống ở Mili|the traditional sailing canoes of Mili
ebon|Ebon||O|dolphin|Cá heo phá Ebon|the dolphins of Ebon Lagoon
bikini|Bikini||O|whale_shark|Rạn san hô phá Bikini|the coral reefs of Bikini Lagoon
""",
# Palau: 16 bang
"PW": """
aimeliik|Aimeliik||C|mountains|Đồi bậc thang cổ Aimeliik|the ancient terraced hills of Aimeliik
airai|Airai||G|palm_hut|Nhà hội Bai cổ ở Airai|the traditional Airai Bai meeting house
angaur|Angaur||O|island|Đảo Angaur|Angaur Island
hatohobei|Hatohobei||O|sea_turtle|Rạn san hô Helen|Helen Reef
kayangel|Kayangel||O|beach|Đảo san hô vòng Kayangel|Kayangel Atoll
koror|Koror||G|karst_bay|Phá Nam quần đảo Rock Islands|the Rock Islands Southern Lagoon
melekeok|Melekeok||C|lake|Hồ Ngardok|Lake Ngardok
ngaraard|Ngaraard||C|coconut|Bờ biển phía bắc Ngaraard|the northern shore of Ngaraard
ngarchelong|Ngarchelong||G|standing_stones|Cột đá cổ Badrulchau|the Badrulchau stone monoliths
ngardmau|Ngardmau||C|waterfall|Thác Ngardmau|Ngardmau Waterfall
ngaremlengui|Ngaremlengui||C|river|Sông Ngermeskang|the Ngermeskang River
ngatpang|Ngatpang||O|forest|Rừng ngập mặn vịnh Ngeremeduu|the mangroves of Ngeremeduu Bay
ngchesar|Ngchesar||C|cliffs|Bờ biển phía đông Ngchesar|the eastern coast of Ngchesar
ngiwal|Ngiwal||O|palm_hut|Bãi biển Ngiwal|Ngiwal beach
peleliu|Peleliu||O|dolphin|Vách lặn Peleliu|the Peleliu Wall dive site
sonsorol|Sonsorol||O|outrigger|Quần đảo Tây Nam Sonsorol|the Southwest Islands of Sonsorol
""",
# Samoa thuộc Mỹ: 3 district + 2 đảo không hợp nhất = 5
"AS": """
eastern|Eastern||O|boat|Cảng Pago Pago|Pago Pago Harbor
western|Western||O|sea_turtle|Vịnh Fagatele|Fagatele Bay
manua|Manu'a||O|beach|Bãi biển Ofu|Ofu Beach
swains-island|Swains Island||O|coconut|Rặng dừa đảo Swains|the coconut groves of Swains Island
rose-atoll|Rose Atoll||R|island|Đảo san hô vòng Rose|Rose Atoll
""",
# Guam: 3 làng tiêu biểu
"GU": """
hagatna|Hagåtña||G|cathedral|Nhà thờ chính toà Dulce Nombre de Maria|the Dulce Nombre de Maria Cathedral
tamuning|Tamuning||O|beach|Vịnh Tumon|Tumon Bay
umatac|Umatac||C|fort|Pháo đài Soledad nhìn ra vịnh Umatac|Fort Soledad above Umatac Bay
""",
# Quần đảo Bắc Mariana: 4 đô thị
"MP": """
saipan|Saipan||O|island|Đảo Managaha|Managaha Island
tinian|Tinian||G|standing_stones|Cột đá latte nhà Taga|the latte stones of the House of Taga
rota|Rota||C|cliffs|Vách đá và khu bảo tồn chim Rota|the bird sanctuary cliffs of Rota
northern-islands|Northern Islands||C|volcano_smoke|Núi lửa đảo Pagan|the Pagan volcano
""",
# Các tiểu đảo xa của Mỹ: 9 đảo/rạn
"UM": """
wake-island|Wake Island||O|island|Đảo san hô vòng Wake|Wake Atoll
midway-atoll|Midway Atoll||O|seal|Hải cẩu thầy tu Hawaii ở Midway|the Hawaiian monk seals of Midway
palmyra-atoll|Palmyra Atoll||O|coconut|Rừng dừa và phá Palmyra|the palm forests and lagoons of Palmyra
johnston-atoll|Johnston Atoll||O|sea_turtle|Rùa biển quanh Johnston|the sea turtles of Johnston Atoll
baker-island|Baker Island||O|beach|Đảo Baker|Baker Island
howland-island|Howland Island||R|lighthouse|Hải đăng Earhart trên đảo Howland|the Earhart Light on Howland Island
jarvis-island|Jarvis Island||O|island|Đảo Jarvis|Jarvis Island
kingman-reef|Kingman Reef||O|dolphin|Rạn san hô Kingman|Kingman Reef
navassa-island|Navassa Island||C|cliffs|Vách đá vôi đảo Navassa|the limestone cliffs of Navassa
""",
# Quần đảo Cook: 8 đảo chính
"CK": """
rarotonga|Rarotonga||C|mountains|Đỉnh Te Rua Manga (The Needle)|Te Rua Manga (The Needle)
aitutaki|Aitutaki||O|island|Phá Aitutaki|the Aitutaki Lagoon
atiu|Atiu||C|cave|Hang Anatakitaki|Anatakitaki Cave
mangaia|Mangaia||C|cliffs|Vách đá makatea Mangaia|the makatea cliffs of Mangaia
mauke|Mauke||O|beach|Bãi biển đảo Mauke|the beaches of Mauke
mitiaro|Mitiaro||C|lake|Hồ Te Rotonui|Lake Te Rotonui
manihiki|Manihiki||O|boat|Trại ngọc trai đen phá Manihiki|the black pearl farms of Manihiki Lagoon
penrhyn|Penrhyn||O|outrigger|Phá Tongareva|the Tongareva Lagoon
""",
# Niue: 1 dòng
"NU": """
niue|Niue||C|cliffs|Hẻm vực Togo|the Togo Chasm
""",
# Tokelau: 3 đảo san hô
"TK": """
atafu|Atafu||O|island|Đảo san hô vòng Atafu|Atafu Atoll
fakaofo|Fakaofo||O|outrigger|Thuyền độc mộc ở Fakaofo|the outrigger canoes of Fakaofo
nukunonu|Nukunonu||O|palm_hut|Phá Nukunonu|the Nukunonu lagoon
""",
# Đảo Norfolk: 1 dòng
"NF": """
norfolk-island|Norfolk Island||C|pine_hills|Rặng thông Norfolk|the Norfolk Island pines
""",
# Quần đảo Pitcairn: 4 đảo
"PN": """
pitcairn|Pitcairn||O|boat|Vịnh Bounty|Bounty Bay
henderson|Henderson||G|forest|Đảo Henderson, di sản thiên nhiên thế giới|Henderson Island World Heritage Site
oeno|Oeno||O|beach|Đảo san hô vòng Oeno|Oeno Atoll
ducie|Ducie||O|island|Đảo san hô vòng Ducie|Ducie Atoll
""",
}
