# Stampa — Đông Bắc Phi / Sừng châu Phi: SD (AFN); SS, ER, DJ, SO, ET (AFE).
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Trung lập: khu vực xung đột chỉ chọn thiên nhiên / khảo cổ.

REGION = {"SD": "AFN", "SS": "AFE", "ER": "AFE", "DJ": "AFE", "SO": "AFE", "ET": "AFE"}

COUNTRIES = {
    "SD": dict(name="SUDAN", en="Sudan", native="السودان", icon="pyramids",
               lm_vi="Kim tự tháp Meroë", lm_en="the pyramids of Meroë"),
    "SS": dict(name="SOUTH SUDAN", en="South Sudan", native="", icon="lake",
               lm_vi="Đầm lầy Sudd", lm_en="the Sudd wetlands"),
    "ER": dict(name="ERITREA", en="Eritrea", native="ኤርትራ", icon="colonial_house",
               lm_vi="Thành phố hiện đại chủ nghĩa Asmara", lm_en="the modernist city of Asmara"),
    "DJ": dict(name="DJIBOUTI", en="Djibouti", native="", icon="flamingo",
               lm_vi="Hồng hạc ở hồ Abbé", lm_en="the flamingos of Lake Abbé"),
    "SO": dict(name="SOMALIA", en="Somalia", native="", icon="cave",
               lm_vi="Tranh đá hang Laas Geel", lm_en="the rock art of Laas Geel"),
    "ET": dict(name="ETHIOPIA", en="Ethiopia", native="ኢትዮጵያ", icon="rock_church",
               lm_vi="Nhà thờ đá đục Lalibela", lm_en="the rock-hewn churches of Lalibela"),
}

COUNTRY_EN = {"SD": "SUDAN", "SS": "SOUTH SUDAN", "ER": "ERITREA", "DJ": "DJIBOUTI", "SO": "SOMALIA", "ET": "ETHIOPIA"}

