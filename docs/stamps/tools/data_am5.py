# Bộ dấu Stampa — Nam Mỹ (phía bắc & Andes): CO (33), VE (25), EC (24), PE (26), BO (9), GY (10), SR (10).
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN

REGION = {"CO": "AMS", "VE": "AMS", "EC": "AMS", "PE": "AMS", "BO": "AMS", "GY": "AMS", "SR": "AMS"}

COUNTRIES = {
    "CO": dict(name="COLOMBIA", en="Colombia", native="", icon="coffee",
               lm_vi="Vùng văn hoá cà phê Colombia", lm_en="the Coffee Cultural Landscape of Colombia"),
    "VE": dict(name="VENEZUELA", en="Venezuela", native="", icon="waterfall",
               lm_vi="Thác Angel", lm_en="Angel Falls"),
    "EC": dict(name="ECUADOR", en="Ecuador", native="", icon="tortoise",
               lm_vi="Rùa khổng lồ Galápagos", lm_en="the giant tortoises of Galápagos"),
    "PE": dict(name="PERU", en="Peru", native="", icon="machu_picchu",
               lm_vi="Thành cổ Machu Picchu", lm_en="Machu Picchu"),
    "BO": dict(name="BOLIVIA", en="Bolivia", native="", icon="llama",
               lm_vi="Lạc đà llama trên cao nguyên Altiplano", lm_en="the llamas of the Altiplano"),
    "GY": dict(name="GUYANA", en="Guyana", native="", icon="waterfall",
               lm_vi="Thác Kaieteur", lm_en="Kaieteur Falls"),
    "SR": dict(name="SURINAME", en="Suriname", native="", icon="colonial_house",
               lm_vi="Phố cổ gỗ Paramaribo", lm_en="the historic inner city of Paramaribo"),
}

COUNTRY_EN = {"CO": "COLOMBIA", "VE": "VENEZUELA", "EC": "ECUADOR", "PE": "PERU",
              "BO": "BOLIVIA", "GY": "GUYANA", "SR": "SURINAME"}

