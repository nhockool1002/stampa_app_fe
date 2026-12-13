# Stampa — dữ liệu Đông Á (phần 2): JP (47 tỉnh), KR (17), KP (13), MN (21 aimag + Ulaanbaatar)
# Mỗi dòng: slug|Tên hiển thị|Tên bản gốc|khuôn|icon|địa danh VI|địa danh EN

REGION = "EA"

COUNTRIES = {
    "JP": dict(name="JAPAN", en="Japan", native="日本", icon="fuji",
               lm_vi="Núi Phú Sĩ", lm_en="Mount Fuji"),
    "KR": dict(name="SOUTH KOREA", en="South Korea", native="대한민국", icon="hanok",
               lm_vi="Làng hanok Bukchon", lm_en="the Bukchon Hanok Village"),
    "KP": dict(name="NORTH KOREA", en="North Korea", native="조선", icon="mountains",
               lm_vi="Núi Kumgang", lm_en="Mount Kumgang"),
    "MN": dict(name="MONGOLIA", en="Mongolia", native="Монгол Улс", icon="yurt",
               lm_vi="Lều ger trên thảo nguyên", lm_en="the ger of the steppe"),
}

COUNTRY_EN = {"JP": "JAPAN", "KR": "SOUTH KOREA", "KP": "NORTH KOREA", "MN": "MONGOLIA"}

