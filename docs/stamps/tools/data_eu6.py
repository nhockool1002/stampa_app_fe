# Stampa — Đông Âu: Ukraina, Belarus, Nga (phần châu Âu).
# UA: 24 oblast + Kyiv + CH tự trị Krym + Sevastopol = 27 (theo ISO 3166-2:UA).
# BY: 6 tỉnh + Minsk = 7.
# RU_EU: 56 chủ thể liên bang Nga thuộc châu Âu (Quận LB Trung tâm 18, Tây Bắc 11, Nam 6, Bắc Kavkaz 7, Volga 14)
#   = mọi chủ thể trong ISO 3166-2:RU KHÔNG nằm trong khối "RU" của data_na_ca.py (Siberia, Viễn Đông, 6 chủ thể Ural).
#   LƯU Ý: module này nạp SAU data_na_ca → KHÔNG được dùng khoá "RU" (sẽ ghi đè/xoá phần châu Á).
#   Vì vậy khoá khối là "RU_EU" (BLOCKS/COUNTRY_EN/REGION); KHÔNG có COUNTRIES["RU_EU"] — dấu quốc gia Nga
#   đã có ở data_na_ca.py (COUNTRIES["RU"]). Khi gộp, build cần ánh xạ RU_EU → RU.
# Mỗi dòng: slug|Tên hiển thị|Tên bản gốc|khuôn|icon|địa danh VI|địa danh EN

REGION = "EU"

COUNTRIES = {
    "UA": dict(name="UKRAINE", en="Ukraine", native="Україна", icon="onion_dome",
               lm_vi="Tu viện Hang động Kyiv Pechersk Lavra", lm_en="the Kyiv Pechersk Lavra"),
    "BY": dict(name="BELARUS", en="Belarus", native="Беларусь", icon="castle",
               lm_vi="Lâu đài Mir", lm_en="Mir Castle"),
}

COUNTRY_EN = {"UA": "UKRAINE", "BY": "BELARUS", "RU_EU": "RUSSIA"}