BLOCKS = {
"CO": """
amazonas|Amazonas||C|river|Sông Amazon ở Leticia|the Amazon River at Leticia
antioquia|Antioquia||C|cable_car|Cáp treo Metrocable Medellín|the Metrocable of Medellín
arauca|Arauca||C|river|Sông Arauca giữa đồng cỏ llanos|the Arauca River across the llanos
atlantico|Atlántico||C|cable_bridge|Cầu Pumarejo bắc qua sông Magdalena|the Pumarejo Bridge over the Magdalena River
bolivar|Bolívar||G|fort|Thành cổ có tường bao Cartagena|the walled city of Cartagena
boyaca|Boyacá||G|colonial_house|Thị trấn thuộc địa Villa de Leyva|the colonial town of Villa de Leyva
caldas|Caldas||C|volcano_smoke|Núi lửa Nevado del Ruiz|the Nevado del Ruiz volcano
caqueta|Caquetá||C|forest|Vườn quốc gia Chiribiquete|Chiribiquete National Park
casanare|Casanare||C|horse|Cao bồi llanero trên đồng cỏ Casanare|the llanero horsemen of Casanare
cauca|Cauca||G|colonial_house|Thành phố trắng Popayán|the white city of Popayán
cesar|Cesar||C|mountains|Sierra Nevada de Santa Marta nhìn từ Valledupar|the Sierra Nevada de Santa Marta above Valledupar
choco|Chocó||O|whale_tail|Cá voi lưng gù ngoài khơi Nuquí|the humpback whales off Nuquí
cordoba|Córdoba||C|river|Sông Sinú ở Montería|the Sinú River at Montería
cundinamarca|Cundinamarca||C|lake|Hồ Guatavita – huyền thoại El Dorado|Lake Guatavita of the El Dorado legend
guainia|Guainía||C|mountains|Núi đá Cerros de Mavecure|the Cerros de Mavecure
guaviare|Guaviare||C|cliffs|Cổng đá Puerta de Orión|the Puerta de Orión rock arch
huila|Huila||G|statue|Tượng đá khảo cổ San Agustín|the stone statues of San Agustín Archaeological Park
la-guajira|La Guajira||R|cape_marker|Mũi Punta Gallinas – điểm cực bắc Nam Mỹ|Punta Gallinas, the northernmost point of South America
magdalena|Magdalena||O|beach|Vườn quốc gia Tayrona|the beaches of Tayrona National Park
meta|Meta||C|river|Dòng sông năm sắc Caño Cristales|Caño Cristales, the river of five colours
narino|Nariño||G|church|Thánh đường Las Lajas|the Las Lajas Sanctuary
norte-de-santander|Norte de Santander||C|church|Nhà thờ chính toà Pamplona|Pamplona Cathedral
putumayo|Putumayo||C|waterfall|Thác Fin del Mundo ở Mocoa|the End of the World waterfall near Mocoa
quindio|Quindío||C|coffee|Đồn điền cà phê quanh Salento|the coffee farms around Salento
risaralda|Risaralda||C|onsen|Suối nước nóng Santa Rosa de Cabal|the hot springs of Santa Rosa de Cabal
san-andres|San Andrés y Providencia||O|island|Biển bảy sắc San Andrés|the Sea of Seven Colours around San Andrés
santander|Santander||C|canyon|Hẻm núi Chicamocha|the Chicamocha Canyon
sucre|Sucre||O|boat|Vịnh Morrosquillo|the Gulf of Morrosquillo
tolima|Tolima||C|volcano|Núi lửa Nevado del Tolima|the Nevado del Tolima volcano
valle-del-cauca|Valle del Cauca||C|church|Nhà thờ La Ermita ở Cali|La Ermita Church in Cali
vaupes|Vaupés||C|forest|Rừng mưa Amazon quanh Mitú|the Amazon rainforest around Mitú
vichada|Vichada||C|dolphin|Cá heo hồng sông Orinoco ở El Tuparro|the pink river dolphins of the Orinoco at El Tuparro
bogota|Bogotá D.C.||C|cathedral|Nhà thờ chính toà Primada Bogotá|the Primatial Cathedral of Bogotá
""",
"VE": """
amazonas|Amazonas||C|mountains|Núi bàn tepui Autana|the Autana tepui
anzoategui|Anzoátegui||O|boat|Thuyền giữa các đảo Vườn quốc gia Mochima|the islands of Mochima National Park
apure|Apure||C|horse|Cao bồi llanero trên đồng cỏ Apure|the llanero horsemen of the Apure plains
aragua|Aragua||C|gabled_houses|Làng kiểu Đức Colonia Tovar|the German-style village of Colonia Tovar
barinas|Barinas||C|river|Sông Santo Domingo ở Barinitas|the Santo Domingo River at Barinitas
bolivar|Bolívar||G|waterfall|Thác Angel – Vườn quốc gia Canaima|Angel Falls in Canaima National Park
carabobo|Carabobo||C|colonial_house|Phố cổ Puerto Cabello|the old quarter of Puerto Cabello
cojedes|Cojedes||C|deer|Động vật hoang dã trang trại Hato Piñero|the wildlife of Hato Piñero
delta-amacuro|Delta Amacuro||C|stilt_house|Nhà sàn của người Warao trên châu thổ Orinoco|the Warao stilt houses of the Orinoco Delta
falcon|Falcón||C|dunes|Đụn cát Médanos de Coro|the Médanos de Coro dunes
guarico|Guárico||C|lake|Hồ Camatagua|Lake Camatagua
lara|Lara||C|vineyard|Vườn nho Carora|the vineyards of Carora
merida|Mérida||C|cable_car|Cáp treo Mukumbarí lên đỉnh Pico Espejo|the Mukumbarí cable car up Pico Espejo
miranda|Miranda||C|coconut|Rừng dừa bờ biển Barlovento|the palm-lined coast of Barlovento
monagas|Monagas||C|cave|Hang Guácharo|the Cueva del Guácharo
nueva-esparta|Nueva Esparta||O|beach|Bãi Playa El Agua trên đảo Margarita|Playa El Agua on Margarita Island
portuguesa|Portuguesa||C|cathedral|Vương cung thánh đường Đức Mẹ Coromoto ở Guanare|the Basilica of Our Lady of Coromoto in Guanare
sucre|Sucre||O|beach|Bãi Playa Medina|Playa Medina
tachira|Táchira||C|coffee|Vùng cà phê vùng cao Táchira|the highland coffee farms of Táchira
trujillo|Trujillo||C|statue|Tượng Đức Mẹ Hòa Bình|the Virgin of Peace statue
la-guaira|La Guaira||O|beach|Bờ biển Los Caracas|the Los Caracas coast
yaracuy|Yaracuy||C|forest|Vườn quốc gia Yurubí|Yurubí National Park
zulia|Zulia||O|lake|Sét Catatumbo trên hồ Maracaibo|the Catatumbo lightning over Lake Maracaibo
distrito-capital|Distrito Capital||C|mountains|Núi El Ávila nhìn từ Caracas|El Ávila mountain above Caracas
dependencias-federales|Dependencias Federales||O|island|Quần đảo Los Roques|the Los Roques archipelago
""",
"EC": """
azuay|Azuay||G|basilica_dome|Nhà thờ chính toà mới Cuenca mái vòm xanh|the blue domes of Cuenca's New Cathedral
bolivar|Bolívar||C|mountains|Đồi Guaranda dưới chân Chimborazo|the hills of Guaranda below Chimborazo
canar|Cañar||G|ruins|Phế tích Inca Ingapirca|the Inca ruins of Ingapirca
carchi|Carchi||R|border_gate|Cầu biên giới Rumichaca|the Rumichaca border bridge
chimborazo|Chimborazo||C|volcano|Núi lửa Chimborazo|Chimborazo volcano
cotopaxi|Cotopaxi||C|volcano_smoke|Núi lửa Cotopaxi|Cotopaxi volcano
el-oro|El Oro||C|colonial_house|Thị trấn mỏ vàng Zaruma|the gold-mining town of Zaruma
esmeraldas|Esmeraldas||O|coconut|Bờ biển hàng dừa Atacames|the palm-lined beach of Atacames
galapagos|Galápagos||O|tortoise|Rùa khổng lồ Galápagos|the giant tortoises of Galápagos
guayas|Guayas||C|lighthouse|Khu phố Las Peñas và hải đăng đồi Santa Ana|Las Peñas and the Santa Ana Hill lighthouse
imbabura|Imbabura||C|lake|Hồ miệng núi lửa Cuicocha|Cuicocha crater lake
loja|Loja||C|mountains|Thung lũng Vilcabamba|the Vilcabamba Valley
los-rios|Los Ríos||C|river|Sông Babahoyo|the Babahoyo River
manabi|Manabí||O|whale_tail|Cá voi lưng gù ngoài khơi Puerto López|the humpback whales off Puerto López
morona-santiago|Morona Santiago||C|volcano_smoke|Núi lửa Sangay|Sangay volcano
napo|Napo||C|river|Sông Napo|the Napo River
orellana|Orellana||C|toucan|Vườn quốc gia Yasuní|Yasuní National Park
pastaza|Pastaza||C|forest|Rừng mưa Amazon quanh Puyo|the Amazon rainforest around Puyo
pichincha|Pichincha||R|equator|Đài Mitad del Mundo trên đường xích đạo|the Middle of the World monument on the Equator
santa-elena|Santa Elena||O|beach|Làng lướt sóng Montañita|the surf beach of Montañita
santo-domingo-de-los-tsachilas|Santo Domingo de los Tsáchilas||C|forest|Rừng mưa nhiệt đới Tinalandia|the Tinalandia rainforest
sucumbios|Sucumbíos||C|lake|Đầm phá khu bảo tồn Cuyabeno|the lagoons of the Cuyabeno Reserve
tungurahua|Tungurahua||C|waterfall|Thác Pailón del Diablo ở Baños|the Pailón del Diablo waterfall near Baños
zamora-chinchipe|Zamora Chinchipe||C|forest|Vườn quốc gia Podocarpus|Podocarpus National Park
""",
"PE": """
amazonas|Amazonas||G|fort|Pháo đài Kuélap|the Kuélap fortress
ancash|Áncash||C|mountains|Dãy Cordillera Blanca và đỉnh Huascarán|the Cordillera Blanca and Huascarán
apurimac|Apurímac||C|canyon|Hẻm núi Apurímac|the Apurímac Canyon
arequipa|Arequipa||C|volcano|Núi lửa El Misti trên thành phố trắng Arequipa|El Misti volcano above the white city of Arequipa
ayacucho|Ayacucho||G|church|Những nhà thờ thuộc địa Ayacucho|the colonial churches of Ayacucho
cajamarca|Cajamarca||C|onsen|Suối nước nóng Baños del Inca|the Baños del Inca hot springs
cusco|Cusco||G|machu_picchu|Thành cổ Machu Picchu|Machu Picchu
huancavelica|Huancavelica||C|train|Tàu Tren Macho qua dãy Andes|the Tren Macho railway through the Andes
huanuco|Huánuco||C|mountains|Núi Người Đẹp Ngủ ở Tingo María|the Sleeping Beauty mountain of Tingo María
ica|Ica||C|oasis|Ốc đảo Huacachina|the Huacachina oasis
junin|Junín||C|lake|Hồ Paca ở Jauja|Lake Paca near Jauja
la-libertad|La Libertad||G|ruins|Thành cổ bằng đất Chan Chan|the adobe city of Chan Chan
lambayeque|Lambayeque||G|pyramids|Kim tự tháp Túcume|the pyramids of Túcume
lima|Lima||G|ruins|Thành cổ thiêng Caral|the Sacred City of Caral
loreto|Loreto||C|dolphin|Cá heo hồng khu bảo tồn Pacaya-Samiria|the pink river dolphins of Pacaya-Samiria
madre-de-dios|Madre de Dios||C|forest|Khu bảo tồn quốc gia Tambopata|the Tambopata National Reserve
moquegua|Moquegua||C|vineyard|Vườn nho pisco Moquegua|the pisco vineyards of Moquegua
pasco|Pasco||C|mountains|Rừng đá Huayllay|the Huayllay Stone Forest
piura|Piura||O|whale_tail|Cá voi lưng gù ngoài khơi Los Órganos|the humpback whales off Los Órganos
puno|Puno||O|boat|Đảo sậy nổi Uros trên hồ Titicaca|the floating Uros islands of Lake Titicaca
san-martin|San Martín||C|waterfall|Thác Ahuashiyacu gần Tarapoto|Ahuashiyacu Falls near Tarapoto
tacna|Tacna||R|border_gate|Cửa khẩu Santa Rosa|the Santa Rosa border crossing
tumbes|Tumbes||O|beach|Bãi biển Punta Sal|the beach of Punta Sal
ucayali|Ucayali||C|lake|Hồ Yarinacocha|Yarinacocha lagoon
callao|Callao||O|seal|Sư tử biển quần đảo Palomino|the sea lions of the Palomino Islands
lima-metropolitana|Lima Metropolitana||G|cathedral|Trung tâm lịch sử Lima và Nhà thờ chính toà|the historic centre and Cathedral of Lima
""",
"BO": """
beni|Beni||C|dolphin|Cá heo hồng sông Yacuma|the pink river dolphins of the Yacuma River
chuquisaca|Chuquisaca||G|colonial_house|Thành phố trắng Sucre|the white city of Sucre
cochabamba|Cochabamba||C|statue|Tượng Chúa Kitô Cristo de la Concordia|the Cristo de la Concordia statue
la-paz|La Paz||C|cable_car|Cáp treo Mi Teleférico|the Mi Teleférico cable car
oruro|Oruro||C|volcano|Núi lửa Sajama|Sajama volcano
pando|Pando||C|forest|Rừng mưa Amazon ở Pando|the Amazon rainforest of Pando
potosi|Potosí||C|flamingo|Hồng hạc hồ Laguna Colorada|the flamingos of Laguna Colorada
santa-cruz|Santa Cruz||G|church|Các phái bộ Dòng Tên Chiquitos|the Jesuit Missions of Chiquitos
tarija|Tarija||C|vineyard|Vườn nho thung lũng Tarija|the vineyards of the Tarija Valley
""",
"GY": """
barima-waini|Barima-Waini||O|sea_turtle|Rùa biển đẻ trứng ở Shell Beach|the nesting sea turtles of Shell Beach
pomeroon-supenaam|Pomeroon-Supenaam||C|river|Sông Pomeroon|the Pomeroon River
essequibo-islands-west-demerara|Essequibo Islands-West Demerara||O|island|Các đảo ở cửa sông Essequibo|the islands of the Essequibo estuary
demerara-mahaica|Demerara-Mahaica||G|wooden_church|Nhà thờ gỗ St. George ở Georgetown|St. George's Cathedral in Georgetown
mahaica-berbice|Mahaica-Berbice||C|rice_field|Đồng lúa ven biển Mahaicony|the coastal rice fields of Mahaicony
east-berbice-corentyne|East Berbice-Corentyne||O|beach|Bãi biển Number 63|Number 63 Beach
cuyuni-mazaruni|Cuyuni-Mazaruni||C|mountains|Núi bàn Roraima|Mount Roraima
potaro-siparuni|Potaro-Siparuni||C|waterfall|Thác Kaieteur|Kaieteur Falls
upper-takutu-upper-essequibo|Upper Takutu-Upper Essequibo||C|horse|Cao bồi đồng cỏ Rupununi|the vaqueros of the Rupununi savannah
upper-demerara-berbice|Upper Demerara-Berbice||C|river|Sông Demerara ở Linden|the Demerara River at Linden
""",
"SR": """
brokopondo|Brokopondo||C|lake|Hồ chứa Brokopondo|the Brokopondo Reservoir
commewijne|Commewijne||C|dolphin|Cá heo trên sông Commewijne|the dolphins of the Commewijne River
coronie|Coronie||C|coconut|Rừng dừa Coronie|the coconut groves of Coronie
marowijne|Marowijne||O|sea_turtle|Rùa biển đẻ trứng ở Galibi|the nesting sea turtles of Galibi
nickerie|Nickerie||C|rice_field|Đồng lúa Nickerie|the rice fields of Nickerie
para|Para||C|ruins|Phế tích Jodensavanne|the ruins of Jodensavanne
paramaribo|Paramaribo||G|colonial_house|Phố cổ gỗ Paramaribo|the historic inner city of Paramaribo
saramacca|Saramacca||C|forest|Rừng ngập mặn ven biển Saramacca|the coastal mangroves of Saramacca
sipaliwini|Sipaliwini||C|waterfall|Thác Raleighvallen – Khu bảo tồn Trung Suriname|Raleighvallen in the Central Suriname Nature Reserve
wanica|Wanica||C|river|Kênh Saramacca chảy qua Wanica|the Saramacca Canal through Wanica
""",
}
