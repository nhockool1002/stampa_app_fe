# Vùng cực: Châu Nam Cực (AQ — chia theo điểm địa lý, không theo yêu sách lãnh thổ), Bắc Cực (ARC — mã riêng, không phải ISO),
# Đảo Bouvet (BV), Đảo Heard & McDonald (HM), Nam Georgia & Quần đảo Nam Sandwich (GS)
REGION = "PO"
COUNTRIES = {
    "AQ": dict(name="ANTARCTICA", en="Antarctica", native="", icon="pole_marker", lm_vi="Cột mốc Cực Nam địa lý", lm_en="the geographic South Pole marker"),
    "ARC": dict(name="ARCTIC", en="Arctic", native="", icon="polar_bear", lm_vi="Gấu Bắc Cực trên băng trôi", lm_en="polar bears on the Arctic sea ice"),
    "BV": dict(name="BOUVET ISLAND", en="Bouvet Island", native="", icon="glacier", lm_vi="Chỏm băng phủ kín đảo Bouvet", lm_en="the ice cap of Bouvet Island"),
    "HM": dict(name="HEARD & MCDONALD", en="Heard Island and McDonald Islands", native="", icon="volcano_smoke", lm_vi="Núi lửa Big Ben trên đảo Heard", lm_en="Big Ben volcano on Heard Island"),
    "GS": dict(name="SOUTH GEORGIA", en="South Georgia and the South Sandwich Islands", native="", icon="penguin", lm_vi="Đàn chim cánh cụt vua ở vịnh St Andrews", lm_en="the king penguins of St Andrews Bay"),
}
COUNTRY_EN = {"AQ": "ANTARCTICA", "ARC": "ARCTIC", "BV": "BOUVET ISLAND", "HM": "HEARD & MCDONALD", "GS": "SOUTH GEORGIA"}
BLOCKS = {
"AQ": """
south-pole|South Pole||R|pole_marker|Cột mốc Cực Nam địa lý|the geographic South Pole marker
antarctic-peninsula|Antarctic Peninsula||O|penguin|Đàn chim cánh cụt Gentoo và Adélie trên Bán đảo Nam Cực|the gentoo and Adélie penguins of the Antarctic Peninsula
lemaire-channel|Lemaire Channel||O|fjord|Eo biển hẹp giữa vách núi băng của Kênh Lemaire|the ice-walled straits of the Lemaire Channel
deception-island|Deception Island||O|volcano|Miệng núi lửa ngập nước ở vịnh Whalers|the flooded volcanic caldera of Whalers Bay
vinson-massif|Vinson Massif||C|peak_flag|Đỉnh Vinson – nóc nhà Nam Cực|Mount Vinson, the roof of Antarctica
mount-erebus|Mount Erebus||C|volcano_smoke|Hồ dung nham núi lửa Erebus|the lava lake of Mount Erebus
ross-ice-shelf|Ross Ice Shelf||C|iceberg|Vách băng của Thềm băng Ross|the ice front of the Ross Ice Shelf
ross-sea|Ross Sea||O|whale_tail|Cá voi trên biển Ross|the whales of the Ross Sea
mcmurdo-dry-valleys|McMurdo Dry Valleys||C|glacier|Sông băng Taylor và thác Blood Falls ở Thung lũng Khô McMurdo|the Taylor Glacier and Blood Falls in the McMurdo Dry Valleys
transantarctic-mountains|Transantarctic Mountains||C|mountains|Dãy núi Xuyên Nam Cực|the Transantarctic Mountains
weddell-sea|Weddell Sea||O|seal|Hải cẩu Weddell trên băng biển Weddell|the Weddell seals of the Weddell Sea
queen-maud-land|Queen Maud Land||C|penguin|Đàn chim cánh cụt hoàng đế ở vịnh Atka|the emperor penguins of Atka Bay
lake-vostok|Lake Vostok||C|lake|Hồ ngầm Vostok dưới lớp băng|the subglacial Lake Vostok
concordia-station|Concordia Station||R|research_station|Trạm nghiên cứu Concordia trên Dome C|Concordia research station on Dome C
antarctic-plateau|Antarctic Plateau||C|aurora|Cực quang phương Nam trên Cao nguyên Nam Cực|the southern lights over the Antarctic Plateau
""",
"ARC": """
north-pole|North Pole||R|pole_marker|Điểm Cực Bắc địa lý|the geographic North Pole
arctic-ocean-pack-ice|Arctic Ocean Pack Ice||C|iceberg|Băng trôi Bắc Băng Dương|the drifting pack ice of the Arctic Ocean
arctic-circle|Arctic Circle||R|equator|Cột mốc Vòng Bắc Cực|the Arctic Circle marker
franz-josef-land|Franz Josef Land||O|cliffs|Vách đá chim biển Rubini Rock|the seabird cliffs of Rubini Rock
wrangel-island|Wrangel Island||O|polar_bear|Hang ổ gấu Bắc Cực trên đảo Wrangel|the polar bear dens of Wrangel Island
severnaya-zemlya|Severnaya Zemlya||O|glacier|Chỏm băng quần đảo Severnaya Zemlya|the ice caps of Severnaya Zemlya
northwest-passage|Northwest Passage||O|boat|Hải trình Hành lang Tây Bắc|the Northwest Passage sea route
canadian-arctic-archipelago|Canadian Arctic Archipelago||O|igloo|Lều tuyết igloo của người Inuit|the Inuit snow igloo
beaufort-sea|Beaufort Sea||O|whale_tail|Cá voi trắng beluga ở biển Beaufort|the beluga whales of the Beaufort Sea
arctic-tundra|Arctic Tundra||C|dog_sled|Xe trượt tuyết chó kéo trên lãnh nguyên|dog sledding across the Arctic tundra
aurora-borealis|Aurora Borealis||C|aurora|Bắc cực quang|the northern lights
""",
"BV": """
bouvetoya|Bouvetøya||O|glacier|Chỏm băng phủ kín đảo Bouvet|the ice cap of Bouvet Island
""",
"HM": """
heard-island|Heard Island||O|volcano_smoke|Núi lửa Big Ben và đỉnh Mawson|Big Ben volcano and Mawson Peak
mcdonald-islands|McDonald Islands||O|seal|Hải cẩu voi trên quần đảo McDonald|the elephant seals of the McDonald Islands
""",
"GS": """
grytviken|Grytviken||C|church|Nhà thờ Na Uy ở Grytviken|the Norwegian church at Grytviken
st-andrews-bay|St Andrews Bay||O|penguin|Đàn chim cánh cụt vua ở vịnh St Andrews|the king penguin colony of St Andrews Bay
south-sandwich-islands|South Sandwich Islands||O|volcano|Núi lửa Michael trên đảo Saunders|Mount Michael volcano on Saunders Island
""",
}
