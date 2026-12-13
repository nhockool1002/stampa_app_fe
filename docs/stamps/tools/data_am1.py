# Stampa — Bắc Mỹ (AMN) + Caribe thuộc Mỹ (AMC).
# US: 50 bang + District of Columbia = 51. CA: 10 tỉnh + 3 lãnh thổ = 13. MX: 31 bang + Ciudad de México = 32.
# BM: 3 điểm tiêu biểu (thủ phủ Hamilton, thị trấn cổ St. George's, giáo xứ Southampton) thay vì 9 giáo xứ + 2 đô thị.
# PR: không dùng 78 municipio — 7 vùng/điểm tiêu biểu theo địa lý: San Juan (bắc), Arecibo (bắc-tây), Rincón (tây),
#     Ponce (nam), El Yunque/Luquillo (đông bắc), Vieques và Culebra (đảo phía đông).
# VI: 3 đảo chính St. Croix, St. John, St. Thomas.
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN

REGION = {"US": "AMN", "CA": "AMN", "MX": "AMN", "BM": "AMN", "PR": "AMC", "VI": "AMC"}

COUNTRIES = {
    "US": dict(name="UNITED STATES", en="United States", native="", icon="statue_liberty",
               lm_vi="Tượng Nữ thần Tự do", lm_en="the Statue of Liberty"),
    "CA": dict(name="CANADA", en="Canada", native="", icon="maple_leaf",
               lm_vi="Rừng phong mùa thu", lm_en="the autumn maple forests"),
    "MX": dict(name="MEXICO", en="Mexico", native="", icon="maya_pyramid",
               lm_vi="Kim tự tháp Chichén Itzá", lm_en="the pyramid of Chichén Itzá"),
    "BM": dict(name="BERMUDA", en="Bermuda", native="", icon="beach",
               lm_vi="Bãi biển cát hồng Bermuda", lm_en="the pink-sand beaches of Bermuda"),
    "PR": dict(name="PUERTO RICO", en="Puerto Rico", native="", icon="fort",
               lm_vi="Pháo đài El Morro ở San Juan", lm_en="El Morro fortress in San Juan"),
    "VI": dict(name="U.S. VIRGIN ISLANDS", en="U.S. Virgin Islands", native="", icon="beach",
               lm_vi="Vịnh Trunk Bay", lm_en="Trunk Bay"),
}

COUNTRY_EN = {"US": "UNITED STATES", "CA": "CANADA", "MX": "MEXICO", "BM": "BERMUDA",
              "PR": "PUERTO RICO", "VI": "US VIRGIN ISLANDS"}

