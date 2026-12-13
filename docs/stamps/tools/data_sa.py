# Bộ dấu Stampa — Nam Á: IN (36), PK (7), BD (8), NP (7), BT (20), LK (9), MV (21), AF (34).
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN

REGION = "SA"

COUNTRIES = {
    "IN": dict(name="INDIA", en="India", native="भारत", icon="taj_mahal",
               lm_vi="Đền Taj Mahal", lm_en="the Taj Mahal"),
    "PK": dict(name="PAKISTAN", en="Pakistan", native="پاکستان", icon="mosque",
               lm_vi="Thánh đường Badshahi", lm_en="the Badshahi Mosque"),
    "BD": dict(name="BANGLADESH", en="Bangladesh", native="বাংলাদেশ", icon="lotus",
               lm_vi="Hoa súng shapla – quốc hoa", lm_en="the shapla water lily"),
    "NP": dict(name="NEPAL", en="Nepal", native="नेपाल", icon="stupa_eyes",
               lm_vi="Bảo tháp Boudhanath", lm_en="the Boudhanath Stupa"),
    "BT": dict(name="BHUTAN", en="Bhutan", native="འབྲུག་ཡུལ་", icon="dzong",
               lm_vi="Pháo đài-tu viện Punakha Dzong", lm_en="Punakha Dzong"),
    "LK": dict(name="SRI LANKA", en="Sri Lanka", native="ශ්‍රී ලංකා", icon="rock_fortress",
               lm_vi="Đá Sư Tử Sigiriya", lm_en="Sigiriya Lion Rock"),
    "MV": dict(name="MALDIVES", en="Maldives", native="ދިވެހިރާއްޖެ", icon="water_villa",
               lm_vi="Biệt thự trên mặt nước", lm_en="the overwater villas"),
    "AF": dict(name="AFGHANISTAN", en="Afghanistan", native="افغانستان", icon="lake",
               lm_vi="Hồ Band-e Amir", lm_en="the lakes of Band-e Amir"),
}

COUNTRY_EN = {"IN": "INDIA", "PK": "PAKISTAN", "BD": "BANGLADESH", "NP": "NEPAL", "BT": "BHUTAN",
              "LK": "SRI LANKA", "MV": "MALDIVES", "AF": "AFGHANISTAN"}

