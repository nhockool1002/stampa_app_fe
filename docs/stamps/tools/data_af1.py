# Stampa — Bắc Phi: EG (trừ Bắc/Nam Sinai — đã có ở EG_SINAI trong data_extra.py), MA, DZ, TN, LY, EH.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Trung lập: chỉ địa danh du lịch / thiên nhiên / kiến trúc / khảo cổ.

REGION = {"EG": "AFN", "MA": "AFN", "DZ": "AFN", "TN": "AFN", "LY": "AFN", "EH": "AFN"}

COUNTRIES = {
    "EG": dict(name="EGYPT", en="Egypt", native="مصر", icon="pyramids",
               lm_vi="Kim tự tháp Giza", lm_en="the Pyramids of Giza"),
    "MA": dict(name="MOROCCO", en="Morocco", native="المغرب", icon="horseshoe_gate",
               lm_vi="Cổng Bab Bou Jeloud ở Fès", lm_en="the Bab Bou Jeloud gate in Fez"),
    "DZ": dict(name="ALGERIA", en="Algeria", native="الجزائر", icon="ruins",
               lm_vi="Phế tích La Mã Timgad", lm_en="the Roman ruins of Timgad"),
    "TN": dict(name="TUNISIA", en="Tunisia", native="تونس", icon="colosseum",
               lm_vi="Đấu trường La Mã El Jem", lm_en="the Amphitheatre of El Jem"),
    "LY": dict(name="LIBYA", en="Libya", native="ليبيا", icon="arch_gate",
               lm_vi="Phế tích Leptis Magna", lm_en="the ruins of Leptis Magna"),
    "EH": dict(name="WESTERN SAHARA", en="Western Sahara", native="الصحراء الغربية", icon="dunes",
               lm_vi="Đồi cát Sahara bên bờ Đại Tây Dương", lm_en="the Saharan dunes on the Atlantic coast"),
}

COUNTRY_EN = {"EG": "EGYPT", "MA": "MOROCCO", "DZ": "ALGERIA", "TN": "TUNISIA", "LY": "LIBYA", "EH": "WESTERN SAHARA"}