BLOCKS = {
# Sudan — 18 bang
"SD": """
khartoum|Khartoum|الخرطوم|C|river|Nơi hợp lưu sông Nile Xanh và Nile Trắng|the confluence of the Blue and White Nile
north-kordofan|North Kordofan|شمال كردفان|C|acacia|Rừng keo gôm Ả Rập quanh El-Obeid|the gum arabic acacias around El-Obeid
northern|Northern|الشمالية|G|ruins|Núi thiêng Jebel Barkal và đền Amun|Jebel Barkal and the Temple of Amun
kassala|Kassala|كسلا|C|mountains|Núi đá granit Taka|the granite Taka Mountains
blue-nile|Blue Nile|النيل الأزرق|C|lake|Hồ chứa Roseires trên sông Nile Xanh|the Roseires Reservoir on the Blue Nile
north-darfur|North Darfur|شمال دارفور|C|volcano|Cao nguyên núi lửa Meidob|the Meidob volcanic hills
south-darfur|South Darfur|جنوب دارفور|C|forest|Rừng thưa Vườn quốc gia Radom|the woodlands of Radom National Park
south-kordofan|South Kordofan|جنوب كردفان|C|mountains|Dãy núi Nuba|the Nuba Mountains
al-jazirah|Al Jazirah|الجزيرة|C|river|Sông Nile Xanh ở Wad Madani|the Blue Nile at Wad Madani
white-nile|White Nile|النيل الأبيض|C|boat|Thuyền trên sông Nile Trắng ở Kosti|boats on the White Nile at Kosti
river-nile|River Nile|نهر النيل|G|pyramids|Kim tự tháp Meroë|the pyramids of Meroë
red-sea|Red Sea|البحر الأحمر|O|lighthouse|Hải đăng rạn san hô Sanganeb|the Sanganeb reef lighthouse
al-qadarif|Al Qadarif|القضارف|C|sunflower|Cánh đồng hướng dương và lúa miến Gedaref|the sunflower and sorghum fields of Gedaref
sennar|Sennar|سنار|C|lake|Các đầm maya ở Vườn quốc gia Dinder|the mayas wetlands of Dinder National Park
west-darfur|West Darfur|غرب دارفور|C|baobab|Cây bao báp tebeldi vùng Geneina|the tebeldi baobabs around Geneina
central-darfur|Central Darfur|وسط دارفور|C|waterfall|Thác nước trên núi Jebel Marra|the waterfalls of Jebel Marra
east-darfur|East Darfur|شرق دارفور|C|acacia|Thảo nguyên keo Đông Darfur|the acacia savanna of East Darfur
west-kordofan|West Kordofan|غرب كردفان|C|lake|Hồ Keilak|Lake Keilak
""",
# Nam Sudan — 10 bang + 2 khu hành chính (Greater Pibor, Ruweng)
"SS": """
central-equatoria|Central Equatoria||C|river|Sông Nile ở Juba|the Nile at Juba
eastern-equatoria|Eastern Equatoria||C|mountains|Núi Kinyeti trong dãy Imatong|Mount Kinyeti in the Imatong Mountains
western-equatoria|Western Equatoria||C|forest|Rừng nhiệt đới Yambio|the rainforests of Yambio
jonglei|Jonglei||C|lake|Đầm lầy Sudd|the Sudd wetlands
unity|Unity||C|river|Sông Bahr el Ghazal|the Bahr el Ghazal River
upper-nile|Upper Nile||C|boat|Thuyền trên sông Nile Trắng ở Malakal|boats on the White Nile at Malakal
lakes|Lakes||C|lake|Hồ Yirol|Lake Yirol
warrap|Warrap||C|acacia|Thảo nguyên Warrap|the savanna of Warrap
northern-bahr-el-ghazal|Northern Bahr el Ghazal||C|rice_field|Cánh đồng lúa Aweil|the Aweil rice fields
western-bahr-el-ghazal|Western Bahr el Ghazal||C|church|Nhà thờ chính tòa Wau|Wau Cathedral
greater-pibor|Greater Pibor||C|mountains|Cao nguyên Vườn quốc gia Boma|the Boma plateau and national park
ruweng|Ruweng||C|lake|Đồng cỏ ngập nước Ruweng|the floodplain wetlands of Ruweng
""",
# Eritrea — 6 vùng
"ER": """
maekel|Maekel|ማእከል|G|colonial_house|Thành phố hiện đại chủ nghĩa Asmara|the modernist city of Asmara
anseba|Anseba|ዓንሰባ|C|baobab|Đền Mariam Dearit trong thân cây bao báp ở Keren|the Mariam Dearit baobab shrine near Keren
gash-barka|Gash-Barka|ጋሽ ባርካ|C|acacia|Thảo nguyên keo sông Gash|the acacia plains of the Gash River
debub|Debub|ደቡብ|G|obelisk|Bia đá cổ Matara|the ancient stele of Matara
northern-red-sea|Semienawi Keyih Bahri|ሰሜናዊ ቀይሕ ባሕሪ|O|island|Quần đảo Dahlak|the Dahlak Archipelago
southern-red-sea|Debubawi Keyih Bahri|ደቡባዊ ቀይሕ ባሕሪ|C|volcano|Núi lửa Nabro|the Nabro volcano
""",
# Djibouti — 5 vùng + thành phố Djibouti
"DJ": """
djibouti|Djibouti||C|mosque|Thánh đường Hamoudi|the Hamoudi Mosque
ali-sabieh|Ali Sabieh||C|camel|Đoàn lạc đà qua đồng bằng Grand Bara|camel caravans on the Grand Bara plain
arta|Arta||O|whale_shark|Cá mập voi vịnh Ghoubbet|the whale sharks of the Ghoubbet
dikhil|Dikhil||C|flamingo|Hồng hạc và ống khói đá vôi hồ Abbé|the flamingos and limestone chimneys of Lake Abbé
obock|Obock||O|island|Quần đảo Sept Frères|the Seven Brothers Islands
tadjourah|Tadjourah||R|lake|Hồ muối Assal, điểm thấp nhất châu Phi|Lake Assal, the lowest point in Africa
""",
# Somalia — 18 vùng
"SO": """
awdal|Awdal||G|ruins|Phế tích thành cổ Amud|the ruins of Amud
woqooyi-galbeed|Woqooyi Galbeed||G|cave|Tranh đá hang Laas Geel|the rock art of Laas Geel
togdheer|Togdheer||C|camel|Chợ lạc đà Burao|the Burao camel market
sanaag|Sanaag||C|mountains|Dãy núi rừng Cal Madow|the forested Cal Madow Mountains
sool|Sool||C|acacia|Cao nguyên keo Haud|the acacia plateau of the Haud
bari|Bari||R|cape_marker|Mũi Guardafui|Cape Guardafui
nugaal|Nugaal||C|river|Thung lũng Nugaal|the Nugaal Valley
mudug|Mudug||O|beach|Bờ biển Hobyo|the Hobyo coast
galguduud|Galguduud||C|dunes|Đụn cát ven biển Ấn Độ Dương|the coastal dunes of the Indian Ocean
hiiraan|Hiiraan||C|river|Sông Shabelle ở Beledweyne|the Shabelle River at Beledweyne
shabeellaha-dhexe|Shabeellaha Dhexe||C|river|Sông Shabelle ở Jowhar|the Shabelle River at Jowhar
banaadir|Banaadir||O|beach|Bãi biển Lido ở Mogadishu|Lido Beach in Mogadishu
shabeellaha-hoose|Shabeellaha Hoose||O|dhow|Thuyền dhow ở bờ biển Merca|the dhows of the Merca coast
bay|Bay||C|mountains|Núi đá granit Bur Hakaba|the granite outcrop of Bur Hakaba
bakool|Bakool||C|acacia|Thảo nguyên keo Bakool|the acacia savanna of Bakool
gedo|Gedo||C|river|Khúc sông Jubba ôm thị trấn Luuq|the Jubba River loop at Luuq
jubbada-dhexe|Jubbada Dhexe||C|forest|Rừng ven sông Jubba|the riverine forests of the Jubba
jubbada-hoose|Jubbada Hoose||O|island|Quần đảo Bajuni|the Bajuni Islands
""",
# Ethiopia — 12 vùng + 2 thành phố tự trị
"ET": """
addis-ababa|Addis Ababa|አዲስ አበባ|C|church|Nhà thờ Chúa Ba Ngôi Addis Ababa|the Holy Trinity Cathedral of Addis Ababa
dire-dawa|Dire Dawa|ድሬ ዳዋ|C|train|Ga xe lửa cổ Dire Dawa|the historic Dire Dawa railway station
afar|Afar|አፋር|C|volcano_smoke|Hồ dung nham núi lửa Erta Ale|the lava lake of Erta Ale
amhara|Amhara|አማራ|G|rock_church|Nhà thờ đá đục Lalibela|the rock-hewn churches of Lalibela
tigray|Tigray|ትግራይ|G|obelisk|Bia đá cổ Aksum|the ancient obelisks of Aksum
harari|Harari|ሐረሪ|G|citadel_gate|Thành cổ Harar Jugol|the walled city of Harar Jugol
oromia|Oromia|ኦሮሚያ|C|mountains|Dãy núi Bale|the Bale Mountains
somali|Somali|ሶማሌ|C|river|Sông Wabi Shebelle ở Gode|the Wabi Shebelle River at Gode
benishangul-gumuz|Benishangul-Gumuz|ቤኒሻንጉል ጉሙዝ|C|bamboo|Rừng tre vùng thấp Benishangul|the lowland bamboo forests of Benishangul
gambela|Gambela|ጋምቤላ|C|boat|Thuyền trên sông Baro ở Gambela|boats on the Baro River at Gambela
sidama|Sidama|ሲዳማ|C|coffee|Đồi cà phê Sidama|the coffee hills of Sidama
south-west-ethiopia|South West Ethiopia|ደቡብ ምዕራብ ኢትዮጵያ|C|forest|Rừng cà phê hoang dã Kafa|the wild coffee forests of Kafa
central-ethiopia|Central Ethiopia|ማዕከላዊ ኢትዮጵያ|G|standing_stones|Bãi bia đá cổ Tiya|the ancient stelae of Tiya
south-ethiopia|South Ethiopia|ደቡብ ኢትዮጵያ|G|rice_terrace|Ruộng bậc thang đá Konso|the stone terraces of Konso
""",
}
