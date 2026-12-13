# Stampa — Tây Phi (+ Mauritania thuộc Bắc Phi): MR, SN, GM, GW, GN, SL, LR, CI, ML, BF, GH, TG, BJ, NE, NG, CV.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Trung lập: chỉ địa danh du lịch / thiên nhiên / kiến trúc / văn hoá.

REGION = {"MR": "AFN", "SN": "AFW", "GM": "AFW", "GW": "AFW", "GN": "AFW", "SL": "AFW", "LR": "AFW", "CI": "AFW",
          "ML": "AFW", "BF": "AFW", "GH": "AFW", "TG": "AFW", "BJ": "AFW", "NE": "AFW", "NG": "AFW", "CV": "AFW"}

COUNTRIES = {
    "MR": dict(name="MAURITANIA", en="Mauritania", native="موريتانيا", icon="minaret",
               lm_vi="Tháp minaret cổ Chinguetti", lm_en="the old minaret of Chinguetti"),
    "SN": dict(name="SENEGAL", en="Senegal", native="", icon="lighthouse",
               lm_vi="Hải đăng Mamelles ở Dakar", lm_en="the Mamelles Lighthouse in Dakar"),
    "GM": dict(name="GAMBIA", en="The Gambia", native="", icon="river",
               lm_vi="Sông Gambia", lm_en="the Gambia River"),
    "GW": dict(name="GUINEA-BISSAU", en="Guinea-Bissau", native="", icon="island",
               lm_vi="Quần đảo Bijagós", lm_en="the Bijagós Archipelago"),
    "GN": dict(name="GUINEA", en="Guinea", native="", icon="mountains",
               lm_vi="Cao nguyên Fouta Djallon", lm_en="the Fouta Djallon highlands"),
    "SL": dict(name="SIERRA LEONE", en="Sierra Leone", native="", icon="beach",
               lm_vi="Bãi biển bán đảo Freetown", lm_en="the beaches of the Freetown Peninsula"),
    "LR": dict(name="LIBERIA", en="Liberia", native="", icon="forest",
               lm_vi="Vườn quốc gia Sapo", lm_en="Sapo National Park"),
    "CI": dict(name="IVORY COAST", en="Côte d'Ivoire", native="", icon="basilica_dome",
               lm_vi="Vương cung thánh đường Đức Bà Hoà Bình ở Yamoussoukro", lm_en="the Basilica of Our Lady of Peace in Yamoussoukro"),
    "ML": dict(name="MALI", en="Mali", native="", icon="mud_mosque",
               lm_vi="Đại thánh đường Djenné", lm_en="the Great Mosque of Djenné"),
    "BF": dict(name="BURKINA FASO", en="Burkina Faso", native="", icon="mud_mosque",
               lm_vi="Đại thánh đường Bobo-Dioulasso", lm_en="the Grand Mosque of Bobo-Dioulasso"),
    "GH": dict(name="GHANA", en="Ghana", native="", icon="forest",
               lm_vi="Cầu treo tán rừng Kakum", lm_en="the Kakum canopy walkway"),
    "TG": dict(name="TOGO", en="Togo", native="", icon="mudbrick_towers",
               lm_vi="Nhà tháp đất Koutammakou", lm_en="the mud tower-houses of Koutammakou"),
    "BJ": dict(name="BENIN", en="Benin", native="", icon="stilt_house",
               lm_vi="Làng nhà sàn Ganvié", lm_en="the stilt village of Ganvié"),
    "NE": dict(name="NIGER", en="Niger", native="", icon="mud_mosque",
               lm_vi="Đại thánh đường Agadez", lm_en="the Grand Mosque of Agadez"),
    "NG": dict(name="NIGERIA", en="Nigeria", native="", icon="mountains",
               lm_vi="Núi đá Zuma", lm_en="Zuma Rock"),
    "CV": dict(name="CAPE VERDE", en="Cabo Verde", native="", icon="volcano_smoke",
               lm_vi="Núi lửa Pico do Fogo", lm_en="the Pico do Fogo volcano"),
}

