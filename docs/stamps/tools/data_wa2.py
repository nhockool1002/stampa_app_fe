# Stampa — Tây Á (bán đảo Ả Rập + Levant): SA, AE, QA, BH, KW, OM, YE, JO, IL, PS, LB, SY.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Trung lập: chỉ địa danh du lịch / thiên nhiên / kiến trúc / khảo cổ.

REGION = "WA"

COUNTRIES = {
    "SA": dict(name="SAUDI ARABIA", en="Saudi Arabia", native="السعودية", icon="petra",
               lm_vi="Lăng mộ đá Hegra ở AlUla", lm_en="the rock-cut tombs of Hegra"),
    "AE": dict(name="UAE", en="United Arab Emirates", native="الإمارات", icon="burj",
               lm_vi="Tháp Burj Khalifa", lm_en="the Burj Khalifa"),
    "QA": dict(name="QATAR", en="Qatar", native="قطر", icon="dhow",
               lm_vi="Thuyền dhow vịnh Doha", lm_en="the dhows of Doha Bay"),
    "BH": dict(name="BAHRAIN", en="Bahrain", native="البحرين", icon="fort",
               lm_vi="Pháo đài Qal'at al-Bahrain", lm_en="Qal'at al-Bahrain fort"),
    "KW": dict(name="KUWAIT", en="Kuwait", native="الكويت", icon="kuwait_towers",
               lm_vi="Tháp Kuwait", lm_en="the Kuwait Towers"),
    "OM": dict(name="OMAN", en="Oman", native="عُمان", icon="fort",
               lm_vi="Pháo đài Nizwa", lm_en="Nizwa Fort"),
    "YE": dict(name="YEMEN", en="Yemen", native="اليمن", icon="mudbrick_towers",
               lm_vi="Phố nhà tháp Shibam", lm_en="the mudbrick towers of Shibam"),
    "JO": dict(name="JORDAN", en="Jordan", native="الأردن", icon="petra",
               lm_vi="Al-Khazneh ở Petra", lm_en="Al-Khazneh at Petra"),
    "IL": dict(name="ISRAEL", en="Israel", native="ישראל", icon="lake",
               lm_vi="Biển Chết", lm_en="the Dead Sea"),
    "PS": dict(name="PALESTINE", en="Palestine", native="فلسطين", icon="dome_rock",
               lm_vi="Mái vòm Đá", lm_en="the Dome of the Rock"),
    "LB": dict(name="LEBANON", en="Lebanon", native="لبنان", icon="cedar",
               lm_vi="Cây tuyết tùng Lebanon", lm_en="the cedars of Lebanon"),
    "SY": dict(name="SYRIA", en="Syria", native="سوريا", icon="ruins",
               lm_vi="Phế tích Palmyra", lm_en="the ruins of Palmyra"),
}

COUNTRY_EN = {"SA": "SAUDI ARABIA", "AE": "UAE", "QA": "QATAR", "BH": "BAHRAIN", "KW": "KUWAIT", "OM": "OMAN",
              "YE": "YEMEN", "JO": "JORDAN", "IL": "ISRAEL", "PS": "PALESTINE", "LB": "LEBANON", "SY": "SYRIA"}

