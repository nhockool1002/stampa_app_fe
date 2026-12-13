# Stampa — Trung Phi + Rwanda, Burundi: TD, CM, CF, GQ, GA, CG, CD, ST, AO, RW, BI.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Trung lập: chỉ địa danh du lịch / thiên nhiên / kiến trúc / khảo cổ.

REGION = {"TD": "AFC", "CM": "AFC", "CF": "AFC", "GQ": "AFC", "GA": "AFC", "CG": "AFC", "CD": "AFC",
          "ST": "AFC", "AO": "AFC", "RW": "AFE", "BI": "AFE"}

COUNTRIES = {
    "TD": dict(name="CHAD", en="Chad", native="", icon="elephant",
               lm_vi="Đàn voi Vườn quốc gia Zakouma", lm_en="the elephants of Zakouma National Park"),
    "CM": dict(name="CAMEROON", en="Cameroon", native="", icon="volcano_smoke",
               lm_vi="Núi lửa Cameroon", lm_en="Mount Cameroon"),
    "CF": dict(name="CENTRAL AFRICAN REPUBLIC", en="Central African Republic", native="", icon="waterfall",
               lm_vi="Thác Boali", lm_en="the Boali Falls"),
    "GQ": dict(name="EQUATORIAL GUINEA", en="Equatorial Guinea", native="", icon="volcano",
               lm_vi="Đỉnh núi lửa Pico Basilé trên đảo Bioko", lm_en="Pico Basilé on Bioko Island"),
    "GA": dict(name="GABON", en="Gabon", native="", icon="beach",
               lm_vi="Bờ biển hoang sơ Vườn quốc gia Loango", lm_en="the wild beaches of Loango National Park"),
    "CG": dict(name="CONGO", en="Republic of the Congo", native="", icon="river",
               lm_vi="Sông Congo qua Brazzaville", lm_en="the Congo River at Brazzaville"),
    "CD": dict(name="DR CONGO", en="Democratic Republic of the Congo", native="", icon="gorilla",
               lm_vi="Khỉ đột núi ở Vườn quốc gia Virunga", lm_en="the mountain gorillas of Virunga National Park"),
    "ST": dict(name="SAO TOME AND PRINCIPE", en="São Tomé and Príncipe", native="", icon="mountains",
               lm_vi="Đỉnh núi kim Pico Cão Grande", lm_en="the Pico Cão Grande needle"),
    "AO": dict(name="ANGOLA", en="Angola", native="", icon="waterfall",
               lm_vi="Thác Kalandula", lm_en="the Kalandula Falls"),
    "RW": dict(name="RWANDA", en="Rwanda", native="", icon="gorilla",
               lm_vi="Khỉ đột núi ở Vườn quốc gia Núi lửa", lm_en="the mountain gorillas of Volcanoes National Park"),
    "BI": dict(name="BURUNDI", en="Burundi", native="", icon="lake",
               lm_vi="Hồ Tanganyika", lm_en="Lake Tanganyika"),
}

COUNTRY_EN = {"TD": "CHAD", "CM": "CAMEROON", "CF": "CENTRAL AFRICAN REP.", "GQ": "EQUATORIAL GUINEA",
              "GA": "GABON", "CG": "CONGO", "CD": "DR CONGO", "ST": "SAO TOME & PRINCIPE",
              "AO": "ANGOLA", "RW": "RWANDA", "BI": "BURUNDI"}