IN = """
andhra-pradesh|Andhra Pradesh|आंध्र प्रदेश|G|gopuram|Đền Tirumala Venkateswara|the Tirumala Venkateswara Temple
arunachal-pradesh|Arunachal Pradesh|अरुणाचल प्रदेश|C|buddha|Tượng Phật tu viện Tawang|the Buddha of Tawang Monastery
assam|Assam|असम|C|tea_hills|Đồi chè Assam|the Assam tea gardens
bihar|Bihar|बिहार|G|shikhara|Đền Mahabodhi – Bồ Đề Đạo Tràng|the Mahabodhi Temple of Bodh Gaya
chhattisgarh|Chhattisgarh|छत्तीसगढ़|C|waterfall|Thác Chitrakote|Chitrakote Falls
goa|Goa|गोवा|O|beach|Biển Goa|the beaches of Goa
gujarat|Gujarat|गुजरात|C|camel|Lạc đà trên sa mạc muối Rann of Kutch|the camels of the Rann of Kutch
haryana|Haryana|हरियाणा|C|lake|Hồ thiêng Brahma Sarovar|the Brahma Sarovar tank
himachal-pradesh|Himachal Pradesh|हिमाचल प्रदेश|C|pine_hills|Đồi thông Shimla|the pine hills of Shimla
jharkhand|Jharkhand|झारखंड|C|waterfall|Thác Hundru|Hundru Falls
karnataka|Karnataka|कर्नाटक|G|ruins|Phế tích Hampi|the ruins of Hampi
kerala|Kerala|केरल|O|houseboat|Thuyền nhà vùng sông nước Alleppey|the Alleppey backwater houseboats
madhya-pradesh|Madhya Pradesh|मध्य प्रदेश|G|shikhara|Quần thể đền Khajuraho|the Khajuraho temples
maharashtra|Maharashtra|महाराष्ट्र|C|arch_gate|Cổng Gateway of India|the Gateway of India
manipur|Manipur|मणिपुर|C|lake|Hồ Loktak|Loktak Lake
meghalaya|Meghalaya|मेघालय|C|waterfall|Thác Nohkalikai|Nohkalikai Falls
mizoram|Mizoram|मिज़ोरम|C|mountains|Núi Phawngpui (Núi Xanh)|Phawngpui, the Blue Mountain
nagaland|Nagaland|नागालैंड|C|rice_terrace|Ruộng bậc thang làng Khonoma|the Khonoma terraces
odisha|Odisha|ओडिशा|G|shikhara|Đền Mặt Trời Konark|the Konark Sun Temple
punjab|Punjab|पंजाब|G|golden_temple|Đền Vàng Amritsar|the Golden Temple of Amritsar
rajasthan|Rajasthan|राजस्थान|G|fort|Pháo đài Amber|the Amber Fort
sikkim|Sikkim|सिक्किम|C|peak_flag|Núi Kangchenjunga|Kangchenjunga
tamil-nadu|Tamil Nadu|तमिलनाडु|G|gopuram|Đền Meenakshi Madurai|the Meenakshi Temple of Madurai
telangana|Telangana|तेलंगाना|G|fort|Pháo đài Golconda|the Golconda Fort
tripura|Tripura|त्रिपुरा|C|lake|Cung điện nước Neermahal trên hồ Rudrasagar|the Neermahal water palace
uttar-pradesh|Uttar Pradesh|उत्तर प्रदेश|G|taj_mahal|Đền Taj Mahal|the Taj Mahal
uttarakhand|Uttarakhand|उत्तराखंड|C|river|Sông Hằng ở Rishikesh|the Ganges at Rishikesh
west-bengal|West Bengal|पश्चिम बंगाल|C|forest|Rừng ngập mặn Sundarbans|the Sundarbans mangroves
andaman-nicobar|Andaman & Nicobar|अंडमान और निकोबार|O|island|Đảo Havelock|Havelock Island
chandigarh|Chandigarh|चंडीगढ़|C|lake|Hồ Sukhna|Sukhna Lake
dnh-daman-diu|DNH & Daman-Diu|दादरा-दमन-दीव|O|beach|Biển Devka – Daman|Devka Beach, Daman
delhi|Delhi|दिल्ली|G|minaret|Tháp Qutub Minar|the Qutub Minar
jammu-kashmir|Jammu & Kashmir|जम्मू और कश्मीर|C|lake|Hồ Dal – Srinagar|Dal Lake, Srinagar
ladakh|Ladakh|लद्दाख|C|mountains|Núi non Ladakh – hồ Pangong|the Ladakh ranges and Pangong Lake
lakshadweep|Lakshadweep|लक्षद्वीप|O|island|Đảo san hô Lakshadweep|the Lakshadweep atolls
puducherry|Puducherry|पुडुचेरी|C|colonial_house|Khu phố Pháp Puducherry|the French Quarter of Puducherry
"""

PK = """
punjab|Punjab|پنجاب|G|fort|Pháo đài Lahore|the Lahore Fort
sindh|Sindh|سندھ|G|ruins|Phế tích Mohenjo-daro|the ruins of Mohenjo-daro
khyber-pakhtunkhwa|Khyber Pakhtunkhwa|خیبر پختونخوا|C|mountains|Thung lũng Swat|the Swat Valley
balochistan|Balochistan|بلوچستان|O|beach|Bãi biển Kund Malir|Kund Malir Beach
islamabad|Islamabad|اسلام آباد|C|mosque|Thánh đường Faisal|the Faisal Mosque
gilgit-baltistan|Gilgit-Baltistan|گلگت بلتستان|C|peak_flag|Đỉnh K2|K2
azad-kashmir|Azad Kashmir|آزاد کشمیر|C|river|Thung lũng sông Neelum|the Neelum Valley
"""

