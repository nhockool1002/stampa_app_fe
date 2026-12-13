# Đông Phi & các đảo Ấn Độ Dương: Kenya, Uganda, Tanzania, Malawi, Madagascar, Comoros, Mauritius, Seychelles, Lãnh thổ Ấn Độ Dương thuộc Anh
# Uganda dùng 4 vùng (không dùng 135 district); Seychelles dùng đảo/nhóm đảo chính (không dùng 26 district); IO dùng 2 địa danh thiên nhiên.
REGION = {cc: "AFE" for cc in ("KE", "UG", "TZ", "MW", "MG", "KM", "MU", "SC", "IO")}
COUNTRIES = {
    "KE": dict(name="KENYA", en="Kenya", native="", icon="lion", lm_vi="Khu bảo tồn Maasai Mara", lm_en="the Maasai Mara National Reserve"),
    "UG": dict(name="UGANDA", en="Uganda", native="", icon="waterfall", lm_vi="Thác Murchison trên sông Nile", lm_en="Murchison Falls on the Nile"),
    "TZ": dict(name="TANZANIA", en="Tanzania", native="", icon="kilimanjaro", lm_vi="Núi Kilimanjaro", lm_en="Mount Kilimanjaro"),
    "MW": dict(name="MALAWI", en="Malawi", native="", icon="lake", lm_vi="Hồ Malawi", lm_en="Lake Malawi"),
    "MG": dict(name="MADAGASCAR", en="Madagascar", native="", icon="baobab", lm_vi="Đại lộ Bao báp", lm_en="the Avenue of the Baobabs"),
    "KM": dict(name="COMOROS", en="Comoros", native="", icon="volcano_smoke", lm_vi="Núi lửa Karthala", lm_en="Mount Karthala"),
    "MU": dict(name="MAURITIUS", en="Mauritius", native="", icon="mountains", lm_vi="Núi Le Morne Brabant", lm_en="Le Morne Brabant"),
    "SC": dict(name="SEYCHELLES", en="Seychelles", native="", icon="coconut", lm_vi="Dừa biển coco de mer ở Vallée de Mai", lm_en="the coco de mer palms of the Vallée de Mai"),
    "IO": dict(name="BRITISH INDIAN OCEAN TERRITORY", en="British Indian Ocean Territory", native="", icon="island", lm_vi="Quần đảo san hô Chagos", lm_en="the Chagos Archipelago atolls"),
}
COUNTRY_EN = {"KE": "KENYA", "UG": "UGANDA", "TZ": "TANZANIA", "MW": "MALAWI", "MG": "MADAGASCAR", "KM": "COMOROS",
              "MU": "MAURITIUS", "SC": "SEYCHELLES", "IO": "BRITISH INDIAN OCEAN TERRITORY"}
