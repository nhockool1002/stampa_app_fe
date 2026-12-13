# Stampa — Châu Âu (2): Anh, Ireland, Đảo Man, Jersey, Guernsey, Gibraltar, Tây Ban Nha, Bồ Đào Nha, Andorra.
# Mỗi dòng: slug|Tên hiển thị|Tên bản gốc|khuôn|icon|địa danh VI|địa danh EN

REGION = "EU"

COUNTRIES = {
    "GB": dict(name="UNITED KINGDOM", en="United Kingdom", native="", icon="tower_bridge",
               lm_vi="Cầu Tháp London", lm_en="Tower Bridge"),
    "IE": dict(name="IRELAND", en="Ireland", native="", icon="cliffs",
               lm_vi="Vách đá Moher", lm_en="the Cliffs of Moher"),
    "IM": dict(name="ISLE OF MAN", en="Isle of Man", native="", icon="castle",
               lm_vi="Lâu đài Peel", lm_en="Peel Castle"),
    "JE": dict(name="JERSEY", en="Jersey", native="", icon="castle",
               lm_vi="Lâu đài Mont Orgueil", lm_en="Mont Orgueil Castle"),
    "GG": dict(name="GUERNSEY", en="Guernsey", native="", icon="castle",
               lm_vi="Lâu đài Cornet", lm_en="Castle Cornet"),
    "GI": dict(name="GIBRALTAR", en="Gibraltar", native="", icon="gibraltar_rock",
               lm_vi="Núi đá Gibraltar", lm_en="the Rock of Gibraltar"),
    "ES": dict(name="SPAIN", en="Spain", native="", icon="sagrada_familia",
               lm_vi="Vương cung thánh đường Sagrada Família", lm_en="the Sagrada Família"),
    "PT": dict(name="PORTUGAL", en="Portugal", native="", icon="belem_tower",
               lm_vi="Tháp Belém", lm_en="Belém Tower"),
    "AD": dict(name="ANDORRA", en="Andorra", native="", icon="mountains",
               lm_vi="Thung lũng Madriu-Perafita-Claror", lm_en="the Madriu-Perafita-Claror Valley"),
}

COUNTRY_EN = {"GB": "UNITED KINGDOM", "IE": "IRELAND", "IM": "ISLE OF MAN", "JE": "JERSEY",
              "GG": "GUERNSEY", "GI": "GIBRALTAR", "ES": "SPAIN", "PT": "PORTUGAL", "AD": "ANDORRA"}

GB = """
london|London||G|big_ben|Tháp Big Ben và Cung điện Westminster|Big Ben and the Palace of Westminster
south-east|South East||G|cathedral|Nhà thờ lớn Canterbury|Canterbury Cathedral
south-west|South West||G|standing_stones|Vòng đá Stonehenge|Stonehenge
east-of-england|East of England||C|river|Sông Cam và các trường đại học Cambridge|the River Cam at Cambridge
east-midlands|East Midlands||C|palace|Dinh thự Chatsworth|Chatsworth House
west-midlands|West Midlands||C|castle|Lâu đài Warwick|Warwick Castle
yorkshire-and-the-humber|Yorkshire and the Humber||G|cathedral|Nhà thờ lớn York Minster|York Minster
north-west|North West||C|lake|Hồ Windermere ở Lake District|Windermere in the Lake District
north-east|North East||C|statue|Tượng Thiên thần phương Bắc|the Angel of the North
scotland|Scotland||G|castle|Lâu đài Edinburgh|Edinburgh Castle
wales|Wales||C|mountains|Núi Snowdon (Yr Wyddfa)|Snowdon (Yr Wyddfa)
northern-ireland|Northern Ireland||O|cliffs|Con đường Người khổng lồ|the Giant's Causeway
"""