BD = """
dhaka|Dhaka|ঢাকা|G|fort|Pháo đài Lalbagh|the Lalbagh Fort
chattogram|Chattogram|চট্টগ্রাম|O|beach|Biển Cox's Bazar|Cox's Bazar Beach
khulna|Khulna|খুলনা|G|forest|Rừng ngập mặn Sundarbans|the Sundarbans mangroves
rajshahi|Rajshahi|রাজশাহী|G|stupa_terrace|Tu viện Phật giáo Paharpur|the Paharpur Buddhist Vihara
rangpur|Rangpur|রংপুর|G|shikhara|Đền đất nung Kantajew|the terracotta Kantajew Temple
sylhet|Sylhet|সিলেট|C|tea_hills|Đồi chè Sylhet|the Sylhet tea gardens
barishal|Barishal|বরিশাল|C|boat|Chợ nổi Bhimruli|the Bhimruli floating market
mymensingh|Mymensingh|ময়মনসিংহ|C|river|Sông Brahmaputra cổ|the Old Brahmaputra River
"""

NP = """
koshi|Koshi|कोशी|C|peak_flag|Đỉnh Everest|Mount Everest
madhesh|Madhesh|मधेश|G|shikhara|Đền Janaki – Janakpur|the Janaki Temple of Janakpur
bagmati|Bagmati|बागमती|G|pagoda_tower|Quảng trường Durbar Bhaktapur|Bhaktapur Durbar Square
gandaki|Gandaki|गण्डकी|C|mountains|Dãy Annapurna nhìn từ Pokhara|the Annapurna range above Pokhara
lumbini|Lumbini|लुम्बिनी|G|buddha|Lumbini – nơi Đức Phật đản sinh|Lumbini, birthplace of the Buddha
karnali|Karnali|कर्णाली|C|lake|Hồ Rara|Rara Lake
sudurpashchim|Sudurpashchim|सुदूरपश्चिम|C|forest|Vườn quốc gia Khaptad|Khaptad National Park
"""

BT = """
bumthang|Bumthang|བུམ་ཐང་|G|dzong|Pháo đài Jakar Dzong|Jakar Dzong
chhukha|Chhukha|ཆུ་ཁ་|R|border_gate|Cổng biên giới Phuentsholing|the Phuentsholing border gate
dagana|Dagana|དར་དཀར་ནང་|C|river|Sông Puna Tsang Chhu|the Puna Tsang Chhu
gasa|Gasa|མགར་ས་|C|onsen|Suối nước nóng Gasa Tshachu|the Gasa hot springs
haa|Haa|ཧཱ་|C|mountains|Đèo Chele La|the Chele La pass
lhuentse|Lhuentse|ལྷུན་རྩེ་|C|statue|Tượng Guru Rinpoche ở Takila|the Guru Rinpoche statue of Takila
mongar|Mongar|མོང་སྒར་|C|mountains|Đèo Thrumshing La|the Thrumshing La pass
paro|Paro|སྤ་རོ་|G|dzong|Tu viện Hang Cọp Taktsang|the Tiger's Nest Monastery
pemagatshel|Pemagatshel|པདྨ་དགའ་ཚལ་|C|forest|Rừng núi Pemagatshel|the Pemagatshel forests
punakha|Punakha|སྤུ་ན་ཁ་|G|dzong|Pháo đài Punakha Dzong|Punakha Dzong
samdrup-jongkhar|Samdrup Jongkhar|བསམ་གྲུབ་ལྗོངས་མཁར་|R|border_gate|Cửa ngõ biên giới Samdrup Jongkhar|the Samdrup Jongkhar gateway
samtse|Samtse|བསམ་རྩེ་|C|forest|Rừng cận nhiệt đới Samtse|the Samtse subtropical forests
sarpang|Sarpang|གསར་སྤང་|C|elephant|Voi rừng Phibsoo|the wild elephants of Phibsoo
thimphu|Thimphu|ཐིམ་ཕུ་|G|buddha|Tượng Phật Dordenma|the Buddha Dordenma
trashigang|Trashigang|བཀྲ་ཤིས་སྒང་|G|dzong|Pháo đài Trashigang Dzong|Trashigang Dzong
trashi-yangtse|Trashi Yangtse|བཀྲ་ཤིས་གཡང་རྩེ་|G|stupa_eyes|Bảo tháp Chorten Kora|the Chorten Kora stupa
trongsa|Trongsa|ཀྲོང་གསར་|G|dzong|Pháo đài Trongsa Dzong|Trongsa Dzong
tsirang|Tsirang|རྩི་རང་|C|pine_hills|Đồi núi Tsirang|the Tsirang hills
wangdue-phodrang|Wangdue Phodrang|དབང་འདུས་ཕོ་བྲང་|C|mountains|Thung lũng Phobjikha|the Phobjikha Valley
zhemgang|Zhemgang|གཞམས་སྒང་|C|forest|Vườn quốc gia Hoàng gia Manas|Royal Manas National Park
"""

