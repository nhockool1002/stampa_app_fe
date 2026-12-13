# Stampa — Nam Phi châu Phi: ZA, NA, BW, ZW, ZM, MZ, LS, SZ, SH.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Trung lập: chỉ địa danh du lịch / thiên nhiên / văn hoá.

REGION = "AFS"

COUNTRIES = {
    "ZA": dict(name="SOUTH AFRICA", en="South Africa", native="", icon="table_mountain",
               lm_vi="Núi Bàn ở Cape Town", lm_en="Table Mountain above Cape Town"),
    "NA": dict(name="NAMIBIA", en="Namibia", native="", icon="dunes",
               lm_vi="Cồn cát đỏ Sossusvlei", lm_en="the red dunes of Sossusvlei"),
    "BW": dict(name="BOTSWANA", en="Botswana", native="", icon="elephant",
               lm_vi="Voi ở Vườn quốc gia Chobe", lm_en="the elephants of Chobe National Park"),
    "ZW": dict(name="ZIMBABWE", en="Zimbabwe", native="", icon="waterfall",
               lm_vi="Thác Victoria", lm_en="Victoria Falls"),
    "ZM": dict(name="ZAMBIA", en="Zambia", native="", icon="waterfall",
               lm_vi="Thác Victoria (Mosi-oa-Tunya)", lm_en="Victoria Falls (Mosi-oa-Tunya)"),
    "MZ": dict(name="MOZAMBIQUE", en="Mozambique", native="", icon="fort",
               lm_vi="Pháo đài São Sebastião trên Đảo Mozambique", lm_en="the Fort of São Sebastião on the Island of Mozambique"),
    "LS": dict(name="LESOTHO", en="Lesotho", native="", icon="mountains",
               lm_vi="Dãy núi Maloti", lm_en="the Maloti Mountains"),
    "SZ": dict(name="ESWATINI", en="Eswatini", native="", icon="mountains",
               lm_vi="Thung lũng Ezulwini", lm_en="the Ezulwini Valley"),
    "SH": dict(name="SAINT HELENA", en="Saint Helena, Ascension and Tristan da Cunha", native="", icon="island",
               lm_vi="Đảo Saint Helena giữa Nam Đại Tây Dương", lm_en="Saint Helena island in the South Atlantic"),
}

COUNTRY_EN = {"ZA": "SOUTH AFRICA", "NA": "NAMIBIA", "BW": "BOTSWANA", "ZW": "ZIMBABWE", "ZM": "ZAMBIA",
              "MZ": "MOZAMBIQUE", "LS": "LESOTHO", "SZ": "ESWATINI", "SH": "SAINT HELENA"}