BLOCKS = {
# Ả Rập Xê Út — 13 vùng
"SA": """
riyadh|Riyadh|الرياض|C|skyline|Tháp Kingdom Centre|the Kingdom Centre tower
makkah|Makkah|مكة|C|clock_tower|Tháp đồng hồ Abraj Al-Bait|the Abraj Al-Bait clock tower
madinah|Madinah|المدينة|G|petra|Lăng mộ Nabataea Hegra ở AlUla|the Nabataean tombs of Hegra in AlUla
eastern|Eastern|الشرقية|G|oasis|Ốc đảo Al-Ahsa|the Al-Ahsa Oasis
qassim|Qassim|القصيم|C|camel|Chợ lạc đà Buraidah|the Buraidah camel market
asir|Asir|عسير|C|mountains|Núi Al-Soudah|the Al-Soudah highlands
tabuk|Tabuk|تبوك|O|beach|Bờ Biển Đỏ ở Haql|the Red Sea shore at Haql
hail|Hail|حائل|C|dunes|Sa mạc Nafud lớn|the Great Nafud desert
northern-borders|Northern Borders|الحدود الشمالية|C|camel|Đàn lạc đà thảo nguyên Arar|the camel herds of Arar
jazan|Jazan|جازان|O|island|Quần đảo Farasan|the Farasan Islands
najran|Najran|نجران|C|mudbrick_towers|Nhà tháp đất Najran|the mud tower houses of Najran
al-bahah|Al-Bahah|الباحة|C|forest|Rừng Raghadan|the Raghadan Forest
al-jawf|Al-Jawf|الجوف|C|fort|Lâu đài Marid ở Dumat al-Jandal|Marid Castle in Dumat al-Jandal
""",
# UAE — 7 tiểu vương quốc
"AE": """
abu-dhabi|Abu Dhabi|أبوظبي|G|mosque|Thánh đường Sheikh Zayed|the Sheikh Zayed Grand Mosque
dubai|Dubai|دبي|C|burj|Tháp Burj Khalifa|the Burj Khalifa
sharjah|Sharjah|الشارقة|C|dunes|Sa mạc Mleiha|the Mleiha desert
ajman|Ajman|عجمان|O|dhow|Xưởng đóng thuyền dhow Ajman|the Ajman dhow yard
umm-al-quwain|Umm Al Quwain|أم القيوين|O|island|Đảo và rừng ngập mặn Umm Al Quwain|the mangrove islands of Umm Al Quwain
ras-al-khaimah|Ras Al Khaimah|رأس الخيمة|C|mountains|Núi Jebel Jais|Jebel Jais
fujairah|Fujairah|الفجيرة|C|fort|Pháo đài Fujairah|Fujairah Fort
""",
# Qatar — 8 khu tự quản
"QA": """
doha|Doha|الدوحة|O|dhow|Thuyền dhow bên Corniche Doha|the dhows of the Doha Corniche
al-rayyan|Al Rayyan|الريان|C|minaret|Thánh đường Education City|the Education City Mosque
al-wakrah|Al Wakrah|الوكرة|O|dunes|Biển nội địa Khor Al Adaid|the Khor Al Adaid inland sea
al-khor|Al Khor|الخور|O|island|Rừng ngập mặn Al Thakhira|the Al Thakhira mangroves
al-shamal|Al Shamal|الشمال|G|fort|Pháo đài Al Zubarah|Al Zubarah Fort
umm-salal|Umm Salal|أم صلال|C|fort|Tháp canh Barzan|the Barzan Towers
al-daayen|Al Daayen|الضعاين|C|skyline|Thành phố Lusail|the Lusail skyline
al-shahaniya|Al Shahaniya|الشحانية|C|camel|Trường đua lạc đà Al Shahaniya|the Al Shahaniya camel racetrack
""",
# Bahrain — 4 tỉnh
"BH": """
capital|Capital|العاصمة|C|skyline|Trung tâm Thương mại Thế giới Bahrain|the Bahrain World Trade Center
muharraq|Muharraq|المحرق|G|dhow|Con đường Ngọc trai Muharraq|the Pearling Path of Muharraq
northern|Northern|الشمالية|G|fort|Pháo đài Qal'at al-Bahrain|Qal'at al-Bahrain fort
southern|Southern|الجنوبية|O|island|Quần đảo Hawar|the Hawar Islands
""",
# Kuwait — 6 tỉnh
"KW": """
capital|Capital|العاصمة|C|kuwait_towers|Tháp Kuwait|the Kuwait Towers
hawalli|Hawalli|حولي|O|dhow|Bến du thuyền Salmiya|the Salmiya waterfront
farwaniya|Farwaniya|الفروانية|C|skyline|Khu đô thị Farwaniya|the Farwaniya cityscape
mubarak-al-kabeer|Mubarak Al-Kabeer|مبارك الكبير|O|beach|Bãi biển Messila|Messila Beach
ahmadi|Ahmadi|الأحمدي|C|oil_pump|Thị trấn dầu mỏ Ahmadi|the oil town of Ahmadi
jahra|Jahra|الجهراء|C|fort|Pháo đài Đỏ Al-Jahra|the Red Fort of Al-Jahra
""",
# Oman — 11 tỉnh
"OM": """
muscat|Muscat|مسقط|G|mosque|Thánh đường Sultan Qaboos|the Sultan Qaboos Grand Mosque
dhofar|Dhofar|ظفار|C|waterfall|Thác Wadi Darbat|the Wadi Darbat falls
musandam|Musandam|مسندم|O|karst_bay|Vịnh hẹp Khor Ash Sham|the Khor Ash Sham fjord
al-buraimi|Al Buraimi|البريمي|C|oasis|Ốc đảo Buraimi|the Buraimi Oasis
ad-dakhiliyah|Ad Dakhiliyah|الداخلية|G|fort|Pháo đài Nizwa|Nizwa Fort
north-batinah|North Batinah|شمال الباطنة|O|beach|Bờ biển Sohar|the Sohar coast
south-batinah|South Batinah|جنوب الباطنة|C|onsen|Suối nước nóng Ain A'Thowarah|the Ain A'Thowarah hot springs
north-sharqiyah|North Sharqiyah|شمال الشرقية|C|dunes|Sa mạc Wahiba|the Wahiba Sands
south-sharqiyah|South Sharqiyah|جنوب الشرقية|O|dhow|Xưởng đóng thuyền dhow ở Sur|the dhow yards of Sur
ad-dhahirah|Ad Dhahirah|الظاهرة|G|mountains|Mộ tổ ong Al-Ayn dưới núi Jebel Misht|the Al-Ayn beehive tombs below Jebel Misht
al-wusta|Al Wusta|الوسطى|O|beach|Bờ biển Duqm|the Duqm coast
""",
# Yemen — 21 tỉnh + Amanat Al-Asimah
"YE": """
amanat-al-asimah|Sanaa City|أمانة العاصمة|G|mudbrick_towers|Phố cổ Sana'a|the Old City of Sana'a
sanaa|Sanaa|صنعاء|C|fort|Cung điện đá Dar al-Hajar|Dar al-Hajar, the Rock Palace
aden|Aden|عدن|O|beach|Bãi biển Gold Mohur|Gold Mohur Beach
abyan|Abyan|أبين|O|beach|Bờ biển Abyan|the Abyan coast
al-bayda|Al Bayda|البيضاء|C|fort|Thành Rada'a|the citadel of Rada'a
al-dhale|Al Dhale|الضالع|C|mountains|Núi Jahaf|the Jahaf mountains
al-hudaydah|Al Hudaydah|الحديدة|G|minaret|Phố cổ Zabid|the historic town of Zabid
al-jawf|Al Jawf|الجوف|C|ruins|Phế tích Baraqish|the ruins of Baraqish
al-mahrah|Al Mahrah|المهرة|C|camel|Lạc đà Mahri|the Mahri camels
al-mahwit|Al Mahwit|المحويت|C|mountains|Làng núi Kawkaban|the mountain village of Kawkaban
amran|Amran|عمران|C|fort|Thị trấn đá Thula|the stone town of Thula
dhamar|Dhamar|ذمار|C|volcano|Cao nguyên núi lửa Dhamar|the volcanic highlands of Dhamar
hadramaut|Hadramaut|حضرموت|G|mudbrick_towers|Phố nhà tháp Shibam|the mudbrick towers of Shibam
hajjah|Hajjah|حجة|C|mountains|Núi Kuhlan|the Kuhlan mountains
ibb|Ibb|إب|C|mosque|Thánh đường Nữ hoàng Arwa ở Jibla|the Queen Arwa Mosque in Jibla
lahij|Lahij|لحج|C|forest|Vườn Al-Husseini|the Al-Husseini gardens
marib|Marib|مأرب|G|ruins|Đền Mahram Bilqis|the Mahram Bilqis temple
raymah|Raymah|ريمة|C|tea_hills|Đồi cà phê bậc thang Raymah|the terraced coffee hills of Raymah
saada|Saada|صعدة|C|mudbrick_towers|Nhà đất cổ Sa'dah|the mud houses of Sa'dah
shabwah|Shabwah|شبوة|C|ruins|Thành cổ Shabwa|the ancient city of Shabwa
socotra|Socotra|سقطرى|O|dragon_tree|Cây máu rồng Socotra|the dragon's blood trees of Socotra
taiz|Taiz|تعز|C|fort|Thành Al-Qahira|Al-Qahira Castle
""",
# Jordan — 12 tỉnh
"JO": """
amman|Amman|عمّان|C|mosque|Thánh đường Vua Abdullah I|the King Abdullah I Mosque
irbid|Irbid|إربد|C|ruins|Phế tích Umm Qais|the ruins of Umm Qais
ajloun|Ajloun|عجلون|C|fort|Lâu đài Ajloun|Ajloun Castle
jerash|Jerash|جرش|G|ruins|Thành La Mã Jerash|the Roman city of Jerash
mafraq|Mafraq|المفرق|G|ruins|Phế tích Umm el-Jimal|the ruins of Umm el-Jimal
balqa|Balqa|البلقاء|O|lake|Biển Chết|the Dead Sea
zarqa|Zarqa|الزرقاء|G|fort|Lâu đài sa mạc Qusayr Amra|the desert castle of Qusayr Amra
madaba|Madaba|مادبا|C|onsen|Suối nước nóng Hammamat Ma'in|the Ma'in hot springs
karak|Karak|الكرك|C|fort|Lâu đài Karak|Karak Castle
tafilah|Tafilah|الطفيلة|C|mountains|Khu dự trữ sinh quyển Dana|the Dana Biosphere Reserve
maan|Ma'an|معان|G|petra|Al-Khazneh ở Petra|Al-Khazneh at Petra
aqaba|Aqaba|العقبة|G|dunes|Sa mạc Wadi Rum|the Wadi Rum desert
""",
# Israel — 6 quận
"IL": """
jerusalem|Jerusalem|ירושלים|G|fort|Tường thành Phố Cổ – Tháp David|the Old City walls and the Tower of David
northern|Northern|הצפון|O|lake|Hồ Galilee|the Sea of Galilee
haifa|Haifa|חיפה|C|ruins|Phế tích La Mã Caesarea|the Roman ruins of Caesarea
central|Central|המרכז|C|minaret|Tháp Trắng Ramla|the White Tower of Ramla
tel-aviv|Tel Aviv|תל אביב|O|beach|Bãi biển Tel Aviv|the Tel Aviv beachfront
southern|Southern|הדרום|G|rock_fortress|Pháo đài Masada bên Biển Chết|Masada above the Dead Sea
""",
# Palestine — 16 tỉnh (11 Bờ Tây + 5 Gaza)
"PS": """
jerusalem|Jerusalem|القدس|G|dome_rock|Mái vòm Đá|the Dome of the Rock
bethlehem|Bethlehem|بيت لحم|G|church|Nhà thờ Giáng Sinh|the Church of the Nativity
hebron|Hebron|الخليل|C|vase|Gốm và thủy tinh Hebron|Hebron glass and pottery
jericho|Jericho|أريحا|C|oasis|Ốc đảo Jericho|the Jericho oasis
ramallah-al-bireh|Ramallah|رام الله والبيرة|C|skyline|Thành phố trên đồi Ramallah|the hilltop city of Ramallah
nablus|Nablus|نابلس|C|ruins|Phế tích Sebastia|the ruins of Sebastia
jenin|Jenin|جنين|C|church|Nhà thờ cổ Burqin|the ancient church of Burqin
tubas|Tubas|طوباس|C|river|Thung lũng sông Jordan|the Jordan Valley
tulkarm|Tulkarm|طولكرم|C|forest|Vườn cây Tulkarm|the orchards of Tulkarm
qalqilya|Qalqilya|قلقيلية|C|forest|Vườn cam quýt Qalqilya|the citrus groves of Qalqilya
salfit|Salfit|سلفيت|C|tea_hills|Đồi ô liu Salfit|the olive hills of Salfit
north-gaza|North Gaza|شمال غزة|O|beach|Bờ biển Bắc Gaza|the North Gaza coast
gaza|Gaza|غزة|O|boat|Cảng cá Gaza|the Gaza fishing harbour
deir-al-balah|Deir al-Balah|دير البلح|G|ruins|Tu viện Thánh Hilarion|the Saint Hilarion Monastery
khan-yunis|Khan Yunis|خان يونس|C|fort|Lữ quán cổ Barquq|the Barquq caravanserai
rafah|Rafah|رفح|O|beach|Bờ biển Rafah|the Rafah coast
""",
# Liban — 9 tỉnh
"LB": """
beirut|Beirut|بيروت|O|island|Đá Chim Bồ câu Raouché|the Raouché Pigeon Rocks
mount-lebanon|Mount Lebanon|جبل لبنان|C|mountains|Núi Sannine|Mount Sannine
keserwan-jbeil|Keserwan-Jbeil|كسروان جبيل|C|cave|Động Jeita|the Jeita Grotto
north|North|الشمال|G|cedar|Rừng Tuyết tùng của Chúa – thung lũng Qadisha|the Cedars of God in the Qadisha Valley
akkar|Akkar|عكار|C|forest|Rừng Qammouaa|the Qammouaa forest
beqaa|Beqaa|البقاع|G|ruins|Thành Umayyad Anjar|the Umayyad city of Anjar
baalbek-hermel|Baalbek-Hermel|بعلبك الهرمل|G|ruins|Đền La Mã Baalbek|the Roman temples of Baalbek
south|South|الجنوب|O|fort|Thành biển Sidon|the Sidon Sea Castle
nabatieh|Nabatieh|النبطية|C|fort|Lâu đài Beaufort|Beaufort Castle
""",
# Syria — 14 tỉnh
"SY": """
damascus|Damascus|دمشق|G|mosque|Thánh đường Umayyad|the Umayyad Mosque
rif-dimashq|Rif Dimashq|ريف دمشق|C|church|Tu viện Mar Takla ở Maaloula|the Mar Takla monastery in Maaloula
aleppo|Aleppo|حلب|G|fort|Thành cổ Aleppo|the Citadel of Aleppo
homs|Homs|حمص|G|ruins|Phế tích Palmyra|the ruins of Palmyra
hama|Hama|حماة|C|river|Guồng nước cổ trên sông Orontes|the norias on the Orontes
latakia|Latakia|اللاذقية|O|beach|Bờ biển Latakia|the Latakia coast
tartus|Tartus|طرطوس|O|island|Đảo Arwad|Arwad Island
idlib|Idlib|إدلب|G|ruins|Các Thành phố Chết ở Serjilla|the Dead City of Serjilla
raqqa|Raqqa|الرقة|C|fort|Lâu đài Qal'at Ja'bar bên sông Euphrates|Qal'at Ja'bar on the Euphrates
deir-ez-zor|Deir ez-Zor|دير الزور|C|river|Sông Euphrates|the Euphrates River
al-hasakah|Al-Hasakah|الحسكة|C|lake|Hồ Khatuniyah|Lake Khatuniyah
daraa|Daraa|درعا|G|ruins|Nhà hát La Mã Bosra|the Roman theatre of Bosra
as-suwayda|As-Suwayda|السويداء|C|mountains|Núi Jabal al-Arab|the Jabal al-Arab mountains
quneitra|Quneitra|القنيطرة|C|mountains|Núi Hermon|Mount Hermon
""",
}