COUNTRY_EN = {"MR": "MAURITANIA", "SN": "SENEGAL", "GM": "GAMBIA", "GW": "GUINEA-BISSAU", "GN": "GUINEA",
              "SL": "SIERRA LEONE", "LR": "LIBERIA", "CI": "IVORY COAST", "ML": "MALI", "BF": "BURKINA FASO",
              "GH": "GHANA", "TG": "TOGO", "BJ": "BENIN", "NE": "NIGER", "NG": "NIGERIA", "CV": "CAPE VERDE"}

BLOCKS = {
# Mauritania — 15 vùng (wilaya), Nouakchott chia 3 vùng từ 2014
"MR": """
adrar|Adrar|أدرار|G|minaret|Phố cổ và tháp minaret Chinguetti|the old ksar and minaret of Chinguetti
assaba|Assaba|العصابة|C|mountains|Vách cao nguyên Assaba quanh Kiffa|the Assaba escarpment around Kiffa
brakna|Brakna|البراكنة|C|river|Sông Senegal ở Boghé|the Senegal River at Boghé
dakhlet-nouadhibou|Dakhlet Nouadhibou|داخلة نواذيبو|O|boat|Thuyền buồm ngư dân Imraguen ở Banc d'Arguin|the Imraguen sailboats of Banc d'Arguin
gorgol|Gorgol|كوركول|C|lake|Hồ Foum Gleïta|Lake Foum Gleïta
guidimaka|Guidimaka|كيدي ماغا|C|baobab|Đồi bao báp quanh Sélibaby|the baobab hills around Sélibaby
hodh-ech-chargui|Hodh Ech Chargui|الحوض الشرقي|G|mud_mosque|Phố cổ Oualata|the ancient ksar of Oualata
hodh-el-gharbi|Hodh El Gharbi|الحوض الغربي|C|acacia|Thảo nguyên Sahel quanh Ayoun el-Atrouss|the Sahel savanna around Ayoun el-Atrouss
inchiri|Inchiri|إينشيري|C|dunes|Cồn cát Azefal|the Azefal dunes
nouakchott-nord|Nouakchott-Nord|نواكشوط الشمالية|C|camel|Đàn lạc đà ven Nouakchott|the camel herds on the edge of Nouakchott
nouakchott-ouest|Nouakchott-Ouest|نواكشوط الغربية|O|beach|Bãi biển ngư dân Nouakchott|the fishermen's beach of Nouakchott
nouakchott-sud|Nouakchott-Sud|نواكشوط الجنوبية|C|mosque|Thánh đường lớn Nouakchott|the great mosques of Nouakchott
tagant|Tagant|تكانت|C|oasis|Ốc đảo chà là Tidjikja|the date-palm oasis of Tidjikja
tiris-zemmour|Tiris Zemmour|تيرس زمور|R|train|Đoàn tàu quặng sắt Zouérat|the Zouérat iron ore train
trarza|Trarza|الترارزة|O|flamingo|Vườn quốc gia Diawling|Diawling National Park
""",
# Senegal — 14 vùng
"SN": """
dakar|Dakar||C|lighthouse|Hải đăng Mamelles|the Mamelles Lighthouse
diourbel|Diourbel||G|minaret|Đại thánh đường Touba|the Great Mosque of Touba
fatick|Fatick||O|island|Đồng bằng châu thổ Saloum|the Saloum Delta
kaffrine|Kaffrine||C|baobab|Cây bao báp trên đồng lạc Kaffrine|the baobabs of the Kaffrine groundnut fields
kaolack|Kaolack||C|mosque|Thánh đường Médina Baye|the Médina Baye Mosque
kedougou|Kédougou||C|waterfall|Thác Dindéfélo|the Dindéfélo Falls
kolda|Kolda||C|forest|Rừng thượng Casamance quanh Kolda|the Upper Casamance forests around Kolda
louga|Louga||C|dunes|Sa mạc Lompoul|the Lompoul Desert
matam|Matam||C|river|Sông Senegal ở Matam|the Senegal River at Matam
saint-louis|Saint-Louis||G|colonial_house|Đảo phố cổ Saint-Louis|the historic island of Saint-Louis
sedhiou|Sédhiou||C|boat|Thuyền độc mộc trên sông Casamance|the pirogues of the Casamance River
tambacounda|Tambacounda||G|lion|Vườn quốc gia Niokolo-Koba|Niokolo-Koba National Park
thies|Thiès||C|giraffe|Khu bảo tồn Bandia|the Bandia Reserve
ziguinchor|Ziguinchor||O|beach|Bãi biển Cap Skirring|the beach at Cap Skirring
""",
# Gambia — 5 vùng (division) + 2 thành phố: Banjul (ISO GM-B) và Kanifing (đô thị, chưa có mã ISO riêng)
"GM": """
banjul|Banjul||C|colonial_house|Phố cổ thuộc địa Banjul|the colonial old town of Banjul
kanifing|Kanifing||O|beach|Bãi biển Kololi|Kololi Beach
western|Western||C|forest|Khu bảo tồn thiên nhiên Abuko|the Abuko Nature Reserve
north-bank|North Bank||G|fort|Pháo đài Bullen ở Barra|Fort Bullen at Barra
lower-river|Lower River||C|boat|Bến sông Tendaba bên Vườn quốc gia Kiang West|the Tendaba riverside by Kiang West National Park
central-river|Central River||G|standing_stones|Vòng đá cổ Wassu|the Wassu stone circles
upper-river|Upper River||C|river|Sông Gambia ở Basse Santa Su|the Gambia River at Basse Santa Su
""",
# Guinea-Bissau — 8 vùng + khu tự trị Bissau
"GW": """
bissau|Bissau||C|colonial_house|Phố cổ Bissau Velho|the old quarter of Bissau Velho
bafata|Bafatá||C|rice_field|Ruộng lúa thung lũng sông Geba|the rice fields of the Geba valley
biombo|Biombo||C|boat|Rừng ngập mặn và thuyền ở Quinhamel|the mangroves and canoes of Quinhamel
bolama|Bolama||O|sea_turtle|Rùa biển đảo Poilão, quần đảo Bijagós|the sea turtles of Poilão in the Bijagós
cacheu|Cacheu||O|beach|Bãi biển Varela|Varela Beach
gabu|Gabú||C|acacia|Thảo nguyên đồi Boé|the savanna hills of Boé
oio|Oio||C|river|Sông Farim|the Farim River
quinara|Quinara||C|lake|Vườn tự nhiên hồ Cufada|the Cufada Lagoons Natural Park
tombali|Tombali||C|forest|Rừng quốc gia Cantanhez|the Cantanhez Forest National Park
""",
# Guinea — 7 vùng + Conakry
"GN": """
conakry|Conakry||O|island|Quần đảo Los|the Îles de Los
boke|Boké||C|boat|Rừng ngập mặn sông Rio Nunez|the mangroves of the Rio Nunez
faranah|Faranah||C|river|Thượng nguồn sông Niger|the headwaters of the Niger River
kankan|Kankan||C|mosque|Đại thánh đường Kankan|the Grand Mosque of Kankan
kindia|Kindia||C|waterfall|Thác Voile de la Mariée|the Bridal Veil Falls
labe|Labé||C|mountains|Cao nguyên Fouta Djallon|the Fouta Djallon highlands
mamou|Mamou||C|pine_hills|Đồi thông Dalaba|the pine hills of Dalaba
nzerekore|Nzérékoré||G|forest|Khu bảo tồn núi Nimba|the Mount Nimba Nature Reserve
""",
# Sierra Leone — 4 tỉnh + Western Area (theo ISO 3166-2:SL)
"SL": """
western-area|Western Area||O|beach|Bãi biển River No. 2|River No. 2 Beach
northern|Northern||C|mountains|Núi Bintumani|Mount Bintumani
north-western|North Western||C|river|Sông Great Scarcies|the Great Scarcies River
southern|Southern||O|island|Quần đảo Turtle|the Turtle Islands
eastern|Eastern||C|forest|Vườn quốc gia rừng mưa Gola|Gola Rainforest National Park
""",
# Liberia — 15 hạt
"LR": """
bomi|Bomi||C|lake|Hồ Xanh ở Tubmanburg|the Blue Lake at Tubmanburg
bong|Bong||C|waterfall|Thác Kpatawee|the Kpatawee Falls
gbarpolu|Gbarpolu||C|forest|Vườn quốc gia rừng Gola|Gola Forest National Park
grand-bassa|Grand Bassa||O|beach|Bờ biển Buchanan|the coast at Buchanan
grand-cape-mount|Grand Cape Mount||O|lake|Hồ Piso|Lake Piso
grand-gedeh|Grand Gedeh||C|elephant|Voi rừng Vườn quốc gia Grebo-Krahn|the forest elephants of Grebo-Krahn National Park
grand-kru|Grand Kru||O|boat|Thuyền độc mộc ngư dân Kru|the canoes of the Kru fishermen
lofa|Lofa||C|mountains|Núi Wuteve|Mount Wuteve
margibi|Margibi||O|beach|Bãi biển Marshall|the beach at Marshall
maryland|Maryland||R|cape_marker|Mũi Palmas|Cape Palmas
montserrado|Montserrado||C|lighthouse|Hải đăng mũi Mesurado|the Cape Mesurado lighthouse
nimba|Nimba||C|pine_hills|Dãy núi Nimba phía đông|the East Nimba mountains
river-cess|River Cess||C|river|Sông Cestos|the Cestos River
river-gee|River Gee||C|river|Sông Cavalla|the Cavalla River
sinoe|Sinoe||G|forest|Vườn quốc gia Sapo|Sapo National Park
""",
# Côte d'Ivoire — 12 district + 2 district tự trị (Abidjan, Yamoussoukro)
"CI": """
abidjan|Abidjan||C|skyline|Khu Plateau bên đầm phá Ebrié|the Plateau skyline on the Ébrié Lagoon
yamoussoukro|Yamoussoukro||G|basilica_dome|Vương cung thánh đường Đức Bà Hoà Bình|the Basilica of Our Lady of Peace
bas-sassandra|Bas-Sassandra||G|forest|Vườn quốc gia Taï|Taï National Park
comoe|Comoé||G|colonial_house|Phố cổ Grand-Bassam|the historic town of Grand-Bassam
denguele|Denguélé||G|mud_mosque|Thánh đường đất Samatiguila|the mud mosque of Samatiguila
goh-djiboua|Gôh-Djiboua||C|coffee|Đồn điền cà phê và ca cao quanh Gagnoa|the coffee and cocoa farms around Gagnoa
lacs|Lacs||C|lake|Hồ Kossou|Lake Kossou
lagunes|Lagunes||O|boat|Đầm phá Grand-Lahou|the Grand-Lahou Lagoon
montagnes|Montagnes||C|waterfall|Thác Man|the Man waterfall
sassandra-marahoue|Sassandra-Marahoué||C|river|Vườn quốc gia Marahoué bên sông Bandama Đỏ|Marahoué National Park on the Red Bandama
savanes|Savanes||G|mud_mosque|Thánh đường đất Kong|the mud mosque of Kong
vallee-du-bandama|Vallée du Bandama||C|vase|Làng gốm Katiola|the pottery village of Katiola
woroba|Woroba||C|mountains|Vườn quốc gia núi Sangbé|Mont Sangbé National Park
zanzan|Zanzan||G|elephant|Vườn quốc gia Comoé|Comoé National Park
""",
# Mali — 10 vùng theo ISO 3166-2:ML + quận thủ đô Bamako (chưa theo cải cách 19 vùng năm 2023)
"ML": """
bamako|Bamako||C|river|Sông Niger ở Bamako|the Niger River at Bamako
kayes|Kayes||C|waterfall|Thác Gouina|the Gouina Falls
koulikoro|Koulikoro||C|acacia|Vườn quốc gia Boucle du Baoulé|Boucle du Baoulé National Park
sikasso|Sikasso||C|cave|Hang Missirikoro|the Missirikoro cave
segou|Ségou||C|vase|Làng gốm Kalabougou bên sông Niger|the pottery village of Kalabougou on the Niger
mopti|Mopti||G|mud_mosque|Đại thánh đường Djenné|the Great Mosque of Djenné
tombouctou|Tombouctou||G|mud_mosque|Thánh đường Djinguereber|the Djinguereber Mosque
gao|Gao||C|dunes|Cồn hồng Koïma bên sông Niger|the pink Koïma dune on the Niger
kidal|Kidal||C|mountains|Khối núi Adrar des Ifoghas|the Adrar des Ifoghas massif
menaka|Ménaka||C|acacia|Thảo nguyên Sahel quanh Ménaka|the Sahel savanna around Ménaka
taoudenit|Taoudénit||C|camel|Đoàn lạc đà chở muối mỏ Taoudenni|the salt caravans of Taoudenni
""",
# Burkina Faso — 13 vùng theo ISO 3166-2:BF
"BF": """
boucle-du-mouhoun|Boucle du Mouhoun||C|river|Sông Mouhoun (Volta Đen)|the Mouhoun (Black Volta) River
cascades|Cascades||C|waterfall|Thác Karfiguéla|the Karfiguéla Falls
centre|Centre||C|cathedral|Nhà thờ chính toà Ouagadougou|Ouagadougou Cathedral
centre-est|Centre-Est||C|lake|Hồ Bagré|Lake Bagré
centre-nord|Centre-Nord||C|lake|Hồ Bam|Lake Bam
centre-ouest|Centre-Ouest||C|lake|Ao cá sấu linh thiêng Sabou|the sacred crocodile pond of Sabou
centre-sud|Centre-Sud||C|elephant|Khu bảo tồn Nazinga|the Nazinga Game Ranch
est|Est||G|lion|Vườn quốc gia Arly thuộc quần thể W-Arly-Pendjari|Arly National Park in the W-Arly-Pendjari complex
hauts-bassins|Hauts-Bassins||G|mud_mosque|Đại thánh đường Bobo-Dioulasso|the Grand Mosque of Bobo-Dioulasso
nord|Nord||C|baobab|Cây bao báp xứ Yatenga quanh Ouahigouya|the baobabs of Yatenga around Ouahigouya
plateau-central|Plateau-Central||C|statue|Công viên tượng đá granite Laongo|the Laongo granite sculpture park
sahel|Sahel||C|dunes|Cồn cát Oursi|the Oursi dunes
sud-ouest|Sud-Ouest||G|fort|Phế tích tường đá Loropéni|the stone ruins of Loropéni
""",
# Ghana — 16 vùng
"GH": """
ahafo|Ahafo||C|forest|Rừng mưa Ahafo|the rainforests of Ahafo
ashanti|Ashanti||O|lake|Hồ Bosumtwi|Lake Bosumtwi
bono|Bono||C|lake|Hồ Bui|Lake Bui
bono-east|Bono East||C|waterfall|Thác Kintampo|the Kintampo Waterfalls
central|Central||C|forest|Cầu treo tán rừng Kakum|the Kakum canopy walkway
eastern|Eastern||C|waterfall|Thác Boti|the Boti Falls
greater-accra|Greater Accra||C|lighthouse|Hải đăng Jamestown|the Jamestown Lighthouse
north-east|North East||C|mountains|Vách núi Gambaga|the Gambaga Escarpment
northern|Northern||C|mosque|Thánh đường trung tâm Tamale|the Tamale Central Mosque
oti|Oti||C|boat|Thuyền trên hồ Volta ở Krachi|the boats of Lake Volta at Krachi
savannah|Savannah||G|mud_mosque|Thánh đường Larabanga|the Larabanga Mosque
upper-east|Upper East||C|mountains|Đồi đá Tongo|the Tongo Hills
upper-west|Upper West||C|river|Sông Volta Đen ở Wechiau|the Black Volta at Wechiau
volta|Volta||C|mountains|Núi Afadjato|Mount Afadjato
western|Western||O|stilt_house|Làng nhà sàn Nzulezo|the stilt village of Nzulezo
western-north|Western North||C|elephant|Vườn quốc gia Bia|Bia National Park
""",
# Togo — 5 vùng
"TG": """
maritime|Maritime||O|lake|Hồ Togo|Lake Togo
plateaux|Plateaux||C|mountains|Núi Agou|Mount Agou
centrale|Centrale||C|forest|Vườn quốc gia Fazao-Malfakassa|Fazao-Malfakassa National Park
kara|Kara||G|mudbrick_towers|Nhà tháp đất Koutammakou|the mud tower-houses of Koutammakou
savanes|Savanes||C|cave|Hang Nok|the Nok Caves
""",
# Benin — 12 département
"BJ": """
alibori|Alibori||G|elephant|Vườn quốc gia W|W National Park
atacora|Atacora||G|lion|Vườn quốc gia Pendjari|Pendjari National Park
atlantique|Atlantique||O|stilt_house|Làng nhà sàn Ganvié|the stilt village of Ganvié
borgou|Borgou||C|acacia|Thảo nguyên quanh Parakou|the savanna around Parakou
collines|Collines||C|cave|Hang Đức Mẹ Arigbo ở Dassa-Zoumé|the Arigbo grotto at Dassa-Zoumé
couffo|Couffo||C|lake|Hồ Ahémé|Lake Ahémé
donga|Donga||C|mountains|Làng đồi Taneka|the hill villages of Taneka
littoral|Littoral||O|beach|Bãi biển Fidjrossè|Fidjrossè Beach
mono|Mono||O|river|Cửa sông Bouche du Roy|the Bouche du Roy estuary
oueme|Ouémé||G|mosque|Đại thánh đường Porto-Novo|the Great Mosque of Porto-Novo
plateau|Plateau||C|citadel_gate|Cổng thành cổ Akaba Idena ở Kétou|the Akaba Idena gate of Kétou
zou|Zou||G|citadel_gate|Cung điện hoàng gia Abomey|the Royal Palaces of Abomey
""",
# Niger — 7 vùng + Niamey
"NE": """
agadez|Agadez||G|mud_mosque|Đại thánh đường Agadez|the Grand Mosque of Agadez
diffa|Diffa||O|lake|Hồ Chad|Lake Chad
dosso|Dosso||C|acacia|Thung lũng Dallol Bosso|the Dallol Bosso valley
maradi|Maradi||C|forest|Rừng Baban Rafi|the Baban Rafi forest
tahoua|Tahoua||C|lake|Hồ Tabalak|Lake Tabalak
tillaberi|Tillabéri||C|giraffe|Hươu cao cổ Tây Phi ở Kouré|the West African giraffes of Kouré
zinder|Zinder||G|fort|Thành cổ Birni Zinder|the old Birni quarter of Zinder
niamey|Niamey||C|river|Sông Niger ở Niamey|the Niger River at Niamey
""",
# Nigeria — 36 bang + Lãnh thổ Thủ đô Liên bang
"NG": """
abia|Abia||C|river|Sông Xanh Azumini|the Azumini Blue River
adamawa|Adamawa||G|mountains|Cảnh quan văn hoá Sukur|the Sukur Cultural Landscape
akwa-ibom|Akwa Ibom||O|beach|Bãi biển Ibeno|Ibeno Beach
anambra|Anambra||C|cave|Hang Ogbunike|the Ogbunike Caves
bauchi|Bauchi||C|elephant|Khu bảo tồn Yankari|the Yankari Game Reserve
bayelsa|Bayelsa||C|lake|Hồ Oxbow ở Yenagoa|Oxbow Lake at Yenagoa
benue|Benue||C|railway_bridge|Cầu đường sắt Makurdi qua sông Benue|the Makurdi railway bridge over the Benue
borno|Borno||O|lake|Bờ hồ Chad|the shores of Lake Chad
cross-river|Cross River||C|cable_car|Cáp treo núi Obudu|the Obudu Mountain cable car
delta|Delta||C|boat|Thuyền trên lạch đồng bằng sông Niger|the boats of the Niger Delta creeks
ebonyi|Ebonyi||C|rice_field|Ruộng lúa Abakaliki|the rice fields of Abakaliki
edo|Edo||C|forest|Vườn quốc gia Okomu|Okomu National Park
ekiti|Ekiti||C|onsen|Suối nước ấm Ikogosi|the Ikogosi warm springs
enugu|Enugu||C|waterfall|Thác Awhum|the Awhum Waterfall
gombe|Gombe||C|lake|Hồ đập Dadin Kowa|the Dadin Kowa reservoir
imo|Imo||C|lake|Hồ Oguta|Oguta Lake
jigawa|Jigawa||C|river|Vùng đất ngập nước Hadejia-Nguru|the Hadejia-Nguru wetlands
kaduna|Kaduna||C|castle|Lâu đài Kajuru|Kajuru Castle
kano|Kano||G|citadel_gate|Cổng thành cổ Kano|the old city gates of Kano
katsina|Katsina||G|minaret|Tháp minaret Gobarau|the Gobarau Minaret
kebbi|Kebbi||C|river|Lễ hội đánh cá Argungu|the Argungu fishing festival
kogi|Kogi||C|river|Hợp lưu sông Niger và Benue ở Lokoja|the Niger–Benue confluence at Lokoja
kwara|Kwara||C|waterfall|Thác Owu|the Owu Falls
lagos|Lagos||C|cable_bridge|Cầu dây văng Lekki-Ikoyi|the Lekki-Ikoyi Link Bridge
nasarawa|Nasarawa||C|waterfall|Thác Farin Ruwa|the Farin Ruwa Falls
niger|Niger||C|mountains|Núi đá Zuma|Zuma Rock
ogun|Ogun||C|rock_fortress|Núi đá Olumo ở Abeokuta|Olumo Rock in Abeokuta
ondo|Ondo||C|mountains|Đồi Idanre|the Idanre Hills
osun|Osun||G|forest|Rừng thiêng Osun-Osogbo|the Osun-Osogbo Sacred Grove
oyo|Oyo||C|acacia|Vườn quốc gia Old Oyo|Old Oyo National Park
plateau|Plateau||C|mountains|Khối đá chồng Riyom trên cao nguyên Jos|the Riyom rock formations on the Jos Plateau
rivers|Rivers||O|beach|Bãi biển đảo Bonny|the beach on Bonny Island
sokoto|Sokoto||C|mosque|Thánh đường Sultan Bello|the Sultan Bello Mosque
taraba|Taraba||C|tea_hills|Đồi chè cao nguyên Mambilla|the tea hills of the Mambilla Plateau
yobe|Yobe||C|dunes|Cồn cát Sahel ở Yusufari|the Sahel dunes of Yusufari
zamfara|Zamfara||C|mountains|Đồi đá Kwatarkwashi|the Kwatarkwashi rock hills
fct|Federal Capital Territory||G|mosque|Thánh đường quốc gia Abuja|the Abuja National Mosque
""",
# Cabo Verde — 9 đảo có người ở (ISO 3166-2:CV dùng 22 đô thị; ở đây chọn cấp đảo)
"CV": """
santo-antao|Santo Antão||C|mountains|Thung lũng Paul|the Paul Valley
sao-vicente|São Vicente||O|boat|Vịnh Porto Grande ở Mindelo|Porto Grande Bay in Mindelo
sao-nicolau|São Nicolau||C|dragon_tree|Cây máu rồng ở Ribeira Brava|the dragon trees of Ribeira Brava
sal|Sal||O|beach|Bãi biển Santa Maria|Santa Maria Beach
boa-vista|Boa Vista||C|dunes|Sa mạc Viana|the Viana Desert
maio|Maio||O|sea_turtle|Rùa biển làm tổ trên bãi Maio|the nesting sea turtles of Maio
santiago|Santiago||G|fort|Pháo đài Real de São Filipe ở Cidade Velha|Fort Real de São Filipe at Cidade Velha
fogo|Fogo||C|volcano_smoke|Núi lửa Pico do Fogo|the Pico do Fogo volcano
brava|Brava||O|island|Đảo hoa Brava|Brava, the island of flowers
""",
}