BLOCKS = {
"US": """
alabama|Alabama||R|rocket|Trung tâm Vũ trụ và Tên lửa Hoa Kỳ ở Huntsville|the U.S. Space & Rocket Center in Huntsville
alaska|Alaska||C|mountains|Núi Denali|Denali
arizona|Arizona||G|canyon|Hẻm núi Grand Canyon|the Grand Canyon
arkansas|Arkansas||C|river|Sông Buffalo National River|the Buffalo National River
california|California||C|golden_gate|Cầu Cổng Vàng San Francisco|the Golden Gate Bridge
colorado|Colorado||G|ruins|Nhà vách đá Mesa Verde|the cliff dwellings of Mesa Verde
connecticut|Connecticut||C|clock_tower|Tháp Harkness, Đại học Yale|Harkness Tower at Yale University
delaware|Delaware||O|beach|Bãi biển Rehoboth|Rehoboth Beach
district-of-columbia|District of Columbia||C|sakura|Hoa anh đào bên hồ Tidal Basin|the cherry blossoms of the Tidal Basin
florida|Florida||O|beach|Bãi biển South Beach, Miami|South Beach in Miami
georgia|Georgia||O|lighthouse|Hải đăng đảo Tybee|the Tybee Island Light Station
hawaii|Hawaii||O|volcano_smoke|Núi lửa Kīlauea|Kīlauea volcano
idaho|Idaho||C|waterfall|Thác Shoshone|Shoshone Falls
illinois|Illinois||C|skyline|Đường chân trời Chicago|the Chicago skyline
indiana|Indiana||O|dunes|Đồi cát Indiana Dunes bên hồ Michigan|the Indiana Dunes on Lake Michigan
iowa|Iowa||C|windmill|Cối xay gió Vermeer ở Pella|the Vermeer Windmill in Pella
kansas|Kansas||C|sunflower|Cánh đồng hướng dương Kansas|the sunflower fields of Kansas
kentucky|Kentucky||C|horse|Trường đua Churchill Downs – Kentucky Derby|Churchill Downs, home of the Kentucky Derby
louisiana|Louisiana||C|tram|Xe điện St. Charles ở New Orleans|the St. Charles streetcar in New Orleans
maine|Maine||O|lighthouse|Hải đăng Portland Head|the Portland Head Light
maryland|Maryland||O|crab|Cua xanh vịnh Chesapeake|the blue crabs of Chesapeake Bay
massachusetts|Massachusetts||O|whale_tail|Ngắm cá voi ở mũi Cape Cod|whale watching off Cape Cod
michigan|Michigan||O|cliffs|Vách đá Pictured Rocks bên hồ Superior|the Pictured Rocks on Lake Superior
minnesota|Minnesota||C|river|Hồ Itasca – đầu nguồn sông Mississippi|Lake Itasca, the headwaters of the Mississippi
mississippi|Mississippi||C|boat|Tàu guồng trên sông Mississippi|the paddle steamers of the Mississippi River
missouri|Missouri||C|lake|Hồ Lake of the Ozarks|the Lake of the Ozarks
montana|Montana||C|glacier|Vườn quốc gia Glacier|Glacier National Park
nebraska|Nebraska||C|dunes|Đồi cát Sandhills|the Nebraska Sandhills
nevada|Nevada||C|skyline|Đại lộ Las Vegas Strip|the Las Vegas Strip
new-hampshire|New Hampshire||C|train|Tàu răng cưa lên núi Washington|the Mount Washington Cog Railway
new-jersey|New Jersey||O|gabled_houses|Nhà kiểu Victoria ở Cape May|the Victorian houses of Cape May
new-mexico|New Mexico||C|balloons|Lễ hội khinh khí cầu Albuquerque|the Albuquerque International Balloon Fiesta
new-york|New York||G|statue_liberty|Tượng Nữ thần Tự do|the Statue of Liberty
north-carolina|North Carolina||C|pine_hills|Đường cảnh quan Blue Ridge Parkway|the Blue Ridge Parkway
north-dakota|North Dakota||C|bison|Bò rừng ở Vườn quốc gia Theodore Roosevelt|the bison of Theodore Roosevelt National Park
ohio|Ohio||C|waterfall|Thác Cedar Falls ở Hocking Hills|Cedar Falls in Hocking Hills
oklahoma|Oklahoma||C|classic_car|Xe cổ trên Đường 66|classic cars on Route 66
oregon|Oregon||C|lake|Hồ Crater Lake|Crater Lake
pennsylvania|Pennsylvania||G|clock_tower|Hội trường Độc lập ở Philadelphia|Independence Hall in Philadelphia
rhode-island|Rhode Island||O|chateau|Dinh thự The Breakers ở Newport|The Breakers mansion in Newport
south-carolina|South Carolina||O|beach|Bãi biển Myrtle Beach|Myrtle Beach
south-dakota|South Dakota||C|cliffs|Vườn quốc gia Badlands|Badlands National Park
tennessee|Tennessee||C|forest|Vườn quốc gia Great Smoky Mountains|Great Smoky Mountains National Park
texas|Texas||C|river|Lối đi ven sông River Walk ở San Antonio|the San Antonio River Walk
utah|Utah||C|canyon|Vườn quốc gia Zion|Zion National Park
vermont|Vermont||C|maple_leaf|Rừng phong lá đỏ mùa thu ở Vermont|the autumn maple foliage of Vermont
virginia|Virginia||C|colonial_house|Khu thuộc địa cổ Williamsburg|Colonial Williamsburg
washington|Washington||C|volcano|Núi Rainier|Mount Rainier
west-virginia|West Virginia||C|railway_bridge|Cầu New River Gorge|the New River Gorge Bridge
wisconsin|Wisconsin||O|cave|Hang biển quần đảo Apostle|the sea caves of the Apostle Islands
wyoming|Wyoming||G|geyser|Mạch phun Old Faithful – Yellowstone|Old Faithful in Yellowstone
""",
"CA": """
alberta|Alberta||G|lake|Hồ Moraine – Vườn quốc gia Banff|Moraine Lake in Banff National Park
british-columbia|British Columbia||C|totem_pole|Cột totem ở Công viên Stanley, Vancouver|the totem poles of Stanley Park in Vancouver
manitoba|Manitoba||C|polar_bear|Gấu Bắc Cực ở Churchill|the polar bears of Churchill
new-brunswick|New Brunswick||O|cliffs|Đá Hopewell Rocks, vịnh Fundy|the Hopewell Rocks on the Bay of Fundy
newfoundland-and-labrador|Newfoundland and Labrador||O|iceberg|Băng trôi ở Iceberg Alley|the icebergs of Iceberg Alley
nova-scotia|Nova Scotia||O|lighthouse|Hải đăng Peggy's Cove|the Peggy's Cove Lighthouse
ontario|Ontario||C|waterfall|Thác Niagara|Niagara Falls
prince-edward-island|Prince Edward Island||O|gabled_houses|Ngôi nhà Green Gables ở Cavendish|Green Gables in Cavendish
quebec|Québec||G|chateau|Phố cổ Québec và Château Frontenac|Old Québec and the Château Frontenac
saskatchewan|Saskatchewan||C|bison|Bò rừng ở Vườn quốc gia Grasslands|the bison of Grasslands National Park
northwest-territories|Northwest Territories||C|aurora|Bắc cực quang ở Yellowknife|the northern lights over Yellowknife
nunavut|Nunavut||C|dog_sled|Xe chó kéo Inuit ở Iqaluit|Inuit dog sledding in Iqaluit
yukon|Yukon||G|glacier|Băng hà Vườn quốc gia Kluane|the glaciers of Kluane National Park
""",
"MX": """
aguascalientes|Aguascalientes||C|church|Đền San Antonio ở Aguascalientes|the Templo de San Antonio in Aguascalientes
baja-california|Baja California||C|vineyard|Thung lũng rượu vang Valle de Guadalupe|the Valle de Guadalupe wine country
baja-california-sur|Baja California Sur||O|whale_tail|Cá voi xám ở phá San Ignacio|the grey whales of San Ignacio Lagoon
campeche|Campeche||G|fort|Tường thành phố cổ Campeche|the fortified old town of Campeche
chiapas|Chiapas||C|canyon|Hẻm núi Sumidero|the Sumidero Canyon
chihuahua|Chihuahua||C|train|Tàu Chepe qua hẻm Barranca del Cobre|the Chepe train through the Copper Canyon
ciudad-de-mexico|Ciudad de México||G|palace|Cung Mỹ thuật Bellas Artes|the Palacio de Bellas Artes
coahuila|Coahuila||C|dunes|Đồi cát thạch cao trắng Cuatro Ciénegas|the white gypsum dunes of Cuatro Ciénegas
colima|Colima||C|volcano_smoke|Núi lửa Colima|the Colima Volcano
durango|Durango||C|cable_car|Cáp treo trên phố cổ Durango|the cable car over historic Durango
guanajuato|Guanajuato||G|colonial_house|Phố cổ nhiều màu Guanajuato|the colourful historic town of Guanajuato
guerrero|Guerrero||O|cliffs|Màn nhảy vách đá La Quebrada, Acapulco|the cliff divers of La Quebrada in Acapulco
hidalgo|Hidalgo||C|clock_tower|Tháp đồng hồ Pachuca|the Monumental Clock of Pachuca
jalisco|Jalisco||G|basilica_dome|Hospicio Cabañas ở Guadalajara|the Hospicio Cabañas in Guadalajara
mexico|México||G|pyramids|Kim tự tháp Mặt Trời Teotihuacán|the Pyramid of the Sun at Teotihuacán
michoacan|Michoacán||O|island|Đảo Janitzio trên hồ Pátzcuaro|Janitzio Island on Lake Pátzcuaro
morelos|Morelos||G|church|Tu viện thế kỷ 16 trên sườn Popocatépetl|the 16th-century monasteries on the slopes of Popocatépetl
nayarit|Nayarit||O|beach|Bãi biển ẩn quần đảo Marietas|the Hidden Beach of the Marieta Islands
nuevo-leon|Nuevo León||C|mountains|Núi Cerro de la Silla, Monterrey|Cerro de la Silla in Monterrey
oaxaca|Oaxaca||G|ruins|Tàn tích Monte Albán|the ruins of Monte Albán
puebla|Puebla||G|volcano|Nhà thờ Cholula dưới chân núi lửa Popocatépetl|the Cholula church beneath Popocatépetl
queretaro|Querétaro||G|aqueduct|Cầu dẫn nước Querétaro|the Aqueduct of Querétaro
quintana-roo|Quintana Roo||O|palm_hut|Biển Caribe ở Cancún và Tulum|the Caribbean beaches of Cancún and Tulum
san-luis-potosi|San Luis Potosí||C|waterfall|Thác Tamul ở Huasteca Potosina|Tamul Waterfall in the Huasteca Potosina
sinaloa|Sinaloa||O|lighthouse|Hải đăng El Faro ở Mazatlán|El Faro lighthouse in Mazatlán
sonora|Sonora||G|cactus|Sa mạc El Pinacate và Gran Altar|the El Pinacate and Gran Altar Desert
tabasco|Tabasco||C|statue|Đầu tượng Olmec ở công viên La Venta|the Olmec heads of La Venta Park
tamaulipas|Tamaulipas||O|sea_turtle|Rùa biển Kemp's ridley ở Rancho Nuevo|the Kemp's ridley sea turtles of Rancho Nuevo
tlaxcala|Tlaxcala||C|forest|Rừng đom đóm Nanacamilpa|the firefly forest of Nanacamilpa
veracruz|Veracruz||G|maya_pyramid|Kim tự tháp Hốc Tường ở El Tajín|the Pyramid of the Niches at El Tajín
yucatan|Yucatán||G|maya_pyramid|Kim tự tháp Kukulcán ở Chichén Itzá|El Castillo at Chichén Itzá
zacatecas|Zacatecas||G|cathedral|Nhà thờ chính tòa Zacatecas|Zacatecas Cathedral
""",
"BM": """
hamilton|Hamilton||C|gabled_houses|Phố Front Street sặc sỡ ở Hamilton|the colourful Front Street in Hamilton
st-georges|St. George's||G|colonial_house|Thị trấn cổ St. George's|the historic town of St. George's
southampton|Southampton||O|beach|Bãi biển cát hồng Horseshoe Bay|the pink sands of Horseshoe Bay
""",
"PR": """
san-juan|San Juan||G|fort|Pháo đài El Morro và phố cổ San Juan|El Morro and Old San Juan
arecibo|Arecibo||C|cave|Công viên hang động sông Camuy|the Río Camuy Cave Park
rincon|Rincón||O|lighthouse|Hải đăng Punta Higüero|the Punta Higüero Lighthouse
ponce|Ponce||C|colonial_house|Phố cổ Ponce và Parque de Bombas|historic Ponce and the Parque de Bombas
el-yunque|El Yunque||C|forest|Rừng mưa nhiệt đới El Yunque|El Yunque rainforest
vieques|Vieques||O|boat|Vịnh phát quang sinh học Mosquito Bay|the bioluminescent Mosquito Bay
culebra|Culebra||O|beach|Bãi biển Flamenco|Flamenco Beach
""",
"VI": """
st-croix|St. Croix||G|fort|Phố cổ Christiansted và pháo đài|historic Christiansted and its fort
st-john|St. John||O|beach|Vịnh Trunk Bay|Trunk Bay
st-thomas|St. Thomas||O|boat|Cảng Charlotte Amalie|the harbour of Charlotte Amalie
""",
}