BLOCKS = {
"JP": """
hokkaido|Hokkaido|北海道|C|bear|Gấu nâu bán đảo Shiretoko|the brown bears of Shiretoko
aomori|Aomori|青森|C|sakura|Hoa anh đào thành Hirosaki|the cherry blossoms of Hirosaki Castle
iwate|Iwate|岩手|G|buddha|Kim Sắc Đường chùa Chūson-ji|the Golden Hall of Chūson-ji
miyagi|Miyagi|宮城|O|island|Vịnh Matsushima|Matsushima Bay
akita|Akita|秋田|C|lake|Hồ Tazawa|Lake Tazawa
yamagata|Yamagata|山形|C|temple_gate|Chùa núi Yamadera|the mountain temple of Yamadera
fukushima|Fukushima|福島|C|japan_castle|Thành Tsuruga|Tsuruga Castle
ibaraki|Ibaraki|茨城|C|waterfall|Thác Fukuroda|Fukuroda Falls
tochigi|Tochigi|栃木|G|temple_gate|Đền Nikkō Tōshō-gū|the Nikkō Tōshō-gū shrine
gunma|Gunma|群馬|C|onsen|Suối nước nóng Kusatsu|the Kusatsu hot springs
saitama|Saitama|埼玉|C|river|Hẻm sông Nagatoro|the Nagatoro river gorge
chiba|Chiba|千葉|C|pagoda_tower|Tháp ba tầng chùa Naritasan|the pagoda of Naritasan Temple
tokyo|Tokyo|東京|C|tv_tower|Tháp Tokyo Skytree|the Tokyo Skytree
kanagawa|Kanagawa|神奈川|C|buddha|Đại Phật Kamakura|the Great Buddha of Kamakura
niigata|Niigata|新潟|O|island|Đảo Sado|Sado Island
toyama|Toyama|富山|C|mountains|Dãy Tateyama|the Tateyama mountains
ishikawa|Ishikawa|石川|C|rice_terrace|Ruộng bậc thang Shiroyone Senmaida|the Shiroyone Senmaida rice terraces
fukui|Fukui|福井|C|temple_gate|Chùa Eihei-ji|Eihei-ji Temple
yamanashi|Yamanashi|山梨|C|fuji|Núi Phú Sĩ từ chùa Chūreitō|Mount Fuji from the Chūreitō Pagoda
nagano|Nagano|長野|C|japan_castle|Thành Matsumoto|Matsumoto Castle
gifu|Gifu|岐阜|G|rong_house|Làng mái gasshō Shirakawa-gō|the gasshō houses of Shirakawa-gō
shizuoka|Shizuoka|静岡|C|tea_hills|Đồi chè dưới chân núi Phú Sĩ|the tea fields beneath Mount Fuji
aichi|Aichi|愛知|C|japan_castle|Thành Nagoya|Nagoya Castle
mie|Mie|三重|O|island|Đá vợ chồng Meoto Iwa|the Meoto Iwa wedded rocks
shiga|Shiga|滋賀|O|lake|Hồ Biwa|Lake Biwa
kyoto|Kyoto|京都|G|torii|Cổng torii Fushimi Inari|the torii of Fushimi Inari
osaka|Osaka|大阪|C|tv_tower|Tháp Tsūtenkaku|the Tsūtenkaku Tower
hyogo|Hyogo|兵庫|G|japan_castle|Thành Himeji|Himeji Castle
nara|Nara|奈良|C|deer|Đàn hươu công viên Nara|the deer of Nara Park
wakayama|Wakayama|和歌山|G|waterfall|Thác Nachi|Nachi Falls
tottori|Tottori|鳥取|C|dunes|Đồi cát Tottori|the Tottori Sand Dunes
shimane|Shimane|島根|C|torii|Đại xã Izumo|the Izumo Grand Shrine
okayama|Okayama|岡山|C|boat|Kênh cổ Kurashiki|the Kurashiki Bikan canal
hiroshima|Hiroshima|広島|O|torii|Cổng torii nổi Itsukushima|the floating torii of Itsukushima
yamaguchi|Yamaguchi|山口|C|cave|Hang Akiyoshi-dō|Akiyoshi-dō Cave
tokushima|Tokushima|徳島|O|cable_bridge|Cầu Ōnaruto trên xoáy nước Naruto|the Ōnaruto Bridge over the Naruto whirlpools
kagawa|Kagawa|香川|C|pine_hills|Vườn thông Ritsurin|the pines of Ritsurin Garden
ehime|Ehime|愛媛|C|onsen|Suối nước nóng Dōgo|the Dōgo Onsen
kochi|Kochi|高知|C|river|Sông Shimanto|the Shimanto River
fukuoka|Fukuoka|福岡|C|temple_gate|Đền Dazaifu Tenman-gū|the Dazaifu Tenman-gū shrine
saga|Saga|佐賀|C|vase|Gốm sứ Arita|Arita porcelain
nagasaki|Nagasaki|長崎|G|church|Nhà thờ Ōura|Ōura Church
kumamoto|Kumamoto|熊本|C|volcano|Núi lửa Aso|Mount Aso
oita|Oita|大分|C|onsen|Suối nước nóng Beppu|the hot springs of Beppu
miyazaki|Miyazaki|宮崎|C|waterfall|Hẻm núi Takachiho|the Takachiho Gorge
kagoshima|Kagoshima|鹿児島|C|volcano_smoke|Núi lửa Sakurajima|Sakurajima volcano
okinawa|Okinawa|沖縄|O|beach|Bãi biển quần đảo Kerama|the beaches of the Kerama Islands
""",
"KR": """
seoul|Seoul|서울|C|tv_tower|Tháp N Seoul|the N Seoul Tower
busan|Busan|부산|O|beach|Bãi biển Haeundae|Haeundae Beach
daegu|Daegu|대구|C|buddha|Tượng Phật Gatbawi núi Palgong|the Gatbawi Buddha of Palgongsan
incheon|Incheon|인천|C|cable_bridge|Cầu Incheon|the Incheon Bridge
gwangju|Gwangju|광주|C|mountains|Núi Mudeung|Mudeungsan
daejeon|Daejeon|대전|C|tv_tower|Tháp Hanbit Expo|the Expo Hanbit Tower
ulsan|Ulsan|울산|C|bamboo|Rừng tre Simni sông Taehwa|the Simni bamboo forest on the Taehwa River
sejong|Sejong|세종|C|lake|Công viên hồ Sejong|Sejong Lake Park
gyeonggi|Gyeonggi|경기|G|fort|Pháo đài Hwaseong|Hwaseong Fortress
gangwon|Gangwon|강원|C|mountains|Núi Seorak|Seoraksan
chungbuk|Chungbuk|충북|C|river|Ba đảo đá Dodamsambong|the Dodamsambong rocks of Danyang
chungnam|Chungnam|충남|G|pagoda_tower|Tháp đá năm tầng chùa Jeongnim|the five-storey stone pagoda of Jeongnimsa
jeonbuk|Jeonbuk|전북|C|hanok|Làng hanok Jeonju|the Jeonju Hanok Village
jeonnam|Jeonnam|전남|C|tea_hills|Đồi chè xanh Boseong|the Boseong green tea fields
gyeongbuk|Gyeongbuk|경북|G|temple_gate|Chùa Bulguksa|Bulguksa Temple
gyeongnam|Gyeongnam|경남|C|sakura|Hoa anh đào Jinhae|the Jinhae cherry blossoms
jeju|Jeju|제주|O|volcano|Núi lửa Seongsan Ilchulbong|Seongsan Ilchulbong
""",
"KP": """
pyongyang|Pyongyang|평양|C|gate_pavilion|Cổng Taedong|the Taedong Gate
nampo|Nampo|남포|C|onsen|Suối nước nóng Ryonggang|the Ryonggang hot springs
rason|Rason|라선|O|island|Đảo Pipha|Pipha Island
kaesong|Kaesong|개성|G|citadel_gate|Cổng Nam thành Kaesong|the South Gate of Kaesong
south-pyongan|South Pyongan|평남|C|cave|Hang Songam|Songam Cave
north-pyongan|North Pyongan|평북|C|mountains|Núi Myohyang|Mount Myohyang
chagang|Chagang|자강|C|river|Sông Áp Lục|the Amrok (Yalu) River
south-hwanghae|South Hwanghae|황남|R|cape_marker|Mũi Jangsan|Cape Jangsan
north-hwanghae|North Hwanghae|황북|C|fort|Thành núi Jongbang|the Jongbang Mountain Fortress
kangwon|Kangwon|강원|C|mountains|Núi Kumgang|Mount Kumgang
south-hamgyong|South Hamgyong|함남|O|beach|Bãi biển Majon|Majon Beach
north-hamgyong|North Hamgyong|함북|C|peak_flag|Núi Chilbo|Mount Chilbo
ryanggang|Ryanggang|량강|C|volcano|Núi Paektu và hồ Thiên Trì|Mount Paektu and its crater lake
""",
"MN": """
ulaanbaatar|Ulaanbaatar|Улаанбаатар|C|temple_gate|Tu viện Gandan|Gandan Monastery
arkhangai|Arkhangai|Архангай|C|lake|Hồ Terkhiin Tsagaan|Terkhiin Tsagaan Lake
bayan-olgii|Bayan-Olgii|Баян-Өлгий|C|mountains|Núi Altai Tavan Bogd|the Altai Tavan Bogd peaks
bayankhongor|Bayankhongor|Баянхонгор|C|onsen|Suối nước nóng Shargaljuut|the Shargaljuut hot springs
bulgan|Bulgan|Булган|C|volcano|Núi lửa Uran-Togoo|the Uran-Togoo volcano
darkhan-uul|Darkhan-Uul|Дархан-Уул|C|river|Thung lũng sông Kharaa|the Kharaa River valley
dornod|Dornod|Дорнод|C|lake|Hồ Buir|Buir Lake
dornogovi|Dornogovi|Дорноговь|C|buddha|Tu viện Khamaryn Khiid|the Khamaryn Khiid monastery
dundgovi|Dundgovi|Дундговь|C|mountains|Vách đá Tsagaan Suvarga|the Tsagaan Suvarga cliffs
govi-altai|Govi-Altai|Говь-Алтай|C|camel|Lạc đà hoang Gobi|the wild camels of the Great Gobi
govisumber|Govisumber|Говьсүмбэр|C|horse|Thảo nguyên Choir|the Choir steppe
khentii|Khentii|Хэнтий|G|peak_flag|Núi thiêng Burkhan Khaldun|the sacred Burkhan Khaldun mountain
khovd|Khovd|Ховд|C|cave|Hang Tsenkher|Tsenkheriin Agui cave
khovsgol|Khovsgol|Хөвсгөл|O|lake|Hồ Khövsgöl|Lake Khövsgöl
omnogovi|Omnogovi|Өмнөговь|C|dunes|Đồi cát Khongoryn Els|the Khongoryn Els dunes
orkhon|Orkhon|Орхон|C|skyline|Thành phố Erdenet|the city of Erdenet
ovorkhangai|Ovorkhangai|Өвөрхангай|G|chedi|Tường bảo tháp tu viện Erdene Zuu|the stupa walls of Erdene Zuu
selenge|Selenge|Сэлэнгэ|G|temple_gate|Tu viện Amarbayasgalant|Amarbayasgalant Monastery
sukhbaatar|Sukhbaatar|Сүхбаатар|C|volcano|Núi lửa tắt Shiliin Bogd|the extinct Shiliin Bogd volcano
tov|Tov|Төв|C|statue|Tượng Thành Cát Tư Hãn cưỡi ngựa|the Chinggis Khaan Equestrian Statue
uvs|Uvs|Увс|G|lake|Hồ Uvs|Uvs Lake
zavkhan|Zavkhan|Завхан|C|peak_flag|Đỉnh Otgontenger|Otgontenger peak
""",
}
