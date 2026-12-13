# Vùng hải ngoại của Pháp (3 khối theo đại dương, đều là FR — build.ISO_ALIAS) + Greenland (GL, thuộc Vương quốc Đan Mạch, địa lý Bắc Mỹ)
REGION = {"FR_AM": "AMC", "FR_AF": "AFE", "FR_OC": "OC", "GL": "AMN"}
COUNTRIES = {
    "GL": dict(name="GREENLAND", en="Greenland", native="", icon="iceberg", lm_vi="Vịnh băng Ilulissat", lm_en="the Ilulissat Icefjord"),
}
COUNTRY_EN = {"FR_AM": "FRANCE", "FR_AF": "FRANCE", "FR_OC": "FRANCE", "GL": "GREENLAND"}
BLOCKS = {
"FR_AM": """
guadeloupe|Guadeloupe||O|volcano|Núi lửa La Soufrière và Vườn quốc gia Guadeloupe|La Soufrière in Guadeloupe National Park
martinique|Martinique||O|volcano_smoke|Núi lửa Pelée|Mount Pelée
guyane|Guyane||R|rocket|Trung tâm vũ trụ Guyana ở Kourou|the Guiana Space Centre in Kourou
saint-martin|Saint-Martin||O|beach|Biển Orient Bay|Orient Bay beach
saint-barthelemy|Saint-Barthélemy||O|boat|Cảng Gustavia|Gustavia harbour
saint-pierre-et-miquelon|Saint-Pierre-et-Miquelon||O|lighthouse|Hải đăng Pointe aux Canons|the Pointe aux Canons lighthouse
""",
"FR_AF": """
la-reunion|La Réunion||G|volcano_smoke|Núi lửa Piton de la Fournaise|Piton de la Fournaise volcano
mayotte|Mayotte||O|island|Phá san hô Mayotte|the Mayotte lagoon
terres-australes|Terres australes et antarctiques||R|penguin|Chim cánh cụt quần đảo Crozet và Kerguelen|the penguins of Crozet and Kerguelen
""",
"FR_OC": """
nouvelle-caledonie|Nouvelle-Calédonie||O|kanak_hut|Nhà mái nón Kanak – Trung tâm văn hoá Tjibaou|the Kanak great houses of the Tjibaou Cultural Centre
polynesie-francaise|Polynésie française||O|water_villa|Đảo Bora Bora|Bora Bora
wallis-et-futuna|Wallis-et-Futuna||O|church|Nhà thờ chính toà Mata-Utu|Mata-Utu Cathedral
clipperton|Clipperton||R|island|Đảo san hô Clipperton|Clipperton Atoll
""",
"GL": """
sermersooq|Sermersooq||C|gabled_houses|Nhà gỗ sặc sỡ ở thủ phủ Nuuk|the colourful houses of Nuuk
avannaata|Avannaata||G|iceberg|Vịnh băng Ilulissat|the Ilulissat Icefjord
qeqertalik|Qeqertalik||O|whale_tail|Cá voi vịnh Disko|the whales of Disko Bay
qeqqata|Qeqqata||G|reindeer|Vùng săn Aasivissuit – Nipisat|the Aasivissuit – Nipisat hunting grounds
kujalleq|Kujalleq||G|ruins|Trang trại Bắc Âu cổ Kujataa|the Norse farms of Kujataa
northeast-greenland|Northeast Greenland||C|aurora|Bắc cực quang trên Vườn quốc gia Đông Bắc Greenland|the northern lights over Northeast Greenland National Park
""",
}