BLOCKS = {
# Chad — 23 tỉnh (ISO 3166-2:TD, gồm Thành phố N'Djamena)
"TD": """
barh-el-gazel|Barh el Gazel||C|camel|Đàn lạc đà trên thảo nguyên Sahel quanh Moussoro|the camel herds of the Sahel around Moussoro
batha|Batha||O|lake|Hồ Fitri|Lake Fitri
borkou|Borkou||C|oasis|Ốc đảo Faya-Largeau|the Faya-Largeau oasis
chari-baguirmi|Chari-Baguirmi||C|river|Sông Chari|the Chari River
ennedi-est|Ennedi-Est||G|cliffs|Cao nguyên sa thạch Ennedi|the sandstone plateau of the Ennedi Massif
ennedi-ouest|Ennedi-Ouest||G|lake|Các hồ Ounianga|the Lakes of Ounianga
guera|Guéra||C|mountains|Khối núi Guéra|the Guéra Massif
hadjer-lamis|Hadjer-Lamis||C|cliffs|Đồi đá Hadjer el Hamis gần hồ Chad|the Hadjer el Hamis rocks
kanem|Kanem||C|dunes|Đồi cát Kanem quanh Mao|the Kanem dunes around Mao
lac|Lac||O|lake|Hồ Chad|Lake Chad
logone-occidental|Logone-Occidental||C|river|Sông Logone ở Moundou|the Logone River at Moundou
logone-oriental|Logone-Oriental||C|forest|Rừng thưa quanh Doba|the woodlands around Doba
mandoul|Mandoul||C|acacia|Thảo nguyên Mandoul quanh Koumra|the Mandoul savanna around Koumra
mayo-kebbi-est|Mayo-Kebbi-Est||O|lake|Hồ Fianga|Lake Fianga
mayo-kebbi-ouest|Mayo-Kebbi-Ouest||C|waterfall|Thác Gauthiot|the Gauthiot Falls
moyen-chari|Moyen-Chari||C|forest|Vườn quốc gia Manda|Manda National Park
ouaddai|Ouaddaï||G|ruins|Tàn tích kinh đô cổ Ouara|the ruins of the old capital Ouara
salamat|Salamat||C|elephant|Đàn voi Vườn quốc gia Zakouma|the elephants of Zakouma National Park
sila|Sila||C|baobab|Cây bao báp quanh Goz Beïda|the baobabs around Goz Beïda
tandjile|Tandjilé||C|rice_field|Ruộng lúa đồng bằng Tandjilé|the rice fields of the Tandjilé plains
tibesti|Tibesti||C|volcano|Núi lửa Emi Koussi|the Emi Koussi volcano
ndjamena|N'Djamena||C|mosque|Đại thánh đường N'Djamena|the Grand Mosque of N'Djamena
wadi-fira|Wadi Fira||C|camel|Lạc đà trên cao nguyên quanh Biltine|camels on the plateau around Biltine
""",
# Cameroon — 10 vùng (tên tiếng Pháp)
"CM": """
adamaoua|Adamaoua||O|lake|Hồ miệng núi lửa Tison gần Ngaoundéré|the Tison crater lake near Ngaoundéré
centre|Centre||C|cathedral|Nhà thờ chính toà Notre-Dame des Victoires ở Yaoundé|Notre-Dame des Victoires Cathedral in Yaoundé
est|Est||G|gorilla|Khu bảo tồn động vật Dja|the Dja Faunal Reserve
extreme-nord|Extrême-Nord||C|giraffe|Hươu cao cổ ở Vườn quốc gia Waza|the giraffes of Waza National Park
littoral|Littoral||O|boat|Cảng Douala trên sông Wouri|the port of Douala on the Wouri River
nord|Nord||C|river|Sông Bénoué ở Vườn quốc gia Bénoué|the Benue River in Bénoué National Park
nord-ouest|Nord-Ouest||C|palace|Cung điện Fon ở Bafut|the Fon's Palace in Bafut
ouest|Ouest||G|royal_palace|Cung điện hoàng gia Foumban|the Royal Palace of Foumban
sud|Sud||O|waterfall|Thác Lobé đổ thẳng ra biển gần Kribi|the Lobé Falls near Kribi
sud-ouest|Sud-Ouest||C|volcano_smoke|Núi lửa Cameroon|Mount Cameroon
""",
# Cộng hòa Trung Phi — 14 tỉnh + 2 tỉnh kinh tế + Bangui = 17 (ISO 3166-2:CF)
"CF": """
bamingui-bangoran|Bamingui-Bangoran||G|elephant|Vườn quốc gia Manovo-Gounda St. Floris|Manovo-Gounda St. Floris National Park
bangui|Bangui||C|cathedral|Nhà thờ chính toà Đức Bà Bangui|Notre-Dame Cathedral of Bangui
basse-kotto|Basse-Kotto||C|waterfall|Thác Kembé trên sông Kotto|the Kembé Falls on the Kotto River
haute-kotto|Haute-Kotto||C|river|Sông Kotto ở Bria|the Kotto River at Bria
haut-mbomou|Haut-Mbomou||C|forest|Rừng xavan khu bảo tồn Chinko|the forest-savanna of the Chinko reserve
kemo|Kémo||C|river|Sông Tomi ở Sibut|the Tomi River at Sibut
lobaye|Lobaye||C|forest|Rừng mưa Lobaye quanh Mbaïki|the Lobaye rainforest around Mbaïki
mambere-kadei|Mambéré-Kadéï||C|church|Nhà thờ chính toà Berbérati|Berbérati Cathedral
mbomou|Mbomou||C|church|Nhà thờ chính toà Bangassou|Bangassou Cathedral
nana-grebizi|Nana-Grébizi||C|acacia|Xavan quanh Kaga-Bandoro|the savanna around Kaga-Bandoro
nana-mambere|Nana-Mambéré||G|standing_stones|Các cự thạch Tazunu ở Bouar|the Tazunu megaliths of Bouar
ombella-mpoko|Ombella-M'Poko||C|waterfall|Thác Boali|the Boali Falls
ouaka|Ouaka||C|river|Sông Ouaka ở Bambari|the Ouaka River at Bambari
ouham|Ouham||C|river|Sông Ouham ở Bossangoa|the Ouham River at Bossangoa
ouham-pende|Ouham-Pendé||C|mountains|Cao nguyên Yadé quanh Bocaranga|the Yadé Massif around Bocaranga
sangha-mbaere|Sangha-Mbaéré||G|gorilla|Khu bảo tồn Dzanga-Sangha|the Dzanga-Sangha reserve
vakaga|Vakaga||C|acacia|Xavan khô quanh Birao|the dry savanna around Birao
""",
# Guinea Xích Đạo — 8 tỉnh (ISO 3166-2:GQ, gồm Djibloho)
"GQ": """
annobon|Annobón||O|island|Đảo núi lửa Annobón|the volcanic island of Annobón
bioko-norte|Bioko Norte||C|cathedral|Nhà thờ chính toà Santa Isabel ở Malabo|Santa Isabel Cathedral in Malabo
bioko-sur|Bioko Sur||O|sea_turtle|Bãi rùa biển Ureca|the sea-turtle beaches of Ureca
centro-sur|Centro Sur||C|forest|Vườn quốc gia Monte Alén|Monte Alén National Park
djibloho|Djibloho||C|skyline|Thành phố mới Ciudad de la Paz|the new city of Ciudad de la Paz
kie-ntem|Kié-Ntem||R|border_gate|Ngã ba biên giới ở Ebebiyín|the tri-border town of Ebebiyín
litoral|Litoral||O|beach|Bờ biển Bata|the Bata seafront
wele-nzas|Wele-Nzas||C|basilica_dome|Vương cung thánh đường Mongomo|the Basilica of Mongomo
""",
# Gabon — 9 tỉnh
"GA": """
estuaire|Estuaire||O|beach|Bãi biển Pointe-Denis|the beach of Pointe-Denis
haut-ogooue|Haut-Ogooué||C|mountains|Cao nguyên Batéké|the Batéké Plateau
moyen-ogooue|Moyen-Ogooué||O|lake|Các hồ Ogooué quanh Lambaréné|the Ogooué lakes around Lambaréné
ngounie|Ngounié||C|forest|Vườn quốc gia Waka|Waka National Park
nyanga|Nyanga||O|sea_turtle|Rùa da ở Vườn quốc gia Mayumba|the leatherback turtles of Mayumba National Park
ogooue-ivindo|Ogooué-Ivindo||G|waterfall|Thác Kongou ở Vườn quốc gia Ivindo|the Kongou Falls in Ivindo National Park
ogooue-lolo|Ogooué-Lolo||G|gorilla|Hệ sinh thái Lopé-Okanda|the Lopé-Okanda ecosystem
ogooue-maritime|Ogooué-Maritime||O|whale_tail|Cá voi lưng gù ngoài khơi Vườn quốc gia Loango|the humpback whales off Loango National Park
woleu-ntem|Woleu-Ntem||C|elephant|Voi rừng ở Vườn quốc gia Minkébé|the forest elephants of Minkébé National Park
""",
# Cộng hòa Congo — 12 département
"CG": """
bouenza|Bouenza||C|waterfall|Thác Bouenza|the Bouenza Falls
brazzaville|Brazzaville||C|cathedral|Vương cung thánh đường Sainte-Anne ở Brazzaville|the Basilica of Sainte-Anne in Brazzaville
cuvette|Cuvette||C|river|Sông Kouyou ở Owando|the Kouyou River at Owando
cuvette-ouest|Cuvette-Ouest||C|gorilla|Vườn quốc gia Odzala-Kokoua|Odzala-Kokoua National Park
kouilou|Kouilou||C|cliffs|Hẻm núi Diosso|the Diosso Gorge
lekoumou|Lékoumou||C|forest|Rừng mưa quanh Sibiti|the rainforest around Sibiti
likouala|Likouala||O|lake|Hồ Télé|Lake Télé
niari|Niari||R|train|Tuyến đường sắt Congo–Đại Tây Dương qua Dolisie|the Congo–Ocean Railway at Dolisie
plateaux|Plateaux||C|mountains|Cao nguyên Batéké|the Batéké Plateaux
pointe-noire|Pointe-Noire||O|beach|Bờ biển Côte Sauvage|the Côte Sauvage beach
pool|Pool||C|waterfall|Thác Loufoulakari|the Loufoulakari Falls
sangha|Sangha||G|elephant|Vườn quốc gia Nouabalé-Ndoki|Nouabalé-Ndoki National Park
""",
# CHDC Congo — 25 tỉnh + Kinshasa = 26
"CD": """
kinshasa|Kinshasa||C|skyline|Đường chân trời Kinshasa bên sông Congo|the Kinshasa skyline on the Congo River
kongo-central|Kongo-Central||C|waterfall|Thác Zongo|the Zongo Falls
kwango|Kwango||C|river|Sông Kwango|the Kwango River
kwilu|Kwilu||C|church|Nhà thờ chính toà Kikwit|Kikwit Cathedral
mai-ndombe|Mai-Ndombe||O|lake|Hồ Mai-Ndombe|Lake Mai-Ndombe
kasai|Kasaï||C|river|Sông Kasai ở Tshikapa|the Kasai River at Tshikapa
kasai-central|Kasaï-Central||O|lake|Hồ Munkamba|Lake Munkamba
kasai-oriental|Kasaï-Oriental||C|cathedral|Nhà thờ chính toà Bonzola ở Mbuji-Mayi|Bonzola Cathedral in Mbuji-Mayi
lomami|Lomami||C|acacia|Thảo nguyên cao nguyên quanh Kabinda|the upland savanna around Kabinda
sankuru|Sankuru||C|river|Sông Sankuru ở Lusambo|the Sankuru River at Lusambo
maniema|Maniema||C|river|Sông Congo (Lualaba) ở Kindu|the Congo (Lualaba) River at Kindu
sud-kivu|Sud-Kivu||G|gorilla|Vườn quốc gia Kahuzi-Biega|Kahuzi-Biega National Park
nord-kivu|Nord-Kivu||G|volcano_smoke|Núi lửa Nyiragongo ở Vườn quốc gia Virunga|Mount Nyiragongo in Virunga National Park
ituri|Ituri||G|forest|Khu bảo tồn động vật hoang dã Okapi|the Okapi Wildlife Reserve
haut-uele|Haut-Uele||G|giraffe|Hươu cao cổ ở Vườn quốc gia Garamba|the giraffes of Garamba National Park
bas-uele|Bas-Uele||C|elephant|Voi rừng khu bảo tồn Bili-Uéré|the forest elephants of the Bili-Uéré reserve
tshopo|Tshopo||C|waterfall|Thác Boyoma ở Kisangani|the Boyoma Falls at Kisangani
mongala|Mongala||C|boat|Tàu sông trên sông Congo ở Lisala|riverboats on the Congo at Lisala
nord-ubangi|Nord-Ubangi||C|river|Sông Ubangi|the Ubangi River
sud-ubangi|Sud-Ubangi||C|forest|Rừng mưa quanh Gemena|the rainforest around Gemena
equateur|Équateur||R|equator|Đường xích đạo đi qua Mbandaka|the equator line at Mbandaka
tshuapa|Tshuapa||G|forest|Vườn quốc gia Salonga|Salonga National Park
tanganyika|Tanganyika||O|lake|Hồ Tanganyika ở Kalemie|Lake Tanganyika at Kalemie
haut-lomami|Haut-Lomami||C|zebra|Ngựa vằn ở Vườn quốc gia Upemba|the zebras of Upemba National Park
lualaba|Lualaba||O|lake|Hồ Nzilo|Lake Nzilo
haut-katanga|Haut-Katanga||C|waterfall|Thác Lofoi ở Vườn quốc gia Kundelungu|the Lofoi Falls in Kundelungu National Park
""",
# São Tomé và Príncipe — 2 đảo
"ST": """
sao-tome|São Tomé||C|mountains|Đỉnh núi kim Pico Cão Grande|the Pico Cão Grande needle
principe|Príncipe||O|island|Khu dự trữ sinh quyển đảo Príncipe|the Príncipe Island Biosphere Reserve
""",
# Angola — 21 tỉnh theo cải cách hành chính 2024 (Lei 14/24, hiệu lực 2025)
"AO": """
bengo|Bengo||O|beach|Bãi biển Barra do Dande|the beach of Barra do Dande
benguela|Benguela||O|beach|Vịnh Baía Azul|Baía Azul bay
bie|Bié||C|mountains|Cao nguyên Bié, đầu nguồn sông Kwanza|the Bié Plateau, source of the Kwanza River
cabinda|Cabinda||C|forest|Rừng Mayombe|the Mayombe Forest
cuando|Cuando||C|elephant|Đàn voi Vườn quốc gia Luengue-Luiana|the elephants of Luengue-Luiana National Park
cubango|Cubango||C|river|Sông Cubango ở Menongue|the Cubango River at Menongue
cuanza-norte|Cuanza Norte||C|forest|Vườn thực vật N'dalatando|the N'dalatando botanical garden
cuanza-sul|Cuanza Sul||C|waterfall|Thác Binga|the Binga Falls
cunene|Cunene||C|acacia|Thảo nguyên Cunene quanh Ondjiva|the Cunene savanna around Ondjiva
huambo|Huambo||C|peak_flag|Đỉnh Morro do Moco|Mount Moco
huila|Huíla||C|cliffs|Vực Tundavala|the Tundavala Gap
icolo-e-bengo|Icolo e Bengo||C|giraffe|Vườn quốc gia Quiçama|Quiçama National Park
luanda|Luanda||C|fort|Pháo đài São Miguel|the Fortress of São Miguel
lunda-norte|Lunda Norte||C|river|Sông Chicapa|the Chicapa River
lunda-sul|Lunda Sul||C|forest|Rừng thưa miombo quanh Saurimo|the miombo woodland around Saurimo
malanje|Malanje||C|waterfall|Thác Kalandula|the Kalandula Falls
moxico|Moxico||R|train|Tuyến đường sắt Benguela qua Luena|the Benguela Railway at Luena
moxico-leste|Moxico Leste||C|river|Sông Zambezi quanh Cazombo|the Zambezi River around Cazombo
namibe|Namibe||C|dunes|Sa mạc Namib ở Vườn quốc gia Iona|the Namib Desert in Iona National Park
uige|Uíge||C|coffee|Đồi cà phê Uíge|the coffee hills of Uíge
zaire|Zaire||G|ruins|Di tích Mbanza Kongo|the Mbanza Kongo heritage site
""",
# Rwanda — 5 tỉnh (Thành phố Kigali + 4 tỉnh, tên Kinyarwanda)
"RW": """
kigali|Kigali||C|skyline|Đường chân trời đồi Kigali|the hilltop skyline of Kigali
iburasirazuba|Iburasirazuba||C|giraffe|Hươu cao cổ ở Vườn quốc gia Akagera|the giraffes of Akagera National Park
amajyaruguru|Amajyaruguru||C|gorilla|Khỉ đột núi ở Vườn quốc gia Núi lửa|the mountain gorillas of Volcanoes National Park
iburengerazuba|Iburengerazuba||O|lake|Hồ Kivu|Lake Kivu
amajyepfo|Amajyepfo||C|royal_palace|Cung điện hoàng gia Nyanza|the King's Palace in Nyanza
""",
# Burundi — 18 tỉnh (ISO 3166-2:BI)
"BI": """
bubanza|Bubanza||C|river|Sông Mpanda trên đồng bằng Imbo|the Mpanda River on the Imbo plain
bujumbura-mairie|Bujumbura Mairie||O|lake|Bờ hồ Tanganyika ở Bujumbura|the Lake Tanganyika shore at Bujumbura
bujumbura-rural|Bujumbura Rural||C|monument|Tảng đá Livingstone–Stanley ở Mugere|the Livingstone–Stanley stone at Mugere
bururi|Bururi||R|pyramids|Kim tự tháp đánh dấu nguồn sông Nile ở Rutovu|the Source of the Nile pyramid at Rutovu
cankuzo|Cankuzo||C|acacia|Thảo nguyên Vườn quốc gia Ruvubu|the savanna of Ruvubu National Park
cibitoke|Cibitoke||C|forest|Rừng mưa Vườn quốc gia Kibira|the Kibira National Park rainforest
gitega|Gitega||C|cathedral|Nhà thờ chính toà Gitega|Gitega Cathedral
karuzi|Karuzi||C|rice_terrace|Đồi bậc thang Karuzi|the terraced hills of Karuzi
kayanza|Kayanza||C|tea_hills|Đồi chè Rwegura|the Rwegura tea hills
kirundo|Kirundo||O|lake|Hồ Rweru và các hồ chim phía bắc|Lake Rweru and the northern bird lakes
makamba|Makamba||O|beach|Bờ hồ Tanganyika ở Nyanza-Lac|the Lake Tanganyika shore at Nyanza-Lac
muramvya|Muramvya||C|mountains|Đồi cố đô hoàng gia Muramvya|the royal hills of Muramvya
muyinga|Muyinga||C|rice_field|Ruộng lúa vùng trũng Muyinga|the lowland rice fields of Muyinga
mwaro|Mwaro||C|pine_hills|Đồi núi cao nguyên trung tâm ở Mwaro|the central highland hills of Mwaro
ngozi|Ngozi||C|coffee|Đồi cà phê Ngozi|the coffee hills of Ngozi
rumonge|Rumonge||C|forest|Khu bảo tồn rừng Kigwena|the Kigwena forest reserve
rutana|Rutana||C|waterfall|Thác Karera|the Karera Falls
ruyigi|Ruyigi||C|river|Thung lũng sông Ruvubu|the Ruvubu River valley
""",
}
