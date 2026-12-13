# Stampa — Trung Mỹ: GT, BZ, HN, SV, NI, CR, PA.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
# Trung lập: chỉ địa danh du lịch / thiên nhiên / kiến trúc / khảo cổ.

REGION = "AMC"

COUNTRIES = {
    "GT": dict(name="GUATEMALA", en="Guatemala", native="", icon="maya_pyramid",
               lm_vi="Thành cổ Maya Tikal", lm_en="the Maya city of Tikal"),
    "BZ": dict(name="BELIZE", en="Belize", native="", icon="toucan",
               lm_vi="Chim toucan mỏ sừng, quốc điểu Belize", lm_en="the keel-billed toucan of Belize"),
    "HN": dict(name="HONDURAS", en="Honduras", native="", icon="ruins",
               lm_vi="Phế tích Maya Copán", lm_en="the Maya ruins of Copán"),
    "SV": dict(name="EL SALVADOR", en="El Salvador", native="", icon="volcano",
               lm_vi="Núi lửa Izalco", lm_en="the Izalco volcano"),
    "NI": dict(name="NICARAGUA", en="Nicaragua", native="", icon="volcano",
               lm_vi="Đảo Ometepe giữa hồ Nicaragua", lm_en="Ometepe Island in Lake Nicaragua"),
    "CR": dict(name="COSTA RICA", en="Costa Rica", native="", icon="volcano_smoke",
               lm_vi="Núi lửa Arenal", lm_en="the Arenal volcano"),
    "PA": dict(name="PANAMA", en="Panama", native="", icon="canal_lock",
               lm_vi="Kênh đào Panama", lm_en="the Panama Canal"),
}

COUNTRY_EN = {"GT": "GUATEMALA", "BZ": "BELIZE", "HN": "HONDURAS", "SV": "EL SALVADOR",
              "NI": "NICARAGUA", "CR": "COSTA RICA", "PA": "PANAMA"}