IE = """
carlow|Carlow||C|river|Sông Barrow|the River Barrow
cavan|Cavan||C|river|Nguồn sông Shannon (Shannon Pot)|the Shannon Pot
clare|Clare||O|cliffs|Vách đá Moher|the Cliffs of Moher
cork|Cork||C|castle|Lâu đài Blarney|Blarney Castle
donegal|Donegal||C|mountains|Núi Errigal|Mount Errigal
dublin|Dublin||G|cathedral|Nhà thờ lớn St Patrick|St Patrick's Cathedral
galway|Galway||O|island|Quần đảo Aran|the Aran Islands
kerry|Kerry||C|lake|Các hồ Killarney|the Lakes of Killarney
kildare|Kildare||C|horse|Trại ngựa Quốc gia Ireland|the Irish National Stud
kilkenny|Kilkenny||C|castle|Lâu đài Kilkenny|Kilkenny Castle
laois|Laois||C|palace|Dinh thự Emo Court|Emo Court
leitrim|Leitrim||C|waterfall|Thác Glencar|Glencar Waterfall
limerick|Limerick||C|castle|Lâu đài Vua John|King John's Castle
longford|Longford||C|lake|Hồ Lough Ree|Lough Ree
louth|Louth||O|boat|Làng Carlingford bên vịnh|Carlingford on its lough
mayo|Mayo||C|mountains|Núi thánh Croagh Patrick|Croagh Patrick
meath|Meath||G|standing_stones|Mộ cổ Newgrange|Newgrange
monaghan|Monaghan||C|lake|Hồ Lough Muckno|Lough Muckno
offaly|Offaly||G|church|Tu viện cổ Clonmacnoise|Clonmacnoise
roscommon|Roscommon||C|forest|Công viên rừng Lough Key|Lough Key Forest Park
sligo|Sligo||C|mountains|Núi Benbulben|Benbulben
tipperary|Tipperary||G|castle|Rock of Cashel|the Rock of Cashel
waterford|Waterford||O|beach|Bờ biển Copper Coast|the Copper Coast
westmeath|Westmeath||C|palace|Dinh thự Belvedere|Belvedere House
wexford|Wexford||R|lighthouse|Hải đăng Hook|Hook Lighthouse
wicklow|Wicklow||G|lake|Thung lũng Glendalough|the Glendalough valley
"""

IM = """
isle-of-man|Isle of Man||O|castle|Lâu đài Peel|Peel Castle
"""

JE = """
jersey|Jersey||O|castle|Lâu đài Mont Orgueil|Mont Orgueil Castle
"""

GG = """
guernsey|Guernsey||O|castle|Lâu đài Cornet|Castle Cornet
alderney|Alderney||R|lighthouse|Hải đăng Alderney|Alderney Lighthouse
sark|Sark||O|cliffs|Đường đèo La Coupée|La Coupée
"""

GI = """
gibraltar|Gibraltar||R|gibraltar_rock|Núi đá Gibraltar|the Rock of Gibraltar
"""

ES = """
andalucia|Andalucía||G|fort|Cung điện Alhambra|the Alhambra
aragon|Aragón||G|basilica_dome|Vương cung thánh đường Pilar|the Basilica del Pilar
asturias|Asturias||C|mountains|Núi Picos de Europa|the Picos de Europa
illes-balears|Illes Balears||O|beach|Vịnh nhỏ Caló des Moro (Mallorca)|Caló des Moro on Mallorca
canarias|Canarias||G|volcano|Núi lửa Teide|Mount Teide
cantabria|Cantabria||G|cave|Hang Altamira|the Cave of Altamira
castilla-y-leon|Castilla y León||G|aqueduct|Cầu dẫn nước Segovia|the Aqueduct of Segovia
castilla-la-mancha|Castilla-La Mancha||C|windmill|Cối xay gió Consuegra|the windmills of Consuegra
catalunya|Catalunya||G|sagrada_familia|Vương cung thánh đường Sagrada Família|the Sagrada Família
comunitat-valenciana|Comunitat Valenciana||C|skyline|Thành phố Nghệ thuật và Khoa học Valencia|the City of Arts and Sciences
extremadura|Extremadura||G|ruins|Nhà hát La Mã Mérida|the Roman Theatre of Mérida
galicia|Galicia||G|cathedral|Nhà thờ lớn Santiago de Compostela|Santiago de Compostela Cathedral
madrid|Madrid||G|palace|Cung điện Hoàng gia Madrid|the Royal Palace of Madrid
murcia|Murcia||O|lake|Đầm phá Mar Menor|the Mar Menor lagoon
navarra|Navarra||G|castle|Cung điện Hoàng gia Olite|the Royal Palace of Olite
euskadi|Euskadi||O|beach|Vịnh La Concha (San Sebastián)|La Concha Bay in San Sebastián
la-rioja|La Rioja||C|vineyard|Vườn nho Rioja|the Rioja vineyards
ceuta|Ceuta||C|fort|Tường thành Hoàng gia Ceuta|the Royal Walls of Ceuta
melilla|Melilla||C|castle|Phố cổ Melilla la Vieja|Melilla la Vieja
"""

