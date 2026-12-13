# Vùng châu Á bổ sung: Bán đảo Sinai (khối EG_SINAI — alias EG; dấu quốc gia Ai Cập + các tỉnh còn lại ở module châu Phi), đảo Christmas & quần đảo Cocos (Keeling) (lãnh thổ hải ngoại của Úc, nằm ở Ấn Độ Dương cạnh Java)
REGION = {"EG_SINAI": "WA", "CX": "SEA", "CC": "SEA"}
COUNTRIES = {
    "CX": dict(name="CHRISTMAS ISLAND", en="Christmas Island", native="", icon="crab", lm_vi="Cua đỏ di cư", lm_en="the red crab migration"),
    "CC": dict(name="COCOS ISLANDS", en="the Cocos (Keeling) Islands", native="", icon="island", lm_vi="Đảo san hô Cocos", lm_en="the Cocos atoll"),
}
COUNTRY_EN = {"EG_SINAI": "EGYPT", "CX": "CHRISTMAS ISLAND", "CC": "COCOS ISLANDS"}
BLOCKS = {
"EG_SINAI": """
north-sinai|North Sinai|شمال سيناء|O|beach|Biển El Arish|the El Arish beaches
south-sinai|South Sinai|جنوب سيناء|G|fort|Núi Sinai – Tu viện Thánh Catherine|Mount Sinai and Saint Catherine's Monastery
""",
"CX": """
flying-fish-cove|Flying Fish Cove||O|beach|Vịnh Flying Fish Cove|Flying Fish Cove
christmas-island-np|Christmas Island NP||C|crab|Cua đỏ di cư – Vườn quốc gia Đảo Christmas|the red crab migration in Christmas Island National Park
""",
"CC": """
west-island|West Island||O|island|Đảo West Island và phá san hô|West Island and its lagoon
home-island|Home Island||O|boat|Làng Mã Lai Cocos trên Home Island|the Cocos Malay village on Home Island
""",
}