BLOCKS = {
# Guatemala — 22 departamento
"GT": """
alta-verapaz|Alta Verapaz||C|waterfall|Các hồ bậc thang Semuc Champey|the turquoise pools of Semuc Champey
baja-verapaz|Baja Verapaz||C|forest|Khu bảo tồn chim quetzal Mario Dary|the Mario Dary Quetzal Biotope
chimaltenango|Chimaltenango||G|ruins|Phế tích Maya Iximché|the Maya ruins of Iximché
chiquimula|Chiquimula||G|church|Vương cung thánh đường Esquipulas|the Basilica of Esquipulas
el-progreso|El Progreso||C|mountains|Khu bảo tồn Sierra de las Minas|the Sierra de las Minas reserve
escuintla|Escuintla||O|beach|Bãi biển Puerto San José|the beaches of Puerto San José
guatemala|Guatemala||G|cathedral|Nhà thờ chính tòa Metropolitan|the Metropolitan Cathedral of Guatemala City
huehuetenango|Huehuetenango||C|pine_hills|Cao nguyên Los Cuchumatanes|the Cuchumatanes highlands
izabal|Izabal||O|river|Hẻm sông Río Dulce|the Río Dulce gorge
jalapa|Jalapa||C|lake|Hồ miệng núi lửa Laguna del Hoyo|the Laguna del Hoyo crater lake
jutiapa|Jutiapa||C|volcano|Núi lửa Suchitán|the Suchitán volcano
peten|Petén||G|maya_pyramid|Thành cổ Maya Tikal|the Maya city of Tikal
quetzaltenango|Quetzaltenango||C|volcano_smoke|Núi lửa Santa María|the Santa María volcano
quiche|Quiché||G|colonial_house|Nhà thờ Santo Tomás ở Chichicastenango|the Santo Tomás church of Chichicastenango
retalhuleu|Retalhuleu||G|statue|Khu khảo cổ Tak'alik Ab'aj|the Tak'alik Ab'aj archaeological park
sacatepequez|Sacatepéquez||G|arch_gate|Cổng vòm Santa Catalina ở Antigua Guatemala|the Santa Catalina Arch in Antigua Guatemala
san-marcos|San Marcos||C|peak_flag|Núi lửa Tajumulco, đỉnh cao nhất Trung Mỹ|Tajumulco, the highest peak in Central America
santa-rosa|Santa Rosa||O|sea_turtle|Bãi rùa biển Monterrico|the sea-turtle beach of Monterrico
solola|Sololá||O|lake|Hồ Atitlán|Lake Atitlán
suchitepequez|Suchitepéquez||C|coffee|Đồn điền cà phê cổ Chocolá|the historic Chocolá coffee estate
totonicapan|Totonicapán||C|forest|Rừng thông cộng đồng Totonicapán|the communal forests of Totonicapán
zacapa|Zacapa||C|cactus|Rừng khô thung lũng Motagua|the dry forest of the Motagua Valley
""",
# Belize — 6 district
"BZ": """
belize|Belize||O|sea_turtle|Rạn san hô Hol Chan ở Ambergris Caye|the Hol Chan reef off Ambergris Caye
cayo|Cayo||G|maya_pyramid|Đền El Castillo ở Xunantunich|El Castillo at Xunantunich
corozal|Corozal||G|ruins|Phế tích Maya Cerros bên vịnh Chetumal|the Maya ruins of Cerros on Chetumal Bay
orange-walk|Orange Walk||G|statue|Đền Mặt nạ ở Lamanai|the Mask Temple at Lamanai
stann-creek|Stann Creek||C|forest|Khu bảo tồn báo đốm Cockscomb|the Cockscomb Basin Jaguar Preserve
toledo|Toledo||C|waterfall|Thác Rio Blanco|the Rio Blanco falls
""",
# Honduras — 18 departamento
"HN": """
atlantida|Atlántida||O|beach|Bãi biển Tela|the beaches of Tela
choluteca|Choluteca||C|colonial_house|Phố cổ thuộc địa Choluteca|the colonial old town of Choluteca
colon|Colón||G|fort|Pháo đài Santa Bárbara ở Trujillo|the Santa Bárbara fortress in Trujillo
comayagua|Comayagua||G|clock_tower|Nhà thờ chính tòa Comayagua với đồng hồ cổ|Comayagua Cathedral and its ancient clock
copan|Copán||G|ruins|Phế tích Maya Copán|the Maya ruins of Copán
cortes|Cortés||C|waterfall|Thác Pulhapanzak|the Pulhapanzak waterfall
el-paraiso|El Paraíso||C|colonial_house|Thị trấn mỏ cổ Yuscarán|the old mining town of Yuscarán
francisco-morazan|Francisco Morazán||G|church|Vương cung thánh đường Suyapa|the Basilica of Suyapa
gracias-a-dios|Gracias a Dios||C|river|Khu dự trữ sinh quyển Río Plátano|the Río Plátano Biosphere Reserve
intibuca|Intibucá||C|pine_hills|Cao nguyên rừng thông La Esperanza|the pine highlands of La Esperanza
islas-de-la-bahia|Islas de la Bahía||O|island|Đảo Roatán|the island of Roatán
la-paz|La Paz||C|coffee|Vùng cà phê Marcala|the coffee country of Marcala
lempira|Lempira||C|peak_flag|Vườn quốc gia Celaque|Celaque National Park
ocotepeque|Ocotepeque||C|mountains|Núi Montecristo-Trifinio|the Montecristo-Trifinio massif
olancho|Olancho||C|cave|Hang Talgua|the Talgua Caves
santa-barbara|Santa Bárbara||C|lake|Hồ Yojoa|Lake Yojoa
valle|Valle||O|volcano|Đảo núi lửa El Tigre ở Amapala|El Tigre volcanic island at Amapala
yoro|Yoro||C|forest|Vườn quốc gia Pico Pijol|Pico Pijol National Park
""",
# El Salvador — 14 departamento truyền thống
"SV": """
ahuachapan|Ahuachapán||C|forest|Vườn quốc gia El Imposible|El Imposible National Park
cabanas|Cabañas||C|vase|Làng gốm Ilobasco|the pottery town of Ilobasco
chalatenango|Chalatenango||C|peak_flag|Núi El Pital, đỉnh cao nhất El Salvador|El Pital, the highest peak in El Salvador
cuscatlan|Cuscatlán||G|colonial_house|Phố cổ thuộc địa Suchitoto|the colonial town of Suchitoto
la-libertad|La Libertad||O|beach|Bãi lướt sóng El Tunco|the surf beach of El Tunco
la-paz|La Paz||O|palm_hut|Bãi biển Costa del Sol|the Costa del Sol beach
la-union|La Unión||O|island|Các đảo trong vịnh Fonseca|the islands of the Gulf of Fonseca
morazan|Morazán||C|river|Sông Sapo|the Sapo River
san-miguel|San Miguel||C|volcano_smoke|Núi lửa Chaparrastique|the Chaparrastique volcano
san-salvador|San Salvador||G|cathedral|Nhà thờ chính tòa Metropolitan San Salvador|the Metropolitan Cathedral of San Salvador
san-vicente|San Vicente||C|volcano|Núi lửa Chichontepec|the Chichontepec volcano
santa-ana|Santa Ana||C|lake|Hồ miệng núi lửa Coatepeque|Lake Coatepeque
sonsonate|Sonsonate||C|coffee|Đồi cà phê trên Ruta de las Flores|the coffee hills of the Ruta de las Flores
usulutan|Usulután||O|sea_turtle|Vịnh Jiquilisco|Jiquilisco Bay
""",
# Nicaragua — 15 departamento + 2 vùng tự trị
"NI": """
boaco|Boaco||C|horse|Vùng đồi chăn nuôi Boaco|the cattle-ranching hills of Boaco
carazo|Carazo||O|beach|Bãi biển La Boquita|La Boquita beach
chinandega|Chinandega||C|volcano_smoke|Núi lửa San Cristóbal|the San Cristóbal volcano
chontales|Chontales||C|statue|Tượng đá tiền Colombo ở Juigalpa|the pre-Columbian stone statues of Juigalpa
esteli|Estelí||C|waterfall|Thác Estanzuela|the Estanzuela waterfall
granada|Granada||G|colonial_house|Phố cổ thuộc địa Granada|the colonial streets of Granada
jinotega|Jinotega||C|mountains|Khu bảo tồn Peñas Blancas|the Peñas Blancas massif
leon|León||G|cathedral|Nhà thờ chính tòa León|León Cathedral
madriz|Madriz||C|canyon|Hẻm núi Somoto|the Somoto Canyon
managua|Managua||O|lake|Hồ miệng núi lửa Xiloá|the Xiloá crater lagoon
masaya|Masaya||C|fire_crater|Hồ dung nham núi lửa Masaya|the lava lake of the Masaya volcano
matagalpa|Matagalpa||C|coffee|Đồn điền cà phê Selva Negra|the Selva Negra coffee estate
nueva-segovia|Nueva Segovia||C|pine_hills|Rừng thông Dipilto|the pine forests of Dipilto
rio-san-juan|Río San Juan||G|fort|Pháo đài El Castillo|the fortress of El Castillo
rivas|Rivas||O|volcano|Đảo Ometepe|Ometepe Island
costa-caribe-norte|Costa Caribe Norte||C|forest|Khu dự trữ sinh quyển Bosawás|the Bosawás Biosphere Reserve
costa-caribe-sur|Costa Caribe Sur||O|island|Quần đảo Corn|the Corn Islands
""",
# Costa Rica — 7 provincia
"CR": """
alajuela|Alajuela||C|volcano_smoke|Núi lửa Arenal|the Arenal volcano
cartago|Cartago||G|church|Vương cung thánh đường Los Ángeles|the Basilica of Our Lady of the Angels
guanacaste|Guanacaste||O|beach|Bãi biển Tamarindo|Tamarindo beach
heredia|Heredia||C|coffee|Đồi cà phê Heredia|the coffee hills of Heredia
limon|Limón||O|sea_turtle|Vườn quốc gia Tortuguero|Tortuguero National Park
puntarenas|Puntarenas||C|forest|Rừng mây Monteverde|the Monteverde cloud forest
san-jose|San José||G|palace|Nhà hát Quốc gia Costa Rica|the National Theatre of Costa Rica
""",
# Panama — 10 provincia + 4 comarca cấp tỉnh (ISO 3166-2:PA)
"PA": """
bocas-del-toro|Bocas del Toro||O|island|Quần đảo Bocas del Toro|the Bocas del Toro archipelago
cocle|Coclé||C|volcano|Miệng núi lửa El Valle de Antón|the El Valle de Antón crater
colon|Colón||G|fort|Pháo đài Portobelo|the fortifications of Portobelo
chiriqui|Chiriquí||C|coffee|Đồi cà phê Boquete|the coffee hills of Boquete
darien|Darién||C|forest|Vườn quốc gia Darién|Darién National Park
herrera|Herrera||G|church|Nhà thờ thuộc địa Parita|the colonial church of Parita
los-santos|Los Santos||C|colonial_house|Phố cổ La Villa de Los Santos|the old town of La Villa de Los Santos
panama|Panamá||R|canal_lock|Âu tàu Miraflores kênh đào Panama|the Miraflores Locks of the Panama Canal
veraguas|Veraguas||O|whale_shark|Vườn quốc gia Coiba|Coiba National Park
panama-oeste|Panamá Oeste||O|beach|Bãi biển Coronado|Coronado beach
embera|Emberá||C|stilt_house|Làng nhà sàn Emberá ven sông|the riverside stilt villages of the Emberá
guna-yala|Guna Yala||O|palm_hut|Quần đảo San Blas|the San Blas Islands
ngabe-bugle|Ngäbe-Buglé||C|mountains|Cao nguyên Ngäbe-Buglé|the Ngäbe-Buglé highlands
naso-tjer-di|Naso Tjër Di||C|river|Sông Teribe|the Teribe River
""",
}