LK = """
western|Western|බස්නාහිර|C|tv_tower|Tháp Hoa Sen Colombo|the Colombo Lotus Tower
central|Central|මධ්‍යම|C|tea_hills|Đồi chè Nuwara Eliya|the Nuwara Eliya tea hills
southern|Southern|දකුණ|G|fort|Pháo đài Galle|the Galle Fort
northern|Northern|උතුර|G|gopuram|Đền Nallur Kandaswamy – Jaffna|the Nallur Kandaswamy Temple, Jaffna
eastern|Eastern|නැගෙනහිර|O|beach|Vịnh Arugam|Arugam Bay
north-western|North Western|වයඹ|O|dolphin|Cá heo Kalpitiya|the Kalpitiya dolphins
north-central|North Central|උතුරු මැද|G|chedi|Bảo tháp Ruwanwelisaya – Anuradhapura|the Ruwanwelisaya stupa of Anuradhapura
uva|Uva|ඌව|C|railway_bridge|Cầu Chín Vòm – Ella|the Nine Arch Bridge, Ella
sabaragamuwa|Sabaragamuwa|සබරගමුව|C|forest|Rừng mưa Sinharaja|the Sinharaja rainforest
"""

MV = """
male|Malé|މާލެ|C|mosque|Thánh đường cổ Hukuru Miskiy|the Hukuru Miskiy Old Friday Mosque
haa-alifu|Haa Alifu|ހާ އަލިފު|O|island|Đảo Utheemu|Utheemu Island
haa-dhaalu|Haa Dhaalu|ހާ ދާލު|O|beach|Biển Hanimaadhoo|the beaches of Hanimaadhoo
shaviyani|Shaviyani|ޝަވިޔަނި|O|island|Các đảo Shaviyani|the Shaviyani islands
noonu|Noonu|ނޫނު|O|water_villa|Biệt thự trên mặt nước Noonu|the Noonu overwater villas
raa|Raa|ރާ|O|dhow|Thuyền dhoni truyền thống|the traditional dhoni boats
baa|Baa|ބާ|O|island|Khu dự trữ sinh quyển Baa – vịnh Hanifaru|the Baa biosphere reserve and Hanifaru Bay
lhaviyani|Lhaviyani|ޅަވިޔަނި|O|beach|Biển Lhaviyani|the Lhaviyani beaches
kaafu|Kaafu|ކާފު|O|water_villa|Biệt thự trên mặt nước Kaafu|the Kaafu overwater villas
alifu-alifu|Alifu Alifu|އަލިފު އަލިފު|O|dolphin|Cá heo Bắc Ari|the dolphins of North Ari
alifu-dhaalu|Alifu Dhaalu|އަލިފު ދާލު|O|whale_shark|Cá mập voi Nam Ari|the whale sharks of South Ari
vaavu|Vaavu|ވާވު|O|island|Rạn san hô Vaavu|the Vaavu reefs
meemu|Meemu|މީމު|O|beach|Biển Meemu|the Meemu beaches
faafu|Faafu|ފާފު|O|island|Đảo san hô Faafu|the Faafu atoll
dhaalu|Dhaalu|ދާލު|O|beach|Biển Dhaalu|the Dhaalu beaches
thaa|Thaa|ތާ|O|island|Đảo san hô Thaa|the Thaa atoll
laamu|Laamu|ލާމު|O|beach|Biển Laamu|the Laamu beaches
gaafu-alifu|Gaafu Alifu|ގާފު އަލިފު|O|water_villa|Biệt thự trên mặt nước Huvadhu|the Huvadhu overwater villas
gaafu-dhaalu|Gaafu Dhaalu|ގާފު ދާލު|O|island|Đảo san hô Huvadhu|Huvadhu Atoll
fuvahmulah|Fuvahmulah|ފުވައްމުލައް|O|lake|Hồ nước ngọt Bandaara Kilhi|the Bandaara Kilhi freshwater lake
addu|Addu|އައްޑު|R|cape_marker|Đảo san hô cực Nam Addu|Addu, the southernmost atoll
"""