PT = """
aveiro|Aveiro||O|boat|Thuyền moliceiro trên kênh Aveiro|the moliceiro boats of Aveiro
beja|Beja||C|lake|Hồ Alqueva|Lake Alqueva
braga|Braga||G|church|Thánh đường Bom Jesus do Monte|Bom Jesus do Monte
braganca|Bragança||C|castle|Lâu đài Bragança|Bragança Castle
castelo-branco|Castelo Branco||C|castle|Làng cổ Monsanto và lâu đài trên đỉnh|the hilltop village of Monsanto
coimbra|Coimbra||G|clock_tower|Đại học Coimbra|the University of Coimbra
evora|Évora||G|ruins|Đền La Mã Évora|the Roman Temple of Évora
faro|Faro||O|cliffs|Mũi đá Ponta da Piedade|Ponta da Piedade
guarda|Guarda||C|mountains|Dãy núi Serra da Estrela|the Serra da Estrela
leiria|Leiria||O|lighthouse|Hải đăng Nazaré và sóng lớn|the Nazaré lighthouse and its big waves
lisboa|Lisboa||G|belem_tower|Tháp Belém|Belém Tower
portalegre|Portalegre||C|castle|Lâu đài Marvão|Marvão Castle
porto|Porto||G|railway_bridge|Cầu Dom Luís I và khu Ribeira|the Dom Luís I Bridge and Ribeira
santarem|Santarém||G|church|Tu viện Dòng Chúa Kitô (Tomar)|the Convent of Christ in Tomar
setubal|Setúbal||O|beach|Bãi biển Arrábida|the beaches of Arrábida
viana-do-castelo|Viana do Castelo||C|basilica_dome|Thánh đường Santa Luzia|the Sanctuary of Santa Luzia
vila-real|Vila Real||G|vineyard|Vườn nho thung lũng Douro|the Douro Valley vineyards
viseu|Viseu||C|cathedral|Nhà thờ lớn Viseu|Viseu Cathedral
acores|Açores||O|lake|Hồ miệng núi lửa Sete Cidades|the crater lakes of Sete Cidades
madeira|Madeira||O|island|Bán đảo Ponta de São Lourenço|the Ponta de São Lourenço
"""

AD = """
canillo|Canillo||C|church|Thánh đường Meritxell|the Sanctuary of Meritxell
encamp|Encamp||C|cable_car|Cáp treo Funicamp|the Funicamp cable car
ordino|Ordino||C|lake|Hồ Tristaina|the Tristaina Lakes
la-massana|La Massana||C|chalet|Khu trượt tuyết Pal-Arinsal|the Pal-Arinsal ski area
andorra-la-vella|Andorra la Vella||C|river|Sông Valira qua phố cổ|the Valira river through the old town
sant-julia-de-loria|Sant Julià de Lòria||C|forest|Công viên rừng Naturlandia|the Naturlandia mountain park
escaldes-engordany|Escaldes-Engordany||G|mountains|Thung lũng Madriu-Perafita-Claror|the Madriu-Perafita-Claror Valley
"""

BLOCKS = {"GB": GB, "IE": IE, "IM": IM, "JE": JE, "GG": GG, "GI": GI, "ES": ES, "PT": PT, "AD": AD}