BLOCKS = {
"UA": """
kyiv-city|Kyiv|Київ|G|onion_dome|Tu viện Hang động Kyiv Pechersk Lavra|the Kyiv Pechersk Lavra
kyiv|Kyiv Oblast|Київська обл.|C|windmill|Bảo tàng kiến trúc dân gian Pereiaslav|the Pereiaslav open-air folk architecture museum
vinnytsia|Vinnytsia|Вінницька обл.|C|palace|Cung điện Potocki ở Tulchyn|the Potocki Palace in Tulchyn
volyn|Volyn|Волинська обл.|C|lake|Hồ Svitiaz|Lake Svitiaz
dnipropetrovsk|Dnipropetrovsk|Дніпропетровська обл.|C|river|Bờ kè sông Dnipro ở thành phố Dnipro|the Dnipro riverfront in Dnipro
donetsk|Donetsk|Донецька обл.|C|onion_dome|Tu viện Sviatohirsk trên vách phấn|the Sviatohirsk Lavra on the chalk cliffs
zhytomyr|Zhytomyr|Житомирська обл.|C|river|Vách đá granit sông Teteriv|the granite cliffs of the Teteriv River
zakarpattia|Zakarpattia|Закарпатська обл.|G|wooden_church|Nhà thờ gỗ vùng Carpathia|the wooden churches of the Carpathians
zaporizhzhia|Zaporizhzhia|Запорізька обл.|O|island|Đảo Khortytsia trên sông Dnipro|Khortytsia Island on the Dnipro
ivano-frankivsk|Ivano-Frankivsk|Івано-Франківська обл.|C|mountains|Núi Hoverla – dãy Carpathia|Mount Hoverla in the Carpathians
kirovohrad|Kirovohrad|Кіровоградська обл.|C|forest|Vườn thực vật Dendropark Kropyvnytskyi|the Kropyvnytskyi Dendropark
luhansk|Luhansk|Луганська обл.|C|horse|Trại ngựa Derkul|the Derkul Stud Farm
lviv|Lviv|Львівська обл.|G|old_town_spires|Phố cổ Lviv|the Old Town of Lviv
mykolaiv|Mykolaiv|Миколаївська обл.|G|ruins|Phế tích thành Hy Lạp cổ Olbia|the ancient Greek ruins of Olbia
odesa|Odesa|Одеська обл.|G|palace|Nhà hát Opera và Ballet Odesa|the Odesa Opera and Ballet Theatre
poltava|Poltava|Полтавська обл.|C|vase|Làng gốm Opishnia|the pottery village of Opishnia
rivne|Rivne|Рівненська обл.|C|forest|Đường hầm Tình yêu ở Klevan|the Tunnel of Love in Klevan
sumy|Sumy|Сумська обл.|C|forest|Vườn quốc gia Desna-Starohutskyi|the Desna-Starohutskyi National Park
ternopil|Ternopil|Тернопільська обл.|C|cave|Hang Optymistychna|Optymistychna Cave
kharkiv|Kharkiv|Харківська обл.|C|onion_dome|Nhà thờ Truyền Tin Kharkiv|the Annunciation Cathedral in Kharkiv
kherson|Kherson|Херсонська обл.|C|dunes|Đụn cát Oleshky|the Oleshky Sands
khmelnytskyi|Khmelnytskyi|Хмельницька обл.|G|castle|Pháo đài cổ Kamianets-Podilskyi|the Kamianets-Podilskyi Castle
cherkasy|Cherkasy|Черкаська обл.|C|waterfall|Công viên Sofiyivka ở Uman|Sofiyivka Park in Uman
chernivtsi|Chernivtsi|Чернівецька обл.|G|palace|Dinh thự Giám mục Bukovina và Dalmatia|the Residence of Bukovinian and Dalmatian Metropolitans
chernihiv|Chernihiv|Чернігівська обл.|C|church|Nhà thờ Biến Hình Chernihiv|the Transfiguration Cathedral in Chernihiv
crimea|Crimea|Крим|O|castle|Lâu đài Tổ Chim Én|the Swallow's Nest
sevastopol|Sevastopol|Севастополь|G|ruins|Phế tích thành cổ Chersonesus|the ancient ruins of Chersonesus
""",
"BY": """
minsk-city|Minsk|Мінск|C|cathedral|Nhà thờ Chính tòa Chúa Thánh Thần|the Cathedral of the Holy Spirit
minsk|Minsk Region|Мінская вобл.|G|palace|Quần thể lâu đài Nesvizh|the Nesvizh Castle complex
brest|Brest|Брэсцкая вобл.|G|forest|Rừng nguyên sinh Białowieża|the Białowieża Forest
vitebsk|Vitebsk|Віцебская вобл.|C|lake|Hồ Braslav|the Braslav Lakes
gomel|Gomel|Гомельская вобл.|C|palace|Cung điện Rumyantsev-Paskevich|the Rumyantsev-Paskevich Palace
grodno|Grodno|Гродзенская вобл.|G|castle|Lâu đài Mir|Mir Castle
mogilev|Mogilev|Магілёўская вобл.|C|clock_tower|Tòa thị chính Mogilev|the Mogilev Town Hall
""",
"RU_EU": """
moscow-city|Moscow|Москва|G|kremlin_tower|Điện Kremlin và Quảng trường Đỏ|the Kremlin and Red Square
moscow-oblast|Moscow Oblast|Московская обл.|G|onion_dome|Tu viện Chúa Ba Ngôi – Thánh Sergius|the Trinity Lavra of St. Sergius
belgorod|Belgorod|Белгородская обл.|C|forest|Khu bảo tồn Belogorye|the Belogorye Nature Reserve
bryansk|Bryansk|Брянская обл.|C|forest|Khu bảo tồn Rừng Bryansk|the Bryansky Les Nature Reserve
vladimir|Vladimir|Владимирская обл.|G|church|Nhà thờ Pokrov trên sông Nerl|the Church of the Intercession on the Nerl
voronezh|Voronezh|Воронежская обл.|C|cave|Tu viện hang Divnogorye|the cave monastery of Divnogorye
ivanovo|Ivanovo|Ивановская обл.|C|river|Thị trấn Plyos bên sông Volga|the Volga town of Plyos
kaluga|Kaluga|Калужская обл.|C|rocket|Bảo tàng Lịch sử Vũ trụ Tsiolkovsky|the Tsiolkovsky Museum of Cosmonautics
kostroma|Kostroma|Костромская обл.|C|onion_dome|Tu viện Ipatiev|the Ipatiev Monastery
kursk|Kursk|Курская обл.|C|church|Tu viện Korennaya Pustyn|the Korennaya Pustyn Monastery
lipetsk|Lipetsk|Липецкая обл.|C|onion_dome|Tu viện Zadonsk|the Zadonsk Monastery
oryol|Oryol|Орловская обл.|C|palace|Trang viên Spasskoye-Lutovinovo của Turgenev|Turgenev's Spasskoye-Lutovinovo estate
ryazan|Ryazan|Рязанская обл.|C|river|Làng Konstantinovo bên sông Oka|the village of Konstantinovo on the Oka
smolensk|Smolensk|Смоленская обл.|C|onion_dome|Nhà thờ Đức Mẹ Lên Trời Smolensk|the Dormition Cathedral of Smolensk
tambov|Tambov|Тамбовская обл.|C|palace|Dinh thự Aseev|the Aseev Mansion
tver|Tver|Тверская обл.|C|lake|Hồ Seliger|Lake Seliger
tula|Tula|Тульская обл.|C|castle|Điện Kremlin Tula|the Tula Kremlin
yaroslavl|Yaroslavl|Ярославская обл.|G|onion_dome|Trung tâm lịch sử Yaroslavl|the historic centre of Yaroslavl
saint-petersburg|Saint Petersburg|Санкт-Петербург|G|palace|Cung điện Mùa Đông – Bảo tàng Hermitage|the Winter Palace and the Hermitage
leningrad|Leningrad Oblast|Ленинградская обл.|C|castle|Lâu đài Vyborg|Vyborg Castle
karelia|Karelia|Карелия|G|wooden_church|Quần thể nhà thờ gỗ Kizhi Pogost|the wooden churches of Kizhi Pogost
komi|Komi|Коми|G|forest|Rừng nguyên sinh Komi|the Virgin Komi Forests
arkhangelsk|Arkhangelsk|Архангельская обл.|G|onion_dome|Tu viện Solovetsky|the Solovetsky Monastery
vologda|Vologda|Вологодская обл.|C|castle|Tu viện Kirillo-Belozersky|the Kirillo-Belozersky Monastery
kaliningrad|Kaliningrad|Калининградская обл.|G|dunes|Mũi đất Curonian|the Curonian Spit
murmansk|Murmansk|Мурманская обл.|C|aurora|Bắc cực quang ở Teriberka|the northern lights at Teriberka
novgorod|Novgorod|Новгородская обл.|G|onion_dome|Nhà thờ Thánh Sophia Veliky Novgorod|St. Sophia Cathedral in Veliky Novgorod
pskov|Pskov|Псковская обл.|C|castle|Điện Kremlin Pskov|the Pskov Krom
nenets|Nenets AO|Ненецкий АО|C|reindeer|Đàn tuần lộc trên lãnh nguyên Nenets|the reindeer herds of the Nenets tundra
adygea|Adygea|Адыгея|C|mountains|Cao nguyên Lago-Naki|the Lago-Naki Plateau
kalmykia|Kalmykia|Калмыкия|C|buddha|Chùa Vàng Elista|the Golden Abode of Buddha Shakyamuni in Elista
krasnodar|Krasnodar Krai|Краснодарский край|O|beach|Bờ biển Sochi|the Black Sea coast of Sochi
astrakhan|Astrakhan|Астраханская обл.|C|lotus|Cánh đồng sen châu thổ Volga|the lotus fields of the Volga Delta
volgograd|Volgograd|Волгоградская обл.|C|lake|Hồ muối Elton|Lake Elton
rostov|Rostov|Ростовская обл.|C|onion_dome|Nhà thờ Phục Sinh ở Starocherkassk|the Resurrection Cathedral in Starocherkassk
dagestan|Dagestan|Дагестан|G|citadel_gate|Thành cổ Naryn-Kala ở Derbent|the Naryn-Kala Citadel in Derbent
ingushetia|Ingushetia|Ингушетия|C|mudbrick_towers|Quần thể tháp đá Vovnushki|the Vovnushki tower complex
kabardino-balkaria|Kabardino-Balkaria|Кабардино-Балкария|C|peak_flag|Núi Elbrus|Mount Elbrus
karachay-cherkessia|Karachay-Cherkessia|Карачаево-Черкесия|C|mountains|Thung lũng núi Dombay|the Dombay mountain valley
north-ossetia|North Ossetia|Северная Осетия|C|waterfall|Thác Midagrabin|the Midagrabin Waterfalls
chechnya|Chechnya|Чечня|C|mosque|Thánh đường Trái tim Chechnya ở Grozny|the Heart of Chechnya Mosque in Grozny
stavropol|Stavropol|Ставропольский край|C|onsen|Suối khoáng Kislovodsk|the mineral springs of Kislovodsk
bashkortostan|Bashkortostan|Башкортостан|C|waterfall|Thác Gadelsha|the Gadelsha Waterfall
mari-el|Mari El|Марий Эл|C|gabled_houses|Bờ kè Bruges ở Yoshkar-Ola|the Bruges Embankment in Yoshkar-Ola
mordovia|Mordovia|Мордовия|C|forest|Vườn quốc gia Smolny|Smolny National Park
tatarstan|Tatarstan|Татарстан|G|mosque|Điện Kremlin Kazan và Thánh đường Kul Sharif|the Kazan Kremlin and Kul Sharif Mosque
udmurtia|Udmurtia|Удмуртия|C|colonial_house|Nhà-bảo tàng Tchaikovsky ở Votkinsk|the Tchaikovsky House-Museum in Votkinsk
chuvashia|Chuvashia|Чувашия|C|statue|Tượng Mẹ Che Chở bên sông Volga ở Cheboksary|the Mother Patroness statue above the Volga in Cheboksary
perm|Perm Krai|Пермский край|C|cave|Hang băng Kungur|the Kungur Ice Cave
kirov|Kirov|Кировская обл.|C|onion_dome|Tu viện Trifonov|the Trifonov Monastery
nizhny-novgorod|Nizhny Novgorod|Нижегородская обл.|C|cable_car|Cáp treo vượt sông Volga|the cable car across the Volga
orenburg|Orenburg|Оренбургская обл.|C|lake|Hồ muối Sol-Iletsk|the salt lakes of Sol-Iletsk
penza|Penza|Пензенская обл.|C|palace|Trang viên Tarkhany của Lermontov|Lermontov's Tarkhany estate
samara|Samara|Самарская обл.|C|mountains|Núi Zhiguli bên khúc uốn Samara|the Zhiguli Mountains at the Samara Bend
saratov|Saratov|Саратовская обл.|C|pine_hills|Vườn quốc gia Khvalynsky|Khvalynsky National Park
ulyanovsk|Ulyanovsk|Ульяновская обл.|C|river|Đồi Venets nhìn ra sông Volga|the Venets hill above the Volga
""",
}