AF = """
badakhshan|Badakhshan|بدخشان|C|peak_flag|Đỉnh Noshaq – hành lang Wakhan|Noshaq and the Wakhan Corridor
badghis|Badghis|بادغیس|C|forest|Rừng hồ trăn Badghis|the Badghis pistachio woodlands
baghlan|Baghlan|بغلان|G|ruins|Phế tích Surkh Kotal|the ruins of Surkh Kotal
balkh|Balkh|بلخ|G|mosque|Thánh đường Xanh Mazar-i-Sharif|the Blue Mosque of Mazar-i-Sharif
bamyan|Bamyan|بامیان|G|cave|Thung lũng Bamiyan và các hốc tượng Phật|the Bamiyan Valley and its Buddha niches
daykundi|Daykundi|دایکندی|C|mountains|Núi non Daykundi|the Daykundi highlands
farah|Farah|فراه|C|fort|Thành cổ Farah|the old citadel of Farah
faryab|Faryab|فاریاب|C|horse|Đồng cỏ Faryab|the Faryab steppe
ghazni|Ghazni|غزنی|G|minaret|Tháp minaret Ghazni|the minarets of Ghazni
ghor|Ghor|غور|G|minaret|Tháp minaret Jam|the Minaret of Jam
helmand|Helmand|هلمند|G|arch_gate|Cổng vòm Qala-e Bost|the Qala-e Bost arch
herat|Herat|هرات|G|madrasa|Thánh đường Jama Herat|the Friday Mosque of Herat
jowzjan|Jowzjan|جوزجان|C|camel|Lạc đà trên thảo nguyên Jowzjan|the camels of the Jowzjan plains
kabul|Kabul|کابل|C|lake|Hồ Qargha|Qargha Lake
kandahar|Kandahar|قندهار|C|mosque|Đền Kherqa Sharif|the Kherqa Sharif shrine
kapisa|Kapisa|کاپیسا|C|mountains|Thung lũng Kapisa|the Kapisa valleys
khost|Khost|خوست|C|pine_hills|Rừng thông Khost|the Khost pine forests
kunar|Kunar|کنر|C|cedar|Rừng tuyết tùng Kunar|the Kunar cedar forests
kunduz|Kunduz|کندز|C|rice_field|Đồng lúa Kunduz|the Kunduz rice fields
laghman|Laghman|لغمان|C|river|Sông Alingar|the Alingar River
logar|Logar|لوگر|G|stupa_terrace|Tu viện Phật giáo Mes Aynak|the Mes Aynak Buddhist monastery
nangarhar|Nangarhar|ننگرهار|C|mountains|Dãy Spin Ghar|the Spin Ghar range
nimruz|Nimruz|نیمروز|C|dunes|Sa mạc Dasht-e Margo|the Dasht-e Margo desert
nuristan|Nuristan|نورستان|C|forest|Rừng Nuristan|the Nuristan forests
paktika|Paktika|پکتیکا|C|mountains|Núi rừng Paktika|the Paktika highlands
paktia|Paktia|پکتیا|C|fort|Thành Bala Hisar Gardez|the Bala Hisar of Gardez
panjshir|Panjshir|پنجشیر|C|river|Thung lũng Panjshir|the Panjshir Valley
parwan|Parwan|پروان|C|mountains|Đèo Salang|the Salang Pass
samangan|Samangan|سمنگان|G|chedi|Bảo tháp đá Takht-e Rostam|the rock-cut stupa of Takht-e Rostam
sar-e-pol|Sar-e Pol|سرپل|C|river|Sông Sar-e Pol|the Sar-e Pol River
takhar|Takhar|تخار|G|ruins|Phế tích Ai-Khanoum|the ruins of Ai-Khanoum
uruzgan|Uruzgan|ارزگان|C|river|Sông Helmand ở Uruzgan|the Helmand River in Uruzgan
wardak|Wardak|میدان وردک|C|rice_terrace|Thung lũng Jalrez|the Jalrez Valley
zabul|Zabul|زابل|C|fort|Thành cổ Qalat|the old citadel of Qalat
"""

BLOCKS = {"IN": IN, "PK": PK, "BD": BD, "NP": NP, "BT": BT, "LK": LK, "MV": MV, "AF": AF}