BLOCKS = {
# Ai Cập — 25 tỉnh (27 trừ Bắc Sinai, Nam Sinai)
"EG": """
cairo|Cairo|القاهرة|G|ottoman_mosque|Thành cổ Saladin và thánh đường Muhammad Ali|the Citadel of Saladin and the Muhammad Ali Mosque
giza|Giza|الجيزة|G|sphinx|Kim tự tháp Giza và tượng Nhân sư|the Pyramids and Sphinx of Giza
alexandria|Alexandria|الإسكندرية|O|fort|Pháo đài Qaitbay bên cảng Đông|the Citadel of Qaitbay on the Eastern Harbour
qalyubia|Qalyubia|القليوبية|C|stone_bridge|Đập Delta Al-Qanater al-Khayriya trên sông Nile|the Delta Barrage at Al-Qanater al-Khayriya
sharqia|Sharqia|الشرقية|G|ruins|Phế tích thành cổ Tanis|the ruins of ancient Tanis
dakahlia|Dakahlia|الدقهلية|C|river|Bờ sông Nile ở Mansoura|the Nile corniche in Mansoura
gharbia|Gharbia|الغربية|C|mosque|Thánh đường Sayyid al-Badawi ở Tanta|the Sayyid al-Badawi Mosque in Tanta
monufia|Monufia|المنوفية|C|rice_field|Đồng ruộng châu thổ sông Nile|the farmlands of the Nile Delta
kafr-el-sheikh|Kafr El Sheikh|كفر الشيخ|O|lake|Hồ Burullus|Lake Burullus
beheira|Beheira|البحيرة|G|church|Các tu viện cổ Wadi El Natrun|the ancient monasteries of Wadi El Natrun
damietta|Damietta|دمياط|O|beach|Mũi Ras El Bar nơi sông Nile đổ ra biển|Ras El Bar where the Nile meets the sea
port-said|Port Said|بورسعيد|R|lighthouse|Hải đăng Port Said|the Port Said Lighthouse
ismailia|Ismailia|الإسماعيلية|O|lake|Hồ Timsah|Lake Timsah
suez|Suez|السويس|O|boat|Tàu biển qua kênh đào Suez|ships passing through the Suez Canal
faiyum|Faiyum|الفيوم|C|waterfall|Thác Wadi El Rayan|the Wadi El Rayan waterfalls
beni-suef|Beni Suef|بني سويف|G|pyramids|Kim tự tháp Meidum|the Meidum Pyramid
minya|Minya|المنيا|G|cliffs|Lăng mộ đá Beni Hasan|the rock-cut tombs of Beni Hasan
asyut|Asyut|أسيوط|G|church|Tu viện Al-Muharraq|the Al-Muharraq Monastery
sohag|Sohag|سوهاج|G|ruins|Đền Seti I ở Abydos|the Temple of Seti I at Abydos
qena|Qena|قنا|G|ruins|Đền Hathor ở Dendera|the Temple of Hathor at Dendera
luxor|Luxor|الأقصر|G|obelisk|Đền Karnak|the Karnak Temple
aswan|Aswan|أسوان|G|statue|Đền Abu Simbel|the temples of Abu Simbel
red-sea|Red Sea|البحر الأحمر|O|beach|Rạn san hô Biển Đỏ ở Hurghada|the Red Sea coral reefs of Hurghada
new-valley|New Valley|الوادي الجديد|C|dunes|Sa mạc Trắng ở Farafra|the White Desert of Farafra
matrouh|Matrouh|مطروح|C|oasis|Ốc đảo Siwa|the Siwa Oasis
""",

# Maroc — 12 vùng
"MA": """
tanger-tetouan-al-hoceima|Tanger-Tétouan-Al Hoceïma|طنجة تطوان الحسيمة|C|cave|Hang Hercules ở Tanger|the Caves of Hercules near Tangier
oriental|Oriental|الشرق|C|oasis|Ốc đảo Figuig|the Figuig Oasis
fes-meknes|Fès-Meknès|فاس مكناس|G|horseshoe_gate|Cổng Bab Bou Jeloud và phố cổ Fès|the Bab Bou Jeloud gate and the medina of Fez
rabat-sale-kenitra|Rabat-Salé-Kénitra|الرباط سلا القنيطرة|G|fort|Kasbah des Oudaïas ở Rabat|the Kasbah of the Udayas in Rabat
beni-mellal-khenifra|Béni Mellal-Khénifra|بني ملال خنيفرة|C|waterfall|Thác Ouzoud|the Ouzoud Falls
casablanca-settat|Casablanca-Settat|الدار البيضاء سطات|G|mosque|Thánh đường Hassan II|the Hassan II Mosque
marrakech-safi|Marrakech-Safi|مراكش آسفي|G|minaret|Tháp minaret Koutoubia|the Koutoubia minaret
draa-tafilalet|Drâa-Tafilalet|درعة تافيلالت|C|dunes|Đồi cát Erg Chebbi ở Merzouga|the Erg Chebbi dunes at Merzouga
souss-massa|Souss-Massa|سوس ماسة|O|beach|Vịnh biển Agadir|the bay of Agadir
guelmim-oued-noun|Guelmim-Oued Noun|كلميم واد نون|C|camel|Chợ lạc đà Guelmim|the camel market of Guelmim
laayoune-sakia-el-hamra|Laâyoune-Sakia El Hamra|العيون الساقية الحمراء|O|flamingo|Phá Khnifiss gần Tarfaya|the Khnifiss Lagoon near Tarfaya
dakhla-oued-ed-dahab|Dakhla-Oued Ed-Dahab|الداخلة وادي الذهب|O|dunes|Đụn cát trắng bên vịnh Dakhla|the White Dune on Dakhla Bay
""",

# Algeria — 58 tỉnh (wilaya), gồm 10 tỉnh mới 2019 (49–58)
"DZ": """
adrar|Adrar|أدرار|C|oasis|Ốc đảo và hệ thống foggara ở Adrar|the oases and foggara channels of Adrar
chlef|Chlef|الشلف|R|lighthouse|Hải đăng mũi Ténès|the Cap Ténès lighthouse
laghouat|Laghouat|الأغواط|C|palm_sugar|Rừng cọ ốc đảo Laghouat|the palm groves of Laghouat
oum-el-bouaghi|Oum El Bouaghi|أم البواقي|C|lake|Hồ muối Garaet et Tarf|the Garaet et Tarf salt lake
batna|Batna|باتنة|G|arch_gate|Khải hoàn môn Trajan ở Timgad|the Arch of Trajan at Timgad
bejaia|Béjaïa|بجاية|R|lighthouse|Hải đăng Cap Carbon|the Cap Carbon lighthouse
biskra|Biskra|بسكرة|C|cliffs|Hẻm núi El Kantara|the El Kantara gorge
bechar|Béchar|بشار|C|dunes|Đồi cát Taghit|the dunes of Taghit
blida|Blida|البليدة|C|cable_car|Cáp treo lên Vườn quốc gia Chréa|the cable car to Chréa National Park
bouira|Bouira|البويرة|C|pine_hills|Rừng núi Tikjda trên dãy Djurdjura|the Tikjda forests of the Djurdjura
tamanrasset|Tamanrasset|تمنراست|C|mountains|Cao nguyên Assekrem trên dãy Hoggar|the Assekrem plateau in the Hoggar Mountains
tebessa|Tébessa|تبسة|G|ruins|Vương cung thánh đường La Mã Tébessa|the Roman basilica of Tébessa
tlemcen|Tlemcen|تلمسان|G|minaret|Tháp minaret Mansourah|the Mansourah minaret
tiaret|Tiaret|تيارت|C|horse|Trại ngựa Ả Rập Chaouchaoua|the Chaouchaoua Arabian horse stud
tizi-ouzou|Tizi Ouzou|تيزي وزو|C|mountains|Làng núi Kabylie trên dãy Djurdjura|the Kabyle mountain villages of the Djurdjura
alger|Alger|الجزائر|G|mosque|Casbah Alger và thánh đường Ketchaoua|the Casbah of Algiers and the Ketchaoua Mosque
djelfa|Djelfa|الجلفة|C|forest|Rừng thông Senalba|the Senalba pine forest
jijel|Jijel|جيجل|C|cave|Hang động kỳ thú Ziama Mansouriah|the Wonderful Caves of Ziama Mansouriah
setif|Sétif|سطيف|G|ruins|Phế tích La Mã Djémila|the Roman ruins of Djémila
saida|Saïda|سعيدة|C|river|Suối khoáng Hammam Rabi|the Hammam Rabi hot springs
skikda|Skikda|سكيكدة|O|beach|Vịnh Collo|the Bay of Collo
sidi-bel-abbes|Sidi Bel Abbès|سيدي بلعباس|C|colonial_house|Phố trung tâm Sidi Bel Abbès|the old town centre of Sidi Bel Abbès
annaba|Annaba|عنابة|G|basilica_dome|Vương cung thánh đường Thánh Augustine|the Basilica of Saint Augustine
guelma|Guelma|قالمة|C|waterfall|Thác nước nóng Hammam Debagh|the hot-spring cascades of Hammam Debagh
constantine|Constantine|قسنطينة|C|cable_bridge|Cầu treo Sidi M'Cid qua hẻm Rhumel|the Sidi M'Cid bridge over the Rhumel gorge
medea|Médéa|المدية|C|vineyard|Đồi nho Médéa|the vineyards of Médéa
mostaganem|Mostaganem|مستغانم|O|beach|Bãi biển Sablettes|the Sablettes beach
msila|M'Sila|المسيلة|G|minaret|Thành Qal'a của Beni Hammad|the Qal'a of Beni Hammad
mascara|Mascara|معسكر|C|river|Suối khoáng Bou Hanifia|the Bou Hanifia hot springs
ouargla|Ouargla|ورقلة|C|dunes|Đồi cát Grand Erg quanh Ouargla|the Grand Erg dunes around Ouargla
oran|Oran|وهران|G|fort|Pháo đài Santa Cruz trên núi Murdjadjo|Santa Cruz Fort on Mount Murdjadjo
el-bayadh|El Bayadh|البيض|C|oasis|Ốc đảo Brezina|the Brezina Oasis
illizi|Illizi|إليزي|G|rock_fortress|Cao nguyên Tassili n'Ajjer|the Tassili n'Ajjer plateau
bordj-bou-arreridj|Bordj Bou Arréridj|برج بوعريريج|C|cliffs|Hẻm Portes de Fer trên dãy Bibans|the Iron Gates gorge in the Bibans
boumerdes|Boumerdès|بومرداس|O|boat|Phố biển cổ Dellys|the old seaside town of Dellys
el-tarf|El Tarf|الطارف|C|lake|Hồ Tonga trong Vườn quốc gia El Kala|Lake Tonga in El Kala National Park
tindouf|Tindouf|تندوف|C|dunes|Đồi cát sa mạc Tindouf|the desert dunes of Tindouf
tissemsilt|Tissemsilt|تيسمسيلت|C|cedar|Rừng tuyết tùng Theniet El Had|the cedar forest of Theniet El Had
el-oued|El Oued|الوادي|C|dunes|Thành phố nghìn mái vòm giữa Erg Oriental|the town of a thousand domes in the Grand Erg Oriental
khenchela|Khenchela|خنشلة|C|cedar|Rừng tuyết tùng núi Chélia|the cedar forest of Mount Chélia
souk-ahras|Souk Ahras|سوق أهراس|C|olive_tree|Cây ô liu Thánh Augustine|the olive tree of Saint Augustine
tipaza|Tipaza|تيبازة|G|ruins|Phế tích La Mã Tipaza bên biển|the seaside Roman ruins of Tipaza
mila|Mila|ميلة|C|lake|Hồ đập Beni Haroun|the Beni Haroun reservoir
ain-defla|Aïn Defla|عين الدفلى|C|pine_hills|Núi Zaccar|the Zaccar mountains
naama|Naâma|النعامة|C|dunes|Đồi cát Aïn Sefra dưới núi Mekter|the Aïn Sefra dunes below Mount Mekter
ain-temouchent|Aïn Témouchent|عين تموشنت|O|island|Đảo Rachgoun|Rachgoun Island
ghardaia|Ghardaïa|غرداية|G|mudbrick_towers|Thung lũng M'zab|the M'zab Valley
relizane|Relizane|غليزان|C|river|Thung lũng sông Mina|the Mina River valley
timimoun|Timimoun|تيميمون|C|mudbrick_towers|Ksar đỏ Timimoun|the red ksar of Timimoun
bordj-badji-mokhtar|Bordj Badji Mokhtar|برج باجي مختار|C|camel|Đoàn lạc đà trên sa mạc Tanezrouft|camel caravans in the Tanezrouft desert
ouled-djellal|Ouled Djellal|أولاد جلال|C|oasis|Vườn chà là Ouled Djellal|the date-palm groves of Ouled Djellal
beni-abbes|Béni Abbès|بني عباس|C|oasis|Ốc đảo Béni Abbès bên Grand Erg Occidental|the Béni Abbès oasis by the Grand Erg Occidental
in-salah|In Salah|عين صالح|C|dunes|Đồi cát vàng In Salah|the golden dunes of In Salah
in-guezzam|In Guezzam|عين قزام|R|border_gate|Cửa khẩu In Guezzam|the In Guezzam border crossing
touggourt|Touggourt|تقرت|C|mosque|Zawiya Tamacine|the Tamacine zawiya
djanet|Djanet|جانت|C|dunes|Đồi cát đỏ Tadrart Rouge|the red dunes of Tadrart Rouge
el-mghair|El M'Ghair|المغير|C|flamingo|Hồng hạc ở hồ muối Chott Merouane|the flamingos of Chott Merouane
el-meniaa|El Meniaa|المنيعة|C|fort|Ksar cổ El Meniaa trên đồi|the old hilltop ksar of El Meniaa
""",

# Tunisia — 24 tỉnh
"TN": """
tunis|Tunis|تونس|G|ruins|Phế tích Carthage|the ruins of Carthage
ariana|Ariana|أريانة|O|beach|Bãi biển Raoued|Raoued Beach
ben-arous|Ben Arous|بن عروس|C|mountains|Vườn quốc gia núi Boukornine|Boukornine National Park
manouba|Manouba|منوبة|G|royal_palace|Cung điện Ksar Saïd|the Ksar Saïd Palace
nabeul|Nabeul|نابل|O|beach|Bãi biển Hammamet|the beaches of Hammamet
zaghouan|Zaghouan|زغوان|G|aqueduct|Đền Nước và cầu dẫn nước Zaghouan|the Water Temple and Zaghouan Aqueduct
bizerte|Bizerte|بنزرت|C|flamingo|Hồ Ichkeul|Lake Ichkeul
beja|Béja|باجة|G|greek_temple|Đền Capitol ở Dougga|the Capitol of Dougga
jendouba|Jendouba|جندوبة|O|fort|Pháo đài Genoa trên đảo Tabarka|the Genoese fort of Tabarka
kef|Le Kef|الكاف|C|cliffs|Bàn đá Jugurtha|Jugurtha's Table
siliana|Siliana|سليانة|G|ruins|Phế tích Makthar|the ruins of Makthar
sousse|Sousse|سوسة|G|fort|Ribat Sousse trong phố cổ|the Ribat in the medina of Sousse
monastir|Monastir|المنستير|O|beach|Bãi biển Monastir|the beaches of Monastir
mahdia|Mahdia|المهدية|G|colosseum|Đấu trường La Mã El Jem|the Amphitheatre of El Jem
sfax|Sfax|صفاقس|O|boat|Thuyền đánh cá quần đảo Kerkennah|the fishing boats of the Kerkennah Islands
kairouan|Kairouan|القيروان|G|mosque|Đại thánh đường Uqba|the Great Mosque of Kairouan
kasserine|Kasserine|القصرين|C|mountains|Núi Chambi|Mount Chambi
sidi-bouzid|Sidi Bouzid|سيدي بوزيد|C|olive_tree|Rừng ô liu Sidi Bouzid|the olive groves of Sidi Bouzid
gafsa|Gafsa|قفصة|C|train|Tàu Lézard Rouge qua hẻm Selja|the Lézard Rouge train through the Selja gorge
tozeur|Tozeur|توزر|C|oasis|Ốc đảo núi Chebika|the mountain oasis of Chebika
kebili|Kébili|قبلي|C|dunes|Đồi cát Douz, cửa ngõ Sahara|the dunes of Douz, gateway to the Sahara
gabes|Gabès|قابس|C|cave|Nhà hầm Matmata|the troglodyte houses of Matmata
medenine|Médenine|مدنين|O|island|Đảo Djerba|the island of Djerba
tataouine|Tataouine|تطاوين|G|mudbrick_towers|Kho lúa Ksar Ouled Soltane|the granaries of Ksar Ouled Soltane
""",

# Libya — 22 quận (sha'biyah) theo ISO 3166-2:LY
"LY": """
butnan|Butnan|البطنان|O|beach|Vịnh Bomba|the Gulf of Bomba
jabal-al-akhdar|Jabal al Akhdar|الجبل الأخضر|G|greek_temple|Đền Zeus ở Cyrene|the Temple of Zeus at Cyrene
jabal-al-gharbi|Jabal al Gharbi|الجبل الغربي|G|mudbrick_towers|Kho lúa Qasr al-Haj|the granary of Qasr al-Haj
jafara|Jafara|الجفارة|C|olive_tree|Vườn ô liu đồng bằng Jafara|the olive groves of the Jafara plain
jufra|Jufra|الجفرة|C|ruins|Phố cổ Waddan|the old town of Waddan
kufra|Kufra|الكفرة|C|oasis|Ốc đảo Kufra|the Kufra Oasis
marj|Marj|المرج|G|ruins|Phế tích Ptolemais|the ruins of Ptolemais
misrata|Misrata|مصراتة|O|boat|Bến cảng Misrata|the harbour of Misrata
murqub|Murqub|المرقب|G|arch_gate|Khải hoàn môn Septimius Severus ở Leptis Magna|the Arch of Septimius Severus at Leptis Magna
murzuq|Murzuq|مرزق|C|dunes|Biển cát Murzuq|the Murzuq Sand Sea
nalut|Nalut|نالوت|G|fort|Kho lúa cổ Ksar Nalut|the old granary of Ksar Nalut
nuqat-al-khams|Nuqat al Khams|النقاط الخمس|O|island|Đảo Farwa|Farwa Island
sabha|Sabha|سبها|C|palm_sugar|Rừng cọ ốc đảo Sabha|the palm groves of Sabha
sirte|Sirte|سرت|O|beach|Bờ biển vịnh Sirte|the shores of the Gulf of Sirte
tripoli|Tripoli|طرابلس|C|clock_tower|Tháp đồng hồ phố cổ Tripoli|the clock tower of the Tripoli medina
wadi-al-hayaa|Wadi al Hayaa|وادي الحياة|C|lake|Hồ Ubari giữa biển cát|the Ubari Lakes amid the sand sea
wadi-al-shatii|Wadi al Shatii|وادي الشاطئ|C|dunes|Rìa biển cát Ubari|the edge of the Ubari Sand Sea
zawiya|Zawiya|الزاوية|G|ruins|Nhà hát La Mã Sabratha|the Roman theatre of Sabratha
ghat|Ghat|غات|G|rock_fortress|Dãy núi đá Tadrart Acacus|the Tadrart Acacus mountains
benghazi|Benghazi|بنغازي|R|lighthouse|Hải đăng Benghazi|the Benghazi lighthouse
derna|Derna|درنة|O|beach|Bờ biển Derna|the Derna coast
al-wahat|Al Wahat|الواحات|C|mosque|Thánh đường cổ Atiq ở Awjila|the old Atiq Mosque of Awjila
""",

# Tây Sahara — mã ISO riêng (EH); 3 địa danh thiên nhiên/văn hoá
"EH": """
laayoune|Laayoune|العيون|C|dunes|Đồi cát quanh Laayoune|the dunes around Laayoune
dakhla|Dakhla|الداخلة|O|beach|Phá Dakhla – điểm lướt ván diều|the Dakhla lagoon, a kitesurfing spot
boujdour|Boujdour|بوجدور|R|lighthouse|Hải đăng mũi Boujdour|the Cape Boujdour lighthouse
""",
}
