# Stampa — Bắc Á (phần châu Á của Nga) + Trung Á.
# RU: chỉ các chủ thể liên bang thuộc Quận LB Siberia (10) + Viễn Đông (11) + 6 chủ thể Quận Ural phía đông dãy Ural = 27.
# KZ: 17 tỉnh + 3 thành phố trực thuộc = 20. UZ: 12 tỉnh + Karakalpakstan + TP Tashkent = 14.
# KG: 7 tỉnh + Bishkek + Osh = 9. TJ: 5. TM: 5 tỉnh + Ashgabat = 6.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN

REGION = {"RU": "NA", "KZ": "CA", "UZ": "CA", "KG": "CA", "TJ": "CA", "TM": "CA"}

COUNTRIES = {
    "RU": dict(name="RUSSIA", en="Russia", native="Россия", icon="onion_dome",
               lm_vi="Nhà thờ Chính thống mái củ hành", lm_en="the onion-domed Orthodox churches"),
    "KZ": dict(name="KAZAKHSTAN", en="Kazakhstan", native="Қазақстан", icon="yurt",
               lm_vi="Lều yurt trên thảo nguyên", lm_en="the yurts of the steppe"),
    "UZ": dict(name="UZBEKISTAN", en="Uzbekistan", native="", icon="madrasa",
               lm_vi="Quảng trường Registan", lm_en="the Registan"),
    "KG": dict(name="KYRGYZSTAN", en="Kyrgyzstan", native="Кыргызстан", icon="yurt",
               lm_vi="Lều boz üy của dân du mục", lm_en="the nomads' boz üy yurts"),
    "TJ": dict(name="TAJIKISTAN", en="Tajikistan", native="Тоҷикистон", icon="peak_flag",
               lm_vi="Dãy núi Pamir", lm_en="the Pamir Mountains"),
    "TM": dict(name="TURKMENISTAN", en="Turkmenistan", native="", icon="horse",
               lm_vi="Ngựa Akhal-Teke", lm_en="the Akhal-Teke horses"),
}

COUNTRY_EN = {"RU": "RUSSIA", "KZ": "KAZAKHSTAN", "UZ": "UZBEKISTAN", "KG": "KYRGYZSTAN",
              "TJ": "TAJIKISTAN", "TM": "TURKMENISTAN"}