BLOCKS = {
"KE": """
mombasa|Mombasa||G|fort|Pháo đài Jesus|Fort Jesus
kwale|Kwale||O|beach|Bãi biển Diani|Diani Beach
kilifi|Kilifi||G|ruins|Tàn tích thành cổ Gede|the Gede Ruins
tana-river|Tana River||C|river|Sông Tana và khu bảo tồn linh trưởng|the Tana River and its primate reserve
lamu|Lamu||G|dhow|Phố cổ Lamu và thuyền buồm dhow|Lamu Old Town and its dhows
taita-taveta|Taita-Taveta||C|elephant|Voi đỏ ở Vườn quốc gia Tsavo|the red elephants of Tsavo
garissa|Garissa||C|acacia|Khu bảo tồn quốc gia Arawale|the Arawale National Reserve
wajir|Wajir||C|camel|Đàn lạc đà trên vùng bán hoang mạc Wajir|camel herds on the Wajir plains
mandera|Mandera||C|camel|Vườn quốc gia Malka Mari bên sông Daua|Malka Mari National Park on the Daua River
marsabit|Marsabit||C|volcano|Hồ miệng núi lửa Paradise ở núi Marsabit|Lake Paradise in the Marsabit crater
isiolo|Isiolo||C|zebra|Ngựa vằn Grevy ở Buffalo Springs|the Grevy's zebras of Buffalo Springs
meru|Meru||C|lion|Vườn quốc gia Meru|Meru National Park
tharaka-nithi|Tharaka-Nithi||C|forest|Rừng núi Kenya trên tuyến Chogoria|the Mount Kenya forest on the Chogoria route
embu|Embu||C|elephant|Khu bảo tồn quốc gia Mwea|the Mwea National Reserve
kitui|Kitui||C|baobab|Cây bao báp vùng Nam Kitui|the baobabs of South Kitui
machakos|Machakos||C|cliffs|Vách đá đồi Lukenya|the Lukenya Hills cliffs
makueni|Makueni||C|mountains|Đồi Chyulu|the Chyulu Hills
nyandarua|Nyandarua||C|lake|Hồ Ol Bolossat|Lake Ol Bolossat
nyeri|Nyeri||G|mountains|Núi Kenya|Mount Kenya
kirinyaga|Kirinyaga||C|rice_field|Cánh đồng lúa Mwea|the Mwea rice fields
muranga|Murang'a||C|coffee|Đồi cà phê Murang'a|the coffee hills of Murang'a
kiambu|Kiambu||C|waterfall|Thác Fourteen Falls ở Thika|Fourteen Falls near Thika
turkana|Turkana||G|lake|Hồ Turkana|Lake Turkana
west-pokot|West Pokot||C|canyon|Hẻm núi Turkwel|the Turkwel Gorge
samburu|Samburu||C|giraffe|Hươu cao cổ lưới ở Khu bảo tồn Samburu|the reticulated giraffes of Samburu
trans-nzoia|Trans Nzoia||C|cave|Hang Kitum ở Vườn quốc gia núi Elgon|Kitum Cave in Mount Elgon National Park
uasin-gishu|Uasin Gishu||C|pine_hills|Cao nguyên Uasin Gishu quanh Eldoret|the Uasin Gishu plateau around Eldoret
elgeyo-marakwet|Elgeyo-Marakwet||C|cliffs|Thung lũng Kerio nhìn từ vách Iten|the Kerio Valley from the Iten escarpment
nandi|Nandi||C|tea_hills|Đồi chè Nandi Hills|the tea estates of Nandi Hills
baringo|Baringo||G|geyser|Mạch phun nước nóng hồ Bogoria|the geysers of Lake Bogoria
laikipia|Laikipia||C|waterfall|Thác Thomson ở Nyahururu|Thomson's Falls in Nyahururu
nakuru|Nakuru||G|flamingo|Hồng hạc hồ Nakuru|the flamingos of Lake Nakuru
narok|Narok||C|lion|Khu bảo tồn Maasai Mara|the Maasai Mara National Reserve
kajiado|Kajiado||C|kilimanjaro|Vườn quốc gia Amboseli nhìn ra núi Kilimanjaro|Amboseli National Park beneath Kilimanjaro
kericho|Kericho||C|tea_hills|Đồi chè Kericho|the tea plantations of Kericho
bomet|Bomet||C|river|Sông Mara|the Mara River
kakamega|Kakamega||C|forest|Rừng mưa Kakamega|the Kakamega Rainforest
vihiga|Vihiga||C|pine_hills|Đồi Maragoli|the Maragoli Hills
bungoma|Bungoma||C|volcano|Núi Elgon|Mount Elgon
busia|Busia||O|boat|Thuyền đánh cá hồ Victoria ở Port Victoria|fishing boats on Lake Victoria at Port Victoria
siaya|Siaya||O|island|Đảo Mageta trên hồ Victoria|Mageta Island on Lake Victoria
kisumu|Kisumu||O|lake|Vịnh Winam của hồ Victoria|the Winam Gulf of Lake Victoria
homa-bay|Homa Bay||C|acacia|Vườn quốc gia Ruma|Ruma National Park
migori|Migori||G|ruins|Tường đá cổ Thimlich Ohinga|the Thimlich Ohinga stone enclosures
kisii|Kisii||C|vase|Đồ chạm đá xà phòng Tabaka|the Tabaka soapstone carvings
nyamira|Nyamira||C|mountains|Dãy đồi Manga|the Manga Ridge
nairobi|Nairobi||C|skyline|Vườn quốc gia Nairobi bên đường chân trời thành phố|Nairobi National Park against the city skyline
""",
"UG": """
central|Central||O|island|Quần đảo Ssese trên hồ Victoria|the Ssese Islands on Lake Victoria
eastern|Eastern||C|river|Nguồn sông Nile ở Jinja|the source of the Nile at Jinja
northern|Northern||C|acacia|Vườn quốc gia Thung lũng Kidepo|Kidepo Valley National Park
western|Western||G|gorilla|Khỉ đột núi ở Vườn quốc gia Bwindi|the mountain gorillas of Bwindi Impenetrable National Park
""",
"TZ": """
arusha|Arusha||G|lion|Miệng núi lửa Ngorongoro|the Ngorongoro Crater
dar-es-salaam|Dar es Salaam||O|dhow|Thuyền dhow ở chợ cá Kivukoni|dhows at the Kivukoni fish market
dodoma|Dodoma||C|vineyard|Vườn nho Dodoma|the vineyards of Dodoma
geita|Geita||O|island|Vườn quốc gia đảo Rubondo|Rubondo Island National Park
iringa|Iringa||C|elephant|Vườn quốc gia Ruaha|Ruaha National Park
kagera|Kagera||C|coffee|Đồi cà phê Bukoba|the coffee hills of Bukoba
katavi|Katavi||C|acacia|Vườn quốc gia Katavi|Katavi National Park
kigoma|Kigoma||O|lake|Hồ Tanganyika và Vườn quốc gia Gombe|Lake Tanganyika and Gombe Stream National Park
kilimanjaro|Kilimanjaro||G|kilimanjaro|Núi Kilimanjaro|Mount Kilimanjaro
lindi|Lindi||G|ruins|Tàn tích Kilwa Kisiwani|the ruins of Kilwa Kisiwani
manyara|Manyara||C|baobab|Cây bao báp ở Vườn quốc gia Tarangire|the baobabs of Tarangire National Park
mara|Mara||G|zebra|Cuộc đại di cư ở Serengeti|the Great Migration in the Serengeti
mbeya|Mbeya||C|volcano|Núi lửa Rungwe|Mount Rungwe
morogoro|Morogoro||C|waterfall|Thác Sanje ở Vườn quốc gia núi Udzungwa|Sanje Falls in the Udzungwa Mountains
mtwara|Mtwara||O|beach|Công viên biển vịnh Mnazi|the Mnazi Bay marine park
mwanza|Mwanza||O|lake|Tảng đá Bismarck trên hồ Victoria|Bismarck Rock on Lake Victoria
njombe|Njombe||C|pine_hills|Cao nguyên Kitulo|the Kitulo Plateau
kaskazini-pemba|Kaskazini Pemba||C|forest|Rừng Ngezi|the Ngezi Forest
kusini-pemba|Kusini Pemba||O|island|Đảo Misali|Misali Island
pwani|Pwani||O|whale_shark|Cá mập voi quanh đảo Mafia|the whale sharks of Mafia Island
rukwa|Rukwa||C|waterfall|Thác Kalambo|Kalambo Falls
ruvuma|Ruvuma||O|beach|Vịnh Mbamba bên hồ Nyasa|Mbamba Bay on Lake Nyasa
shinyanga|Shinyanga||C|mountains|Những khối đá granit quanh Shinyanga|the granite outcrops of Shinyanga
simiyu|Simiyu||C|giraffe|Khu bảo tồn Maswa|the Maswa Game Reserve
singida|Singida||C|lake|Hồ Singidani|Lake Singidani
songwe|Songwe||C|coffee|Đồi cà phê Mbozi|the coffee hills of Mbozi
tabora|Tabora||C|forest|Rừng miombo Ugalla|the miombo woodlands of Ugalla
tanga|Tanga||C|cave|Hang Amboni|the Amboni Caves
kaskazini-unguja|Kaskazini Unguja||O|beach|Bãi biển Nungwi|Nungwi Beach
kusini-unguja|Kusini Unguja||O|dolphin|Cá heo ở Kizimkazi|the dolphins of Kizimkazi
mjini-magharibi|Mjini Magharibi||G|colonial_house|Phố cổ Stone Town|Stone Town
""",
"MW": """
chitipa|Chitipa||C|coffee|Đồi cà phê Misuku|the Misuku coffee hills
karonga|Karonga||O|beach|Bờ hồ Malawi ở Karonga|the Lake Malawi shore at Karonga
likoma|Likoma||G|cathedral|Nhà thờ chính toà St Peter trên đảo Likoma|St Peter's Cathedral on Likoma Island
mzimba|Mzimba||C|pine_hills|Rừng thông Viphya|the Viphya pine forests
nkhata-bay|Nkhata Bay||O|beach|Vịnh Nkhata|Nkhata Bay
rumphi|Rumphi||C|zebra|Cao nguyên Nyika|the Nyika Plateau
dedza|Dedza||G|cave|Tranh đá Chongoni|the Chongoni rock art
dowa|Dowa||C|cliffs|Những đồi đá granit ở Dowa|the granite hills of Dowa
kasungu|Kasungu||C|elephant|Vườn quốc gia Kasungu|Kasungu National Park
lilongwe|Lilongwe||C|forest|Rừng Dzalanyama|the Dzalanyama Forest
mchinji|Mchinji||R|border_gate|Cửa khẩu Mchinji|the Mchinji border crossing
nkhotakota|Nkhotakota||C|elephant|Khu bảo tồn động vật Nkhotakota|the Nkhotakota Wildlife Reserve
ntcheu|Ntcheu||C|pine_hills|Dãy núi Kirk|the Kirk Range
ntchisi|Ntchisi||C|forest|Rừng nguyên sinh Ntchisi|the Ntchisi Forest Reserve
salima|Salima||O|beach|Vịnh Senga|Senga Bay
balaka|Balaka||C|baobab|Cây bao báp vùng Balaka|the baobabs of Balaka
blantyre|Blantyre||C|church|Nhà thờ St Michael and All Angels|St Michael and All Angels Church
chikwawa|Chikwawa||C|lion|Khu bảo tồn Majete|the Majete Wildlife Reserve
chiradzulu|Chiradzulu||C|mountains|Núi Chiradzulu|Chiradzulu Mountain
machinga|Machinga||C|river|Sông Shire ở Vườn quốc gia Liwonde|the Shire River in Liwonde National Park
mangochi|Mangochi||G|lake|Vườn quốc gia hồ Malawi ở mũi Maclear|Lake Malawi National Park at Cape Maclear
mulanje|Mulanje||C|mountains|Núi Mulanje|Mount Mulanje
mwanza|Mwanza||R|border_gate|Cửa khẩu Mwanza|the Mwanza border crossing
neno|Neno||C|river|Sông Mwanza qua vùng đồi Neno|the Mwanza River through the Neno hills
nsanje|Nsanje||C|lake|Đầm lầy Voi trên sông Shire|the Elephant Marsh on the Shire River
phalombe|Phalombe||O|boat|Thuyền đánh cá trên hồ Chilwa|fishing boats on Lake Chilwa
thyolo|Thyolo||C|tea_hills|Đồi chè Thyolo|the tea estates of Thyolo
zomba|Zomba||C|waterfall|Thác Mandala trên cao nguyên Zomba|Mandala Falls on the Zomba Plateau
""",
"MG": """
diana|Diana||O|island|Đảo Nosy Be|Nosy Be
sava|Sava||G|forest|Vườn quốc gia Marojejy|Marojejy National Park
itasy|Itasy||C|geyser|Mạch phun nước nóng Analavory|the Analavory geysers
analamanga|Analamanga||G|palace|Đồi hoàng gia Ambohimanga|the Royal Hill of Ambohimanga
vakinankaratra|Vakinankaratra||C|lake|Hồ miệng núi lửa Tritriva|Lake Tritriva
bongolava|Bongolava||C|mountains|Cao nguyên đồng cỏ Bongolava|the Bongolava grassland plateau
sofia|Sofia||C|river|Sông Sofia|the Sofia River
boeny|Boeny||C|lemur|Vườn quốc gia Ankarafantsika|Ankarafantsika National Park
betsiboka|Betsiboka||O|river|Cửa sông Betsiboka đỏ|the red Betsiboka estuary
melaky|Melaky||G|cliffs|Rừng đá Tsingy de Bemaraha|the Tsingy de Bemaraha
alaotra-mangoro|Alaotra-Mangoro||C|forest|Rừng mưa Andasibe-Mantadia|the Andasibe-Mantadia rainforest
atsinanana|Atsinanana||O|boat|Kênh Pangalanes|the Pangalanes Canal
analanjirofo|Analanjirofo||O|whale_tail|Cá voi lưng gù ở đảo Sainte-Marie|the humpback whales of Île Sainte-Marie
amoron-i-mania|Amoron'i Mania||C|rice_terrace|Ruộng bậc thang quanh Ambositra|the rice terraces around Ambositra
haute-matsiatra|Haute Matsiatra||C|tea_hills|Đồi chè Sahambavy|the Sahambavy tea estate
vatovavy|Vatovavy||G|waterfall|Vườn quốc gia Ranomafana|Ranomafana National Park
fitovinany|Fitovinany||C|train|Tuyến tàu Fianarantsoa – Manakara|the Fianarantsoa – Manakara railway
atsimo-atsinanana|Atsimo-Atsinanana||O|beach|Bờ biển Farafangana|the Farafangana coast
ihorombe|Ihorombe||C|canyon|Hẻm núi Vườn quốc gia Isalo|the canyons of Isalo National Park
menabe|Menabe||C|baobab|Đại lộ Bao báp|the Avenue of the Baobabs
atsimo-andrefana|Atsimo-Andrefana||O|island|Đảo Nosy Ve ngoài khơi Anakao|Nosy Ve off Anakao
androy|Androy||C|tortoise|Rùa sao ở khu bảo tồn mũi Sainte-Marie|the radiated tortoises of Cap Sainte-Marie
anosy|Anosy||C|lemur|Vượn cáo đuôi khoang ở Berenty|the ring-tailed lemurs of Berenty
""",
"KM": """
ngazidja|Ngazidja||C|volcano_smoke|Núi lửa Karthala|Mount Karthala
ndzuwani|Ndzuwani||C|waterfall|Thác Dziancoundré|the Dziancoundré Waterfall
mwali|Mwali||O|sea_turtle|Rùa biển ở Công viên quốc gia Mohéli|the sea turtles of Mohéli National Park
""",
"MU": """
black-river|Black River||G|mountains|Núi Le Morne Brabant|Le Morne Brabant
flacq|Flacq||O|island|Đảo Île aux Cerfs|Île aux Cerfs
grand-port|Grand Port||O|beach|Công viên biển Blue Bay|the Blue Bay Marine Park
moka|Moka||C|colonial_house|Nhà thuộc địa Eureka|the Eureka colonial house
pamplemousses|Pamplemousses||C|lotus|Vườn thực vật Sir Seewoosagur Ramgoolam|the Sir Seewoosagur Ramgoolam Botanical Garden
plaines-wilhems|Plaines Wilhems||C|volcano|Miệng núi lửa Trou aux Cerfs|the Trou aux Cerfs crater
port-louis|Port Louis||G|ruins|Di tích Aapravasi Ghat|the Aapravasi Ghat
riviere-du-rempart|Rivière du Rempart||C|church|Nhà thờ mái đỏ Cap Malheureux|the red-roofed church of Cap Malheureux
savanne|Savanne||C|lake|Hồ thiêng Grand Bassin|the sacred lake of Grand Bassin
rodrigues|Rodrigues||C|tortoise|Khu bảo tồn rùa François Leguat|the François Leguat Tortoise Reserve
agalega|Agaléga||O|coconut|Rừng dừa trên đảo Agaléga|the coconut groves of Agaléga
cargados-carajos|Cargados Carajos||O|island|Đảo san hô Saint Brandon|the Saint Brandon atoll
""",
"SC": """
mahe|Mahé||C|clock_tower|Tháp đồng hồ Victoria|the Victoria Clock Tower
praslin|Praslin||G|coconut|Dừa biển coco de mer ở Vallée de Mai|the coco de mer palms of the Vallée de Mai
la-digue|La Digue||O|beach|Bãi biển Anse Source d'Argent|Anse Source d'Argent
silhouette|Silhouette||C|mountains|Núi Dauban ở Vườn quốc gia Silhouette|Mont Dauban in Silhouette National Park
amirantes|Amirantes||O|sea_turtle|Rùa biển ở đảo san hô St Joseph|the sea turtles of St Joseph Atoll
alphonse|Alphonse||O|island|Phá san hô đảo Alphonse|the lagoon of Alphonse Island
farquhar|Farquhar||O|palm_hut|Đảo san hô Farquhar|Farquhar Atoll
aldabra|Aldabra||G|tortoise|Rùa khổng lồ đảo san hô Aldabra|the giant tortoises of Aldabra Atoll
""",
"IO": """
chagos|Chagos||O|sea_turtle|Khu bảo tồn biển Chagos|the Chagos marine reserve
diego-garcia|Diego Garcia||O|island|Phá san hô Diego Garcia|the Diego Garcia lagoon
""",
}