BLOCKS = {
# Nam Phi — 9 tỉnh
"ZA": """
eastern-cape|Eastern Cape||C|elephant|Voi ở Vườn quốc gia Addo|the elephants of Addo Elephant National Park
free-state|Free State||C|cliffs|Vách sa thạch Vườn quốc gia Golden Gate Highlands|the sandstone cliffs of Golden Gate Highlands National Park
gauteng|Gauteng||G|cave|Hang Sterkfontein ở Cái nôi Loài người|the Sterkfontein Caves in the Cradle of Humankind
kwazulu-natal|KwaZulu-Natal||G|mountains|Dãy núi Drakensberg (uKhahlamba)|the uKhahlamba-Drakensberg mountains
limpopo|Limpopo||C|baobab|Cây bao báp ở Vườn quốc gia Mapungubwe|the baobabs of Mapungubwe National Park
mpumalanga|Mpumalanga||C|lion|Sư tử ở Vườn quốc gia Kruger|the lions of Kruger National Park
north-west|North West||C|zebra|Ngựa vằn ở Vườn quốc gia Pilanesberg|the zebras of Pilanesberg National Park
northern-cape|Northern Cape||C|waterfall|Thác Augrabies trên sông Orange|the Augrabies Falls on the Orange River
western-cape|Western Cape||C|table_mountain|Núi Bàn ở Cape Town|Table Mountain above Cape Town
""",
# Namibia — 14 vùng
"NA": """
erongo|Erongo||C|mountains|Núi đá granite Spitzkoppe|the granite peaks of Spitzkoppe
hardap|Hardap||G|dunes|Cồn cát đỏ Sossusvlei|the red dunes of Sossusvlei
karas|Karas||C|canyon|Hẻm núi Fish River|the Fish River Canyon
kavango-east|Kavango East||C|river|Ghềnh thác Popa trên sông Okavango|the Popa Falls rapids on the Okavango River
kavango-west|Kavango West||C|boat|Thuyền độc mộc trên sông Okavango|dugout canoes on the Okavango River
khomas|Khomas||C|church|Nhà thờ Christuskirche ở Windhoek|the Christuskirche in Windhoek
kunene|Kunene||C|waterfall|Thác Epupa trên sông Kunene|the Epupa Falls on the Kunene River
ohangwena|Ohangwena||C|forest|Rừng cộng đồng Okongo|the Okongo Community Forest
omaheke|Omaheke||C|acacia|Thảo nguyên Kalahari|the Kalahari savanna
omusati|Omusati||C|baobab|Cây bao báp Ombalantu ở Outapi|the Ombalantu Baobab in Outapi
oshana|Oshana||O|flamingo|Hồng hạc ở hồ Oponono|the flamingos of Lake Oponono
oshikoto|Oshikoto||C|giraffe|Hươu cao cổ ở Vườn quốc gia Etosha|the giraffes of Etosha National Park
otjozondjupa|Otjozondjupa||C|cliffs|Cao nguyên Waterberg|the Waterberg Plateau
zambezi|Zambezi||C|elephant|Voi ở Vườn quốc gia Nkasa Rupara|the elephants of Nkasa Rupara National Park
""",
# Botswana — 10 district (ISO 3166-2:BW)
"BW": """
central|Central||C|flamingo|Hồng hạc ở chảo muối Makgadikgadi|the flamingos of the Makgadikgadi Pans
chobe|Chobe||C|elephant|Voi ở Vườn quốc gia Chobe|the elephants of Chobe National Park
ghanzi|Ghanzi||C|lion|Sư tử ở Khu bảo tồn Trung Kalahari|the lions of the Central Kalahari Game Reserve
kgalagadi|Kgalagadi||C|dunes|Cồn cát đỏ Vườn xuyên biên giới Kgalagadi|the red dunes of the Kgalagadi Transfrontier Park
kgatleng|Kgatleng||C|colonial_house|Bảo tàng Phuthadikobo ở Mochudi|the Phuthadikobo Museum in Mochudi
kweneng|Kweneng||C|cave|Hang Lepalong gần Molepolole|the Lepalong Caves near Molepolole
north-east|North East||C|ruins|Tàn tích đá Domboshaba|the Domboshaba stone ruins
north-west|North West||G|boat|Thuyền mokoro ở đồng bằng Okavango|mokoro canoes in the Okavango Delta
south-east|South East||C|giraffe|Hươu cao cổ ở Khu bảo tồn Mokolodi|the giraffes of Mokolodi Nature Reserve
southern|Southern||C|cliffs|Tranh đá Manyana|the Manyana rock paintings
""",
# Zimbabwe — 10 tỉnh
"ZW": """
bulawayo|Bulawayo||C|train|Bảo tàng Đường sắt Bulawayo|the Bulawayo Railway Museum
harare|Harare||C|statue|Công viên điêu khắc đá Chapungu|the Chapungu Sculpture Park
manicaland|Manicaland||C|tea_hills|Đồi chè thung lũng Honde|the tea estates of the Honde Valley
mashonaland-central|Mashonaland Central||C|forest|Vùng hoang dã Mavuradonha|the Mavuradonha Wilderness
mashonaland-east|Mashonaland East||C|cave|Hang đá Domboshava|the rock caves of Domboshava
mashonaland-west|Mashonaland West||O|houseboat|Nhà thuyền trên hồ Kariba|houseboats on Lake Kariba
masvingo|Masvingo||G|ruins|Tàn tích Đại Zimbabwe|the ruins of Great Zimbabwe
matabeleland-north|Matabeleland North||G|waterfall|Thác Victoria|Victoria Falls
matabeleland-south|Matabeleland South||G|mountains|Đồi đá Matobo|the Matobo Hills
midlands|Midlands||C|lion|Sư tử ở Antelope Park, Gweru|the lions of Antelope Park in Gweru
""",
# Zambia — 10 tỉnh
"ZM": """
central|Central||C|forest|Vườn quốc gia Kasanka|Kasanka National Park
copperbelt|Copperbelt||C|forest|Khu bảo tồn tinh tinh Chimfunshi|the Chimfunshi Wildlife Orphanage
eastern|Eastern||C|giraffe|Hươu cao cổ Thornicroft ở Nam Luangwa|Thornicroft's giraffes in South Luangwa
luapula|Luapula||C|waterfall|Thác Ntumbachushi|the Ntumbachushi Falls
lusaka|Lusaka||C|elephant|Trại voi mồ côi Lilayi|the Lilayi Elephant Nursery
muchinga|Muchinga||C|chateau|Trang viên Shiwa Ng'andu|the Shiwa Ng'andu manor house
northern|Northern||O|lake|Hồ Tanganyika ở Mpulungu|Lake Tanganyika at Mpulungu
north-western|North-Western||C|river|Đầu nguồn sông Zambezi|the Source of the Zambezi
southern|Southern||G|waterfall|Thác Victoria (Mosi-oa-Tunya)|Victoria Falls (Mosi-oa-Tunya)
western|Western||C|boat|Thuyền hoàng gia lễ hội Kuomboka|the royal barge of the Kuomboka ceremony
""",
# Mozambique — 10 tỉnh + thành phố Maputo
"MZ": """
cabo-delgado|Cabo Delgado||O|island|Quần đảo Quirimbas|the Quirimbas Archipelago
gaza|Gaza||O|beach|Phá và bãi biển Bilene|the lagoon and beach of Bilene
inhambane|Inhambane||O|whale_shark|Cá mập voi ở bãi Tofo|the whale sharks of Tofo Beach
manica|Manica||C|mountains|Núi Binga trong dãy Chimanimani|Mount Binga in the Chimanimani Mountains
maputo|Maputo||O|dolphin|Cá heo ở Ponta do Ouro|the dolphins of Ponta do Ouro
cidade-de-maputo|Cidade de Maputo||C|train|Ga xe lửa trung tâm Maputo|the Maputo Central Railway Station
nampula|Nampula||G|fort|Pháo đài São Sebastião trên Đảo Mozambique|the Fort of São Sebastião on the Island of Mozambique
niassa|Niassa||O|lake|Hồ Niassa|Lake Niassa
sofala|Sofala||C|lion|Sư tử ở Vườn quốc gia Gorongosa|the lions of Gorongosa National Park
tete|Tete||C|river|Sông Zambezi ở Tete|the Zambezi River at Tete
zambezia|Zambézia||C|tea_hills|Đồi chè Gurúè|the tea hills of Gurúè
""",
# Lesotho — 10 district
"LS": """
berea|Berea||C|cave|Làng nhà hang Ha Kome|the Ha Kome cave houses
butha-buthe|Butha-Buthe||C|chalet|Khu trượt tuyết Afriski|the Afriski mountain resort
leribe|Leribe||C|forest|Vườn quốc gia Ts'ehlanyane|Ts'ehlanyane National Park
mafeteng|Mafeteng||C|horse|Cưỡi ngựa Basotho ở Malealea|Basotho pony trekking at Malealea
maseru|Maseru||C|waterfall|Thác Maletsunyane ở Semonkong|the Maletsunyane Falls at Semonkong
mohales-hoek|Mohale's Hoek||C|river|Thung lũng sông Senqu|the Senqu River valley
mokhotlong|Mokhotlong||R|border_gate|Đèo Sani|the Sani Pass
qachas-nek|Qacha's Nek||G|mountains|Vườn quốc gia Sehlabathebe|Sehlabathebe National Park
quthing|Quthing||C|cave|Nhà hang Masitise|the Masitise Cave House
thaba-tseka|Thaba-Tseka||C|lake|Hồ đập Katse|the Katse Dam reservoir
""",
# Eswatini — 4 vùng
"SZ": """
hhohho|Hhohho||C|waterfall|Thác Malolotja|the Malolotja Falls
lubombo|Lubombo||C|lion|Sư tử ở Vườn quốc gia hoàng gia Hlane|the lions of Hlane Royal National Park
manzini|Manzini||C|zebra|Ngựa vằn ở Khu bảo tồn Mlilwane|the zebras of Mlilwane Wildlife Sanctuary
shiselweni|Shiselweni||C|cliffs|Hẻm núi Mahamba|the Mahamba Gorge
""",
# Saint Helena, Ascension & Tristan da Cunha — 3 phần
"SH": """
saint-helena|Saint Helena||O|whale_shark|Cá mập voi ngoài khơi Saint Helena|the whale sharks off Saint Helena
ascension|Ascension||O|sea_turtle|Rùa xanh đẻ trứng trên đảo Ascension|green turtles nesting on Ascension Island
tristan-da-cunha|Tristan da Cunha||O|volcano|Núi lửa Queen Mary's Peak|the Queen Mary's Peak volcano
""",
}