BLOCKS = {
"RU": """
altai-republic|Altai Republic|Алтай|G|lake|Hồ Teletskoye – Núi Vàng Altai|Lake Teletskoye in the Golden Mountains of Altai
altai-krai|Altai Krai|Алтайский край|C|mountains|Núi Sinyukha – vùng Kolyvan|Mount Sinyukha near Kolyvan
irkutsk|Irkutsk|Иркутская обл.|G|lake|Hồ Baikal|Lake Baikal
kemerovo|Kemerovo|Кемеровская обл.|C|pine_hills|Khu trượt tuyết Sheregesh|the Sheregesh ski slopes
krasnoyarsk|Krasnoyarsk|Красноярский край|G|waterfall|Thác nước cao nguyên Putorana|the waterfalls of the Putorana Plateau
novosibirsk|Novosibirsk|Новосибирская обл.|C|train|Ga Novosibirsk trên tuyến xuyên Siberia|Novosibirsk station on the Trans-Siberian
omsk|Omsk|Омская обл.|C|onion_dome|Nhà thờ Đức Mẹ Lên Trời Omsk|Omsk's Dormition Cathedral
tomsk|Tomsk|Томская обл.|C|colonial_house|Nhà gỗ chạm ren Tomsk|the lace-carved wooden houses of Tomsk
tuva|Tuva|Тува|R|cape_marker|Đài Trung tâm châu Á ở Kyzyl|the Centre of Asia marker in Kyzyl
khakassia|Khakassia|Хакасия|C|mountains|Dãy Tây Sayan|the Western Sayan Mountains
buryatia|Buryatia|Бурятия|C|buddha|Thiền viện Ivolginsky Datsan|the Ivolginsky Datsan
sakha|Yakutia|Якутия|G|mountains|Cột đá sông Lena|the Lena Pillars
kamchatka|Kamchatka|Камчатский край|G|volcano_smoke|Núi lửa Klyuchevskaya Sopka|the Klyuchevskaya Sopka volcano
primorsky|Primorsky Krai|Приморский край|C|cable_bridge|Cầu Russky – Vladivostok|the Russky Bridge in Vladivostok
khabarovsk|Khabarovsk|Хабаровский край|C|river|Sông Amur ở Khabarovsk|the Amur River at Khabarovsk
amur|Amur|Амурская обл.|R|rocket|Sân bay vũ trụ Vostochny|the Vostochny Cosmodrome
magadan|Magadan|Магаданская обл.|O|island|Vịnh Nagaev|Nagaev Bay
sakhalin|Sakhalin|Сахалинская обл.|O|lighthouse|Hải đăng Aniva|the Aniva Lighthouse
jewish-ao|Jewish AO|Еврейская АО|C|forest|Khu bảo tồn Bastak|the Bastak Nature Reserve
chukotka|Chukotka|Чукотка|R|cape_marker|Mũi Dezhnyov – điểm cực Đông lục địa Á-Âu|Cape Dezhnyov, the eastern tip of Eurasia
zabaykalsky|Zabaykalsky Krai|Забайкальский край|C|dunes|Đụn cát Chara dưới chân dãy Kodar|the Chara Sands below the Kodar Range
tyumen|Tyumen|Тюменская обл.|C|onsen|Suối nước nóng Tyumen|the hot springs of Tyumen
khanty-mansi|Khanty-Mansi|Ханты-Мансийский АО|C|river|Hợp lưu sông Irtysh và Ob|the confluence of the Irtysh and the Ob
yamalo-nenets|Yamalo-Nenets|Ямало-Ненецкий АО|C|reindeer|Đàn tuần lộc trên lãnh nguyên Yamal|the reindeer herds of the Yamal tundra
kurgan|Kurgan|Курганская обл.|C|onion_dome|Tu viện Dalmatovo|the Dalmatovo Monastery
chelyabinsk|Chelyabinsk|Челябинская обл.|C|lake|Hồ Turgoyak|Lake Turgoyak
sverdlovsk|Sverdlovsk|Свердловская обл.|R|cape_marker|Bia ranh giới Âu – Á gần Yekaterinburg|the Europe–Asia border marker near Yekaterinburg
""",
"KZ": """
astana|Astana|Астана|C|bayterek|Tháp Bayterek|the Bayterek Tower
almaty|Almaty|Алматы|C|tv_tower|Tháp truyền hình Kok-Tobe|the Kok-Tobe TV Tower
shymkent|Shymkent|Шымкент|C|forest|Vườn thực vật Dendropark Shymkent|the Shymkent Dendropark
abai|Abai|Абай|C|cable_bridge|Cầu treo Semey qua sông Irtysh|the Semey suspension bridge over the Irtysh
akmola|Akmola|Ақмола|C|lake|Hồ Burabay|Lake Burabay
aktobe|Aktobe|Ақтөбе|C|mosque|Thánh đường Nur Gasyr|the Nur Gasyr Mosque
almaty-region|Almaty Region|Алматы облысы|C|lake|Hồ Kolsai|the Kolsai Lakes
atyrau|Atyrau|Атырау|C|river|Sông Ural – ranh giới Âu Á ở Atyrau|the Ural River between Europe and Asia
east-kazakhstan|East Kazakhstan|Шығыс Қазақстан|C|peak_flag|Núi Belukha|Belukha Mountain
jambyl|Jambyl|Жамбыл|G|ruins|Phế tích cung điện Akyrtas|the Akyrtas palace ruins
jetisu|Jetisu|Жетісу|C|dunes|Đồi cát hát Altyn-Emel|the Singing Dune of Altyn-Emel
karaganda|Karaganda|Қарағанды|C|pine_hills|Rừng thông Karkaraly|the pine-clad Karkaraly hills
kostanay|Kostanay|Қостанай|G|forest|Rừng thông Naurzum – Saryarka|the Naurzum pine forest of Saryarka
kyzylorda|Kyzylorda|Қызылорда|R|rocket|Sân bay vũ trụ Baikonur|the Baikonur Cosmodrome
mangystau|Mangystau|Маңғыстау|C|mountains|Thung lũng Bozzhyra|the Bozzhyra Valley
north-kazakhstan|North Kazakhstan|Солтүстік Қазақстан|C|lake|Hồ Imantau|Lake Imantau
pavlodar|Pavlodar|Павлодар|C|mountains|Vườn quốc gia Bayanaul|Bayanaul National Park
turkistan|Turkistan|Түркістан|G|madrasa|Lăng Khoja Ahmed Yasawi|the Mausoleum of Khoja Ahmed Yasawi
ulytau|Ulytau|Ұлытау|C|mountains|Núi Ulytau|the Ulytau Mountains
west-kazakhstan|West Kazakhstan|Батыс Қазақстан|C|onion_dome|Nhà thờ Tổng lãnh thiên thần Michael ở Oral|the Cathedral of Archangel Michael in Oral
""",
"UZ": """
tashkent|Tashkent||C|tv_tower|Tháp truyền hình Tashkent|the Tashkent TV Tower
tashkent-region|Tashkent Region||C|mountains|Núi Chimgan|the Chimgan Mountains
karakalpakstan|Karakalpakstan||C|boat|Nghĩa địa tàu Moynaq|the ship graveyard of Moynaq
andijan|Andijan||C|mosque|Thánh đường Jome Andijan|the Jome Mosque of Andijan
bukhara|Bukhara||G|minaret|Tháp Kalyan|the Kalyan Minaret
fergana|Fergana||C|vase|Gốm Rishtan|Rishtan ceramics
jizzakh|Jizzakh||C|pine_hills|Vườn quốc gia Zaamin|Zaamin National Park
kashkadarya|Kashkadarya||G|madrasa|Cung Ak-Saray ở Shahrisabz|the Ak-Saray Palace of Shahrisabz
khorezm|Khorezm||G|fort|Thành cổ Itchan Kala – Khiva|the Itchan Kala of Khiva
namangan|Namangan||C|madrasa|Madrasa Mullah Kyrgyz|the Mullah Kyrgyz Madrasa
navoiy|Navoiy||C|yurt|Trại yurt bên hồ Aydarkul|the yurt camps by Lake Aydarkul
samarkand|Samarkand||G|madrasa|Quảng trường Registan|the Registan
surkhandarya|Surkhandarya||C|chedi|Bảo tháp Phật giáo Fayaz Tepe|the Buddhist stupa of Fayaz Tepe
syrdarya|Syrdarya||C|river|Sông Syr Darya|the Syr Darya River
""",
"KG": """
bishkek|Bishkek|Бишкек|C|ottoman_mosque|Thánh đường trung tâm Bishkek|the Central Mosque of Bishkek
osh|Osh|Ош|G|mountains|Núi thiêng Sulaiman-Too|the sacred Sulaiman-Too Mountain
batken|Batken|Баткен|C|mountains|Thung lũng Karavshin|the Karavshin Valley
chuy|Chuy|Чүй|G|minaret|Tháp Burana|the Burana Tower
issyk-kul|Issyk-Kul|Ысык-Көл|O|lake|Hồ Issyk-Kul|Lake Issyk-Kul
jalal-abad|Jalal-Abad|Жалал-Абад|C|forest|Rừng óc chó Arslanbob|the Arslanbob walnut forest
naryn|Naryn|Нарын|C|fort|Lữ quán đá Tash Rabat|the Tash Rabat caravanserai
osh-region|Osh Region|Ош облусу|C|peak_flag|Đỉnh Lenin|Lenin Peak
talas|Talas|Талас|C|madrasa|Lăng Manas Kümbez|the Manas Kümbez mausoleum
""",
"TJ": """
dushanbe|Dushanbe|Душанбе|C|flagpole|Cột cờ Dushanbe|the Dushanbe Flagpole
sughd|Sughd|Суғд|C|lake|Hồ Iskanderkul|Lake Iskanderkul
khatlon|Khatlon|Хатлон|C|forest|Khu bảo tồn Tigrovaya Balka|the Tigrovaya Balka Reserve
gorno-badakhshan|Gorno-Badakhshan|Кӯҳистони Бадахшон|G|mountains|Cao nguyên Pamir|the Pamir highlands
republican-districts|Republican Districts|Ноҳияҳои тобеи ҷумҳурӣ|C|fort|Pháo đài Hisor|the Hisor Fortress
""",
"TM": """
ashgabat|Ashgabat||C|tv_tower|Tháp Turkmenistan|the Turkmenistan Tower
ahal|Ahal||C|fire_crater|Hố lửa Darvaza|the Darvaza gas crater
balkan|Balkan||C|mountains|Hẻm núi Yangykala|the Yangykala Canyon
dashoguz|Dashoguz||G|minaret|Tháp Kutlug Timur – Kunya-Urgench|the Kutlug Timur Minaret of Kunya-Urgench
lebap|Lebap||C|dunes|Khu bảo tồn sa mạc Repetek|the Repetek desert reserve
mary|Mary||G|madrasa|Lăng Sultan Sanjar – Merv cổ|the Sultan Sanjar Mausoleum of ancient Merv
""",
}
