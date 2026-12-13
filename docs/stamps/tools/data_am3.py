# Caribe (Đại Antilles, Tiểu Antilles, Bahamas) + các lãnh thổ Anh / Hà Lan ở Caribe — toàn bộ chữ Latin, native để trống
REGION = "AMC"
COUNTRIES = {
    "CU": dict(name="CUBA", en="Cuba", native="", icon="classic_car", lm_vi="Phố cổ La Habana", lm_en="Old Havana"),
    "JM": dict(name="JAMAICA", en="Jamaica", native="", icon="waterfall", lm_vi="Thác Dunn's River", lm_en="Dunn's River Falls"),
    "HT": dict(name="HAITI", en="Haiti", native="", icon="fort", lm_vi="Thành Citadelle Laferrière", lm_en="the Citadelle Laferrière"),
    "DO": dict(name="DOMINICAN REPUBLIC", en="Dominican Republic", native="", icon="cathedral", lm_vi="Khu thuộc địa Santo Domingo", lm_en="the Colonial City of Santo Domingo"),
    "BS": dict(name="BAHAMAS", en="Bahamas", native="", icon="island", lm_vi="Quần đảo Exuma", lm_en="the Exuma Cays"),
    "TT": dict(name="TRINIDAD AND TOBAGO", en="Trinidad and Tobago", native="", icon="palm_hut", lm_vi="Bãi Pigeon Point ở Tobago", lm_en="Pigeon Point on Tobago"),
    "BB": dict(name="BARBADOS", en="Barbados", native="", icon="beach", lm_vi="Bãi biển Crane", lm_en="Crane Beach"),
    "GD": dict(name="GRENADA", en="Grenada", native="", icon="beach", lm_vi="Bãi biển Grand Anse", lm_en="Grand Anse Beach"),
    "LC": dict(name="SAINT LUCIA", en="Saint Lucia", native="", icon="mountains", lm_vi="Hai đỉnh núi Pitons", lm_en="the Pitons"),
    "VC": dict(name="SAINT VINCENT", en="Saint Vincent and the Grenadines", native="", icon="island", lm_vi="Quần đảo Tobago Cays", lm_en="the Tobago Cays"),
    "AG": dict(name="ANTIGUA AND BARBUDA", en="Antigua and Barbuda", native="", icon="colonial_house", lm_vi="Xưởng tàu Nelson's Dockyard", lm_en="Nelson's Dockyard"),
    "DM": dict(name="DOMINICA", en="Dominica", native="", icon="waterfall", lm_vi="Thác Trafalgar", lm_en="Trafalgar Falls"),
    "KN": dict(name="SAINT KITTS AND NEVIS", en="Saint Kitts and Nevis", native="", icon="fort", lm_vi="Pháo đài Brimstone Hill", lm_en="Brimstone Hill Fortress"),
    "VG": dict(name="BRITISH VIRGIN ISLANDS", en="British Virgin Islands", native="", icon="cave", lm_vi="Bãi đá The Baths", lm_en="The Baths"),
    "AI": dict(name="ANGUILLA", en="Anguilla", native="", icon="beach", lm_vi="Vịnh Shoal Bay", lm_en="Shoal Bay"),
    "MS": dict(name="MONTSERRAT", en="Montserrat", native="", icon="volcano_smoke", lm_vi="Núi lửa Soufrière Hills", lm_en="the Soufrière Hills volcano"),
    "KY": dict(name="CAYMAN ISLANDS", en="Cayman Islands", native="", icon="beach", lm_vi="Bãi biển Seven Mile", lm_en="Seven Mile Beach"),
    "TC": dict(name="TURKS AND CAICOS", en="Turks and Caicos Islands", native="", icon="beach", lm_vi="Bãi biển Grace Bay", lm_en="Grace Bay Beach"),
    "AW": dict(name="ARUBA", en="Aruba", native="", icon="beach", lm_vi="Bãi biển Eagle Beach", lm_en="Eagle Beach"),
    "CW": dict(name="CURACAO", en="Curaçao", native="", icon="gabled_houses", lm_vi="Phố cổ Willemstad", lm_en="historic Willemstad"),
    "SX": dict(name="SINT MAARTEN", en="Sint Maarten", native="", icon="beach", lm_vi="Bãi biển Maho", lm_en="Maho Beach"),
    "BQ": dict(name="CARIBBEAN NETHERLANDS", en="Caribbean Netherlands", native="", icon="flamingo", lm_vi="Hồng hạc Bonaire", lm_en="the flamingos of Bonaire"),
}
COUNTRY_EN = {
    "CU": "CUBA", "JM": "JAMAICA", "HT": "HAITI", "DO": "DOMINICAN REP.", "BS": "BAHAMAS", "TT": "TRINIDAD & TOBAGO",
    "BB": "BARBADOS", "GD": "GRENADA", "LC": "SAINT LUCIA", "VC": "ST VINCENT & GRENADINES", "AG": "ANTIGUA & BARBUDA",
    "DM": "DOMINICA", "KN": "ST KITTS & NEVIS", "VG": "BRITISH VIRGIN IS.", "AI": "ANGUILLA", "MS": "MONTSERRAT",
    "KY": "CAYMAN ISLANDS", "TC": "TURKS & CAICOS", "AW": "ARUBA", "CW": "CURACAO", "SX": "SINT MAARTEN", "BQ": "CARIBBEAN NETHERLANDS",
}
BLOCKS = {
"CU": """
pinar-del-rio|Pinar del Río||G|mountains|Thung lũng Viñales|the Viñales Valley
artemisa|Artemisa||C|waterfall|Thác Soroa|the Soroa waterfall
la-habana|La Habana||G|classic_car|Phố cổ La Habana và xe cổ|Old Havana and its classic cars
mayabeque|Mayabeque||O|palm_hut|Bãi biển Jibacoa|Jibacoa beach
matanzas|Matanzas||O|beach|Bãi biển Varadero|Varadero beach
cienfuegos|Cienfuegos||G|palace|Trung tâm lịch sử Cienfuegos và Palacio de Valle|historic Cienfuegos and the Palacio de Valle
villa-clara|Villa Clara||O|island|Đảo Cayo Santa María|Cayo Santa María
sancti-spiritus|Sancti Spíritus||G|colonial_house|Phố cổ Trinidad và thung lũng Los Ingenios|Trinidad and the Valley de los Ingenios
ciego-de-avila|Ciego de Ávila||O|flamingo|Hồng hạc đảo Cayo Coco|the flamingos of Cayo Coco
camaguey|Camagüey||G|jar|Phố cổ Camagüey với chum đất tinajón|historic Camagüey and its tinajón jars
las-tunas|Las Tunas||O|coconut|Bãi biển Covarrubias|Covarrubias beach
holguin|Holguín||O|beach|Bãi biển Guardalavaca|Guardalavaca beach
granma|Granma||R|lighthouse|Hải đăng mũi Cabo Cruz|the Cabo Cruz lighthouse
santiago-de-cuba|Santiago de Cuba||G|fort|Pháo đài San Pedro de la Roca|the Castillo de San Pedro de la Roca
guantanamo|Guantánamo||G|forest|Vườn quốc gia Alejandro de Humboldt|Alejandro de Humboldt National Park
isla-de-la-juventud|Isla de la Juventud||O|sea_turtle|Rạn san hô Punta Francés|the reefs of Punta Francés
""",
"JM": """
kingston|Kingston||C|fort|Thị trấn cổ Port Royal|historic Port Royal
saint-andrew|Saint Andrew||C|coffee|Đồi cà phê Blue Mountain|the Blue Mountain coffee hills
saint-thomas|Saint Thomas||R|lighthouse|Hải đăng Morant Point|the Morant Point lighthouse
portland|Portland||O|lake|Đầm Blue Lagoon ở Port Antonio|the Blue Lagoon near Port Antonio
saint-mary|Saint Mary||C|colonial_house|Biệt thự Firefly nhìn ra vịnh|the Firefly estate above the coast
saint-ann|Saint Ann||C|waterfall|Thác Dunn's River|Dunn's River Falls
trelawny|Trelawny||C|river|Bè tre trên sông Martha Brae|bamboo rafting on the Martha Brae River
saint-james|Saint James||O|beach|Bãi biển Doctor's Cave ở Montego Bay|Doctor's Cave Beach in Montego Bay
hanover|Hanover||C|clock_tower|Tháp đồng hồ toà án Lucea|the Lucea courthouse clock tower
westmoreland|Westmoreland||O|cliffs|Vách đá Negril|the cliffs of Negril
saint-elizabeth|Saint Elizabeth||O|palm_hut|Quán Pelican Bar giữa biển|the Pelican Bar out at sea
manchester|Manchester||C|pine_hills|Thị trấn đồi Mandeville|the hill town of Mandeville
clarendon|Clarendon||C|onsen|Suối khoáng Milk River|the Milk River mineral baths
saint-catherine|Saint Catherine||G|cathedral|Nhà thờ chính toà Spanish Town|the cathedral of Spanish Town
""",
"HT": """
nord|Nord||G|fort|Thành Citadelle Laferrière|the Citadelle Laferrière
nord-est|Nord-Est||O|boat|Vịnh Fort-Liberté|Fort-Liberté Bay
nord-ouest|Nord-Ouest||O|island|Đảo Tortue|Tortuga Island
artibonite|Artibonite||C|rice_field|Đồng lúa thung lũng Artibonite|the rice fields of the Artibonite Valley
centre|Centre||C|waterfall|Thác Saut-d'Eau|the Saut-d'Eau waterfall
ouest|Ouest||C|clock_tower|Chợ Sắt Port-au-Prince|the Iron Market of Port-au-Prince
sud-est|Sud-Est||C|colonial_house|Phố cổ Jacmel|historic Jacmel
sud|Sud||O|palm_hut|Đảo Île-à-Vache|Île-à-Vache
grand-anse|Grand'Anse||O|beach|Bãi biển Anse d'Azur ở Jérémie|Anse d'Azur beach near Jérémie
nippes|Nippes||C|lake|Hồ Miragoâne|Lake Miragoâne
""",
"DO": """
distrito-nacional|Distrito Nacional||G|cathedral|Nhà thờ Primada trong Khu thuộc địa|the Primate Cathedral in the Colonial City
azua|Azua||C|cactus|Rừng khô xương rồng Azua|the cactus dry forest of Azua
bahoruco|Bahoruco||C|vineyard|Vườn nho Neiba|the vineyards of Neiba
barahona|Barahona||O|beach|Bãi biển Los Patos|Los Patos beach
dajabon|Dajabón||R|border_gate|Chợ biên giới Dajabón|the Dajabón border market
duarte|Duarte||C|river|Đồng bằng sông Yuna|the lower Yuna River
elias-pina|Elías Piña||C|mountains|Dãy núi Sierra de Neiba|the Sierra de Neiba
el-seibo|El Seibo||O|beach|Bãi biển Playa Esmeralda ở Miches|Playa Esmeralda in Miches
espaillat|Espaillat||C|church|Nhà thờ Sagrado Corazón ở Moca|the Sagrado Corazón church in Moca
hato-mayor|Hato Mayor||O|karst_bay|Vườn quốc gia Los Haitises|Los Haitises National Park
hermanas-mirabal|Hermanas Mirabal||C|forest|Rừng núi Cordillera Septentrional|the forests of the Cordillera Septentrional
independencia|Independencia||O|lake|Hồ nước mặn Enriquillo|Lake Enriquillo
la-altagracia|La Altagracia||O|palm_hut|Bãi biển Punta Cana|the beaches of Punta Cana
la-romana|La Romana||C|colonial_house|Làng nghệ sĩ Altos de Chavón|Altos de Chavón
la-vega|La Vega||R|peak_flag|Đỉnh Pico Duarte|Pico Duarte
maria-trinidad-sanchez|María Trinidad Sánchez||O|cliffs|Mũi Cabo Francés Viejo|Cabo Francés Viejo
monsenor-nouel|Monseñor Nouel||C|waterfall|Thác Salto de Jima|the Salto de Jima
monte-cristi|Monte Cristi||O|table_mountain|Núi đỉnh bằng El Morro|El Morro
monte-plata|Monte Plata||C|waterfall|Thác Salto Alto ở Bayaguana|the Salto Alto falls near Bayaguana
pedernales|Pedernales||O|beach|Bãi biển Bahía de las Águilas|Bahía de las Águilas
peravia|Peravia||C|dunes|Đồi cát Baní|the Baní sand dunes
puerto-plata|Puerto Plata||C|cable_car|Cáp treo lên núi Isabel de Torres|the cable car up Mount Isabel de Torres
samana|Samaná||O|whale_tail|Cá voi lưng gù vịnh Samaná|the humpback whales of Samaná Bay
san-cristobal|San Cristóbal||C|cave|Hang động Pomier|the Pomier Caves
san-jose-de-ocoa|San José de Ocoa||C|pine_hills|Rừng thông Vườn quốc gia Valle Nuevo|the pine forests of Valle Nuevo National Park
san-juan|San Juan||C|standing_stones|Vòng đá Corral de los Indios|the Corral de los Indios stone circle
san-pedro-de-macoris|San Pedro de Macorís||O|beach|Bãi biển Juan Dolio|Juan Dolio beach
sanchez-ramirez|Sánchez Ramírez||C|lake|Hồ chứa Hatillo|Hatillo Lake
santiago|Santiago||C|cathedral|Nhà thờ chính toà Santiago Apóstol|the Cathedral of Santiago Apóstol
santo-domingo|Santo Domingo||C|cave|Hồ ngầm Los Tres Ojos|Los Tres Ojos caves
santiago-rodriguez|Santiago Rodríguez||C|lake|Hồ chứa Monción|Monción Lake
valverde|Valverde||C|rice_field|Đồng lúa Mao|the rice fields of Mao
""",
"BS": """
new-providence|New Providence||C|colonial_house|Nhà màu pastel ở Nassau|the pastel buildings of Nassau
grand-bahama|Grand Bahama||C|cave|Hang động Vườn quốc gia Lucayan|the caves of Lucayan National Park
abaco|Abaco||O|lighthouse|Hải đăng sọc đỏ Hope Town|the candy-striped Hope Town lighthouse
eleuthera|Eleuthera||O|beach|Bãi cát hồng Harbour Island|the pink sands of Harbour Island
exuma|Exuma||O|island|Công viên biển Exuma Cays|the Exuma Cays Land and Sea Park
andros|Andros||O|lake|Hố xanh Andros|the blue holes of Andros
bimini|Bimini||O|dolphin|Cá heo hoang dã ở Bimini|the wild dolphins of Bimini
berry-islands|Berry Islands||O|palm_hut|Các đảo nhỏ hoang sơ Berry|the quiet cays of the Berry Islands
long-island|Long Island||O|cliffs|Hố xanh Dean's Blue Hole|Dean's Blue Hole
cat-island|Cat Island||C|church|Tu viện The Hermitage trên núi Alvernia|The Hermitage on Mount Alvernia
san-salvador|San Salvador||R|lighthouse|Hải đăng Dixon Hill|the Dixon Hill lighthouse
inagua|Inagua||O|flamingo|Hồng hạc Vườn quốc gia Inagua|the flamingos of Inagua National Park
acklins-crooked-island|Acklins and Crooked Island||O|boat|Bãi nông Bight of Acklins|the Bight of Acklins flats
mayaguana|Mayaguana||O|coconut|Bờ biển hoang sơ Mayaguana|the wild shores of Mayaguana
""",
"TT": """
port-of-spain|Port of Spain||C|palace|Dinh thự Magnificent Seven bên Queen's Park Savannah|the Magnificent Seven mansions by Queen's Park Savannah
san-fernando|San Fernando||C|mountains|Đồi San Fernando|San Fernando Hill
arima|Arima||C|clock_tower|Đồng hồ Arima Dial|the Arima Dial
chaguanas|Chaguanas||C|colonial_house|Ngôi nhà Lion House|the Lion House
point-fortin|Point Fortin||C|oil_pump|Mỏ dầu Point Fortin|the oilfields of Point Fortin
couva-tabaquite-talparo|Couva-Tabaquite-Talparo||O|shikhara|Đền Temple in the Sea ở Waterloo|the Temple in the Sea at Waterloo
diego-martin|Diego Martin||O|cave|Hang đảo Gasparee|the Gasparee Caves
mayaro-rio-claro|Mayaro-Rio Claro||O|coconut|Bãi biển rặng dừa Mayaro|the palm-lined Mayaro beach
penal-debe|Penal-Debe||C|rice_field|Đồng lúa Penal|the rice fields of Penal
princes-town|Princes Town||C|volcano|Núi lửa bùn Devil's Woodyard|the Devil's Woodyard mud volcano
sangre-grande|Sangre Grande||O|sea_turtle|Rùa da đẻ trứng ở bãi Matura|the leatherback turtles of Matura Beach
san-juan-laventille|San Juan-Laventille||O|beach|Vịnh Maracas|Maracas Bay
siparia|Siparia||C|lake|Hồ nhựa đường Pitch Lake ở La Brea|the Pitch Lake at La Brea
tunapuna-piarco|Tunapuna-Piarco||C|church|Tu viện Mount St. Benedict|Mount St. Benedict Abbey
tobago|Tobago||O|palm_hut|Bãi Pigeon Point|Pigeon Point
""",
"BB": """
christ-church|Christ Church||O|boat|Chợ cá Oistins|the Oistins fish market
saint-andrew|Saint Andrew||C|windmill|Cối xay gió Morgan Lewis|the Morgan Lewis windmill
saint-george|Saint George||R|flagpole|Trạm tín hiệu Gun Hill|the Gun Hill Signal Station
saint-james|Saint James||O|sea_turtle|Bơi cùng rùa biển ở Holetown|swimming with turtles off Holetown
saint-john|Saint John||C|church|Nhà thờ giáo xứ St. John trên vách đá|St. John's Parish Church on the cliffs
saint-joseph|Saint Joseph||O|cliffs|Đá Soup Bowl ở Bathsheba|the Soup Bowl rocks at Bathsheba
saint-lucy|Saint Lucy||O|cave|Hang Animal Flower|the Animal Flower Cave
saint-michael|Saint Michael||G|parliament|Phố cổ Bridgetown và khu Garrison|historic Bridgetown and its Garrison
saint-peter|Saint Peter||C|colonial_house|Dinh thự St. Nicholas Abbey|St. Nicholas Abbey
saint-philip|Saint Philip||O|beach|Bãi biển Crane|Crane Beach
saint-thomas|Saint Thomas||C|cave|Hang Harrison's Cave|Harrison's Cave
""",
"GD": """
saint-george|Saint George||O|beach|Bãi biển Grand Anse|Grand Anse Beach
saint-andrew|Saint Andrew||C|lake|Hồ miệng núi lửa Grand Etang|the Grand Etang crater lake
saint-david|Saint David||O|palm_hut|Vịnh La Sagesse|La Sagesse Bay
saint-john|Saint John||C|waterfall|Thác Concord|the Concord Falls
saint-mark|Saint Mark||C|mountains|Núi St. Catherine|Mount St. Catherine
saint-patrick|Saint Patrick||O|sea_turtle|Rùa da đẻ trứng ở bãi Levera|the leatherback turtles of Levera Beach
carriacou-petite-martinique|Carriacou and Petite Martinique||O|island|Đảo Sandy Island|Sandy Island
""",
"LC": """
anse-la-raye|Anse la Raye||C|waterfall|Thác Anse la Raye|the Anse la Raye waterfall
castries|Castries||C|cathedral|Vương cung thánh đường Immaculate Conception|the Cathedral Basilica of the Immaculate Conception
choiseul|Choiseul||C|jar|Làng gốm Choiseul|the pottery villages of Choiseul
dennery|Dennery||O|boat|Làng chài Dennery|the fishing village of Dennery
gros-islet|Gros Islet||O|island|Đảo Pigeon Island|Pigeon Island
laborie|Laborie||O|beach|Bãi biển Laborie|Laborie beach
micoud|Micoud||C|forest|Rừng mưa Descartiers|the Descartiers rainforest
soufriere|Soufrière||G|mountains|Hai đỉnh núi Pitons|the Pitons
vieux-fort|Vieux Fort||R|lighthouse|Hải đăng Moule à Chique|the Moule à Chique lighthouse
canaries|Canaries||C|river|Sông Canaries đổ ra biển|the Canaries River meeting the sea
""",
"VC": """
charlotte|Charlotte||C|volcano_smoke|Núi lửa La Soufrière|La Soufrière volcano
saint-andrew|Saint Andrew||C|forest|Đường mòn Vermont và vẹt St. Vincent|the Vermont Nature Trail and the St. Vincent parrot
saint-david|Saint David||C|waterfall|Thác Dark View|Dark View Falls
saint-george|Saint George||C|cathedral|Nhà thờ chính toà St. Mary ở Kingstown|St. Mary's Cathedral in Kingstown
saint-patrick|Saint Patrick||O|boat|Vịnh Wallilabou|Wallilabou Bay
grenadines|Grenadines||O|sea_turtle|Rùa biển Tobago Cays|the sea turtles of the Tobago Cays
""",
"AG": """
saint-john|Saint John||C|cathedral|Nhà thờ chính toà St. John's|St. John's Cathedral
saint-paul|Saint Paul||G|colonial_house|Xưởng tàu Nelson's Dockyard|Nelson's Dockyard
saint-george|Saint George||O|island|Đảo Great Bird Island|Great Bird Island
saint-mary|Saint Mary||O|beach|Bãi biển Darkwood|Darkwood Beach
saint-peter|Saint Peter||C|windmill|Cối xay đường Betty's Hope|the Betty's Hope sugar mill
saint-philip|Saint Philip||O|cliffs|Cầu đá tự nhiên Devil's Bridge|the Devil's Bridge rock arch
barbuda|Barbuda||O|beach|Bãi cát hồng Barbuda|the pink sand beach of Barbuda
redonda|Redonda||O|volcano|Đảo núi lửa cổ Redonda|the old volcanic island of Redonda
""",
"DM": """
saint-george|Saint George||C|waterfall|Thác Trafalgar|Trafalgar Falls
saint-patrick|Saint Patrick||G|volcano_smoke|Hồ sôi Boiling Lake|the Boiling Lake
saint-david|Saint David||C|palm_hut|Làng văn hoá Kalinago Barana Autê|the Kalinago Barana Autê cultural village
saint-john|Saint John||C|river|Sông Indian River|the Indian River
saint-joseph|Saint Joseph||O|beach|Bãi biển Mero|Mero Beach
saint-luke|Saint Luke||O|sea_turtle|Rạn san hô Champagne Reef|Champagne Reef
saint-mark|Saint Mark||O|whale_tail|Mũi Scotts Head, nơi ngắm cá nhà táng|Scotts Head and its sperm whales
saint-paul|Saint Paul||C|lake|Hồ Emerald Pool|the Emerald Pool
saint-peter|Saint Peter||C|forest|Rừng Syndicate và vẹt Sisserou|the Syndicate forest and the Sisserou parrot
saint-andrew|Saint Andrew||O|cliffs|Vách đá đỏ Red Rocks|the Red Rocks
""",
"KN": """
christ-church-nichola-town|Christ Church Nichola Town||C|train|Tàu hoả ngắm cảnh St. Kitts|the St. Kitts Scenic Railway
saint-anne-sandy-point|Saint Anne Sandy Point||O|boat|Làng chài Sandy Point|the fishing town of Sandy Point
saint-george-basseterre|Saint George Basseterre||C|clock_tower|Tháp đồng hồ quảng trường The Circus|the clock tower of The Circus
saint-john-capisterre|Saint John Capisterre||O|beach|Vịnh Dieppe Bay|Dieppe Bay
saint-mary-cayon|Saint Mary Cayon||C|colonial_house|Đồn điền Ottley's|Ottley's Plantation
saint-paul-capisterre|Saint Paul Capisterre||C|volcano|Núi lửa Liamuiga|Mount Liamuiga
saint-peter-basseterre|Saint Peter Basseterre||O|palm_hut|Vịnh Frigate Bay|Frigate Bay
saint-thomas-middle-island|Saint Thomas Middle Island||G|fort|Pháo đài Brimstone Hill|Brimstone Hill Fortress
trinity-palmetto-point|Trinity Palmetto Point||C|windmill|Phế tích cối xay đường Palmetto Point|the old sugar mills of Palmetto Point
saint-george-gingerland|Saint George Gingerland||C|forest|Rừng quanh đồn điền Golden Rock|the forest around Golden Rock
saint-james-windward|Saint James Windward||C|church|Nhà thờ St. James Windward|St. James Windward Church
saint-john-figtree|Saint John Figtree||C|mountains|Đỉnh núi Nevis Peak|Nevis Peak
saint-paul-charlestown|Saint Paul Charlestown||C|onsen|Suối nước nóng Bath ở Charlestown|the Bath hot springs in Charlestown
saint-thomas-lowland|Saint Thomas Lowland||O|coconut|Bãi biển Pinney's|Pinney's Beach
""",
"VG": """
tortola|Tortola||O|beach|Vịnh Cane Garden Bay|Cane Garden Bay
virgin-gorda|Virgin Gorda||O|cave|Bãi đá The Baths|The Baths
jost-van-dyke|Jost Van Dyke||O|palm_hut|Vịnh White Bay|White Bay
anegada|Anegada||O|flamingo|Hồng hạc đảo Anegada|the flamingos of Anegada
""",
"AI": """
anguilla|Anguilla||O|beach|Vịnh Shoal Bay|Shoal Bay
sombrero|Sombrero||R|lighthouse|Hải đăng đảo Sombrero|the Sombrero lighthouse
""",
"MS": """
montserrat|Montserrat||C|volcano_smoke|Núi lửa Soufrière Hills|the Soufrière Hills volcano
""",
"KY": """
grand-cayman|Grand Cayman||O|beach|Bãi biển Seven Mile|Seven Mile Beach
cayman-brac|Cayman Brac||O|cliffs|Vách đá The Bluff|The Bluff
little-cayman|Little Cayman||O|sea_turtle|Vách san hô Bloody Bay|the Bloody Bay Wall
""",
"TC": """
providenciales|Providenciales||O|beach|Bãi biển Grace Bay|Grace Bay Beach
grand-turk|Grand Turk||R|lighthouse|Hải đăng Grand Turk|the Grand Turk lighthouse
north-caicos|North Caicos||O|flamingo|Hồng hạc đầm Flamingo Pond|the flamingos of Flamingo Pond
middle-caicos|Middle Caicos||C|cave|Hang Conch Bar|the Conch Bar Caves
salt-cay|Salt Cay||O|whale_tail|Cá voi lưng gù quanh Salt Cay|the humpback whales off Salt Cay
""",
"AW": """
aruba|Aruba||O|beach|Bãi biển Eagle Beach|Eagle Beach
""",
"CW": """
curacao|Curaçao||G|gabled_houses|Phố cổ Willemstad|historic Willemstad
""",
"SX": """
sint-maarten|Sint Maarten||R|beach|Bãi biển Maho sát đường băng|Maho Beach beside the runway
""",
"BQ": """
bonaire|Bonaire||O|flamingo|Hồng hạc Bonaire|the flamingos of Bonaire
sint-eustatius|Sint Eustatius||C|volcano|Núi lửa The Quill|The Quill volcano
saba|Saba||C|mountains|Đỉnh Mount Scenery|Mount Scenery
""",
}
