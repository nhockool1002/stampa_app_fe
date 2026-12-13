# Danh sách điểm đến cho bộ dấu Stampa — VN (63 tỉnh trước sáp nhập), TH (77), LA (18), KH (25).
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc (chữ địa phương, '' nếu trùng Latin) | khuôn | icon | địa danh VI | địa danh EN
# Khuôn: C = tròn (thành phố/thiên nhiên), R = chữ nhật (cửa khẩu/điểm cực), O = oval (biển đảo/vịnh), G = bát giác (UNESCO/cố đô)

COUNTRIES = {
    "VN": dict(name="VIỆT NAM", en="Vietnam", native="", top="VIỆT NAM • VN", icon="lotus",
               lm_vi="Hoa sen", lm_en="the lotus"),
    "TH": dict(name="THAILAND", en="Thailand", native="ประเทศไทย", top="ประเทศไทย • TH", icon="prang",
               lm_vi="Tháp prang Wat Arun", lm_en="Wat Arun's prang"),
    "LA": dict(name="LAOS", en="Laos", native="ລາວ", top="ລາວ • LAO PDR • LA", icon="that_luang",
               lm_vi="Pha That Luang", lm_en="Pha That Luang"),
    "KH": dict(name="CAMBODIA", en="Cambodia", native="កម្ពុជា", top="កម្ពុជា • CAMBODIA • KH", icon="angkor",
               lm_vi="Angkor Wat", lm_en="Angkor Wat"),
}

VN = """
ha-noi|Hà Nội||C|gate_pavilion|Khuê Văn Các – Văn Miếu|Khuê Văn Các, Temple of Literature
ho-chi-minh|TP. Hồ Chí Minh||C|skyline|Tháp Bitexco|Bitexco Tower
hai-phong|Hải Phòng||C|phoenix_flower|Hoa phượng đỏ|red flamboyant blossoms
da-nang|Đà Nẵng||C|dragon_bridge|Cầu Rồng|the Dragon Bridge
can-tho|Cần Thơ||C|boat|Chợ nổi Cái Răng|Cái Răng floating market
an-giang|An Giang||C|palm_sugar|Rặng thốt nốt Bảy Núi|the sugar palms of Bảy Núi
ba-ria-vung-tau|Bà Rịa – Vũng Tàu||O|lighthouse|Hải đăng Vũng Tàu|Vũng Tàu Lighthouse
bac-giang|Bắc Giang||C|lychee|Vải thiều Lục Ngạn|Lục Ngạn lychees
bac-kan|Bắc Kạn||C|lake|Hồ Ba Bể|Ba Bể Lake
bac-lieu|Bạc Liêu||C|wind_turbines|Cánh đồng điện gió|the Bạc Liêu wind farm
bac-ninh|Bắc Ninh||C|pagoda_tower|Tháp Hòa Phong – chùa Dâu|Dâu Pagoda's tower
ben-tre|Bến Tre||C|coconut|Xứ dừa Bến Tre|the coconut groves
binh-dinh|Bình Định||C|cham_tower|Tháp Chăm Bánh Ít|the Bánh Ít Cham towers
binh-duong|Bình Dương||C|vase|Gốm Lái Thiêu|Lái Thiêu pottery
binh-phuoc|Bình Phước||C|forest|Rừng cao su|the rubber forests
binh-thuan|Bình Thuận||C|dunes|Đồi cát Mũi Né|the Mũi Né sand dunes
ca-mau|Cà Mau||R|cape_marker|Mũi Cà Mau – điểm cực Nam|Cà Mau Cape, the southern tip
cao-bang|Cao Bằng||C|waterfall|Thác Bản Giốc|Bản Giốc Waterfall
dak-lak|Đắk Lắk||C|elephant|Voi Buôn Đôn|the Buôn Đôn elephants
dak-nong|Đắk Nông||C|waterfall|Thác Đray Sáp|Đray Sáp Falls
dien-bien|Điện Biên||C|monument|Tượng đài Chiến thắng Điện Biên Phủ|the Điện Biên Phủ Victory Monument
dong-nai|Đồng Nai||C|forest|Vườn quốc gia Nam Cát Tiên|Nam Cát Tiên National Park
dong-thap|Đồng Tháp||C|lotus|Sen Tháp Mười|the Tháp Mười lotus
gia-lai|Gia Lai||C|volcano|Núi lửa Chư Đăng Ya|Chư Đăng Ya volcano
ha-giang|Hà Giang||R|flagpole|Cột cờ Lũng Cú – điểm cực Bắc|Lũng Cú Flag Tower, the northern tip
ha-nam|Hà Nam||C|pagoda_tower|Chùa Tam Chúc|Tam Chúc Pagoda
ha-tinh|Hà Tĩnh||O|beach|Biển Thiên Cầm|Thiên Cầm Beach
hai-duong|Hải Dương||C|temple_gate|Côn Sơn – Kiếp Bạc|the Côn Sơn – Kiếp Bạc temples
hau-giang|Hậu Giang||C|boat|Chợ nổi Ngã Bảy|Ngã Bảy floating market
hoa-binh|Hòa Bình||C|stilt_house|Nhà sàn Mai Châu|the Mai Châu stilt houses
hung-yen|Hưng Yên||C|lychee|Nhãn lồng Hưng Yên|Hưng Yên longans
khanh-hoa|Khánh Hòa||O|island|Vịnh Nha Trang|Nha Trang Bay
kien-giang|Kiên Giang||O|island|Đảo Phú Quốc|Phú Quốc Island
kon-tum|Kon Tum||C|rong_house|Nhà rông Kon Tum|the Kon Tum rông house
lai-chau|Lai Châu||C|mountains|Núi rừng Lai Châu|the Lai Châu highlands
lam-dong|Lâm Đồng||C|pine_hills|Đồi thông Đà Lạt|Đà Lạt's pine hills
lang-son|Lạng Sơn||R|border_gate|Cửa khẩu Hữu Nghị|Hữu Nghị Border Gate
lao-cai|Lào Cai||C|peak_flag|Đỉnh Fansipan|the Fansipan summit
long-an|Long An||C|rice_field|Đồng lúa Long An|the Long An rice fields
nam-dinh|Nam Định||C|church|Nhà thờ đổ Hải Lý|the Hải Lý ruined church
nghe-an|Nghệ An||O|beach|Biển Cửa Lò|Cửa Lò Beach
ninh-binh|Ninh Bình||G|karst_boat|Quần thể Tràng An|the Tràng An landscape
ninh-thuan|Ninh Thuận||C|cham_tower|Tháp Po Klong Garai|the Po Klong Garai towers
phu-tho|Phú Thọ||C|temple_gate|Đền Hùng|the Hùng Kings' Temple
phu-yen|Phú Yên||C|lighthouse|Hải đăng Mũi Điện|Mũi Điện Lighthouse
quang-binh|Quảng Bình||G|cave|Phong Nha – Kẻ Bàng|the Phong Nha caves
quang-nam|Quảng Nam||G|lantern|Phố cổ Hội An|Hội An Ancient Town
quang-ngai|Quảng Ngãi||O|island|Đảo Lý Sơn|Lý Sơn Island
quang-ninh|Quảng Ninh||O|karst_bay|Vịnh Hạ Long|Hạ Long Bay
quang-tri|Quảng Trị||C|bridge_flag|Cầu Hiền Lương|Hiền Lương Bridge
soc-trang|Sóc Trăng||C|khmer_temple|Chùa Dơi|the Bat Pagoda
son-la|Sơn La||C|tea_hills|Đồi chè Mộc Châu|the Mộc Châu tea hills
tay-ninh|Tây Ninh||C|mountains|Núi Bà Đen|Bà Đen Mountain
thai-binh|Thái Bình||C|rice_field|Quê lúa Thái Bình|Thái Bình's rice country
thai-nguyen|Thái Nguyên||C|tea_hills|Đồi chè Tân Cương|the Tân Cương tea hills
thanh-hoa|Thanh Hóa||G|citadel_gate|Thành nhà Hồ|the Hồ Dynasty Citadel
thua-thien-hue|Thừa Thiên Huế||G|citadel_gate|Ngọ Môn – Kinh thành Huế|Ngọ Môn Gate of the Huế Citadel
tien-giang|Tiền Giang||C|lychee|Vườn trái cây Cái Bè|the Cái Bè orchards
tra-vinh|Trà Vinh||C|khmer_temple|Ao Bà Om – chùa Âng|Ao Bà Om and Âng Pagoda
tuyen-quang|Tuyên Quang||C|banyan|Cây đa Tân Trào|the Tân Trào banyan
vinh-long|Vĩnh Long||C|cable_bridge|Cầu Mỹ Thuận|Mỹ Thuận Bridge
vinh-phuc|Vĩnh Phúc||C|mountains|Núi Tam Đảo|the Tam Đảo mountains
yen-bai|Yên Bái||C|rice_terrace|Ruộng bậc thang Mù Cang Chải|the Mù Cang Chải rice terraces
"""

TH = """
bangkok|Bangkok|กรุงเทพมหานคร|C|prang|Wat Arun|Wat Arun
amnat-charoen|Amnat Charoen|อำนาจเจริญ|C|rice_field|Đồng lúa Isan|the Isan rice fields
ang-thong|Ang Thong|อ่างทอง|C|thai_temple|Chùa Wat Muang|Wat Muang
bueng-kan|Bueng Kan|บึงกาฬ|C|mountains|Đá Ba Con Cá Voi|Three Whale Rock
buriram|Buriram|บุรีรัมย์|C|prasat|Thánh địa Phanom Rung|Phanom Rung Sanctuary
chachoengsao|Chachoengsao|ฉะเชิงเทรา|C|thai_temple|Chùa Wat Sothon|Wat Sothon
chai-nat|Chai Nat|ชัยนาท|C|river|Đập Chao Phraya|the Chao Phraya Dam
chaiyaphum|Chaiyaphum|ชัยภูมิ|C|mountains|Vườn đá Pa Hin Ngam|Pa Hin Ngam
chanthaburi|Chanthaburi|จันทบุรี|C|church|Nhà thờ Chanthaburi|Chanthaburi Cathedral
chiang-mai|Chiang Mai|เชียงใหม่|C|hill_chedi|Wat Phra That Doi Suthep|Doi Suthep temple
chiang-rai|Chiang Rai|เชียงราย|C|thai_temple|Chùa Trắng Wat Rong Khun|the White Temple
chonburi|Chonburi|ชลบุรี|O|beach|Biển Pattaya|Pattaya Beach
chumphon|Chumphon|ชุมพร|O|beach|Biển Thung Wua Laen|Thung Wua Laen Beach
kalasin|Kalasin|กาฬสินธุ์|C|lake|Đập Lam Pao|Lam Pao Dam
kamphaeng-phet|Kamphaeng Phet|กำแพงเพชร|G|chedi|Công viên lịch sử Kamphaeng Phet|Kamphaeng Phet Historical Park
kanchanaburi|Kanchanaburi|กาญจนบุรี|C|railway_bridge|Cầu sông Kwai|the Bridge on the River Kwai
khon-kaen|Khon Kaen|ขอนแก่น|C|pagoda_tower|Tháp 9 tầng Phra Mahathat Kaen Nakhon|Phra Mahathat Kaen Nakhon
krabi|Krabi|กระบี่|O|karst_bay|Bán đảo Railay|Railay
lampang|Lampang|ลำปาง|C|thai_temple|Wat Phra That Lampang Luang|Wat Phra That Lampang Luang
lamphun|Lamphun|ลำพูน|C|chedi|Wat Phra That Hariphunchai|Wat Phra That Hariphunchai
loei|Loei|เลย|C|mountains|Núi Phu Kradueng|Phu Kradueng
lopburi|Lopburi|ลพบุรี|C|prang|Phra Prang Sam Yot|Phra Prang Sam Yot
mae-hong-son|Mae Hong Son|แม่ฮ่องสอน|C|pine_hills|Hồ Pang Ung|Pang Ung Lake
maha-sarakham|Maha Sarakham|มหาสารคาม|C|chedi|Phra That Na Dun|Phra That Na Dun
mukdahan|Mukdahan|มุกดาหาร|R|bridge_flag|Cầu Hữu nghị Thái – Lào 2|the 2nd Thai–Lao Friendship Bridge
nakhon-nayok|Nakhon Nayok|นครนายก|C|waterfall|Thác Nang Rong|Nang Rong Waterfall
nakhon-pathom|Nakhon Pathom|นครปฐม|C|chedi|Phra Pathom Chedi|Phra Pathom Chedi
nakhon-phanom|Nakhon Phanom|นครพนม|C|that_luang|Phra That Phanom|Phra That Phanom
nakhon-ratchasima|Nakhon Ratchasima|นครราชสีมา|C|prasat|Prasat Hin Phimai|Phimai Historical Park
nakhon-sawan|Nakhon Sawan|นครสวรรค์|C|river|Khởi nguồn sông Chao Phraya|the source of the Chao Phraya
nakhon-si-thammarat|Nakhon Si Thammarat|นครศรีธรรมราช|C|chedi|Wat Phra Mahathat|Wat Phra Mahathat
nan|Nan|น่าน|C|thai_temple|Wat Phumin|Wat Phumin
narathiwat|Narathiwat|นราธิวาส|C|mosque|Thánh đường Wadi Al-Husen|Wadi Al-Husen Mosque
nong-bua-lamphu|Nong Bua Lamphu|หนองบัวลำภู|C|cave|Hang Erawan|Erawan Cave
nong-khai|Nong Khai|หนองคาย|R|bridge_flag|Cầu Hữu nghị Thái – Lào|the Thai–Lao Friendship Bridge
nonthaburi|Nonthaburi|นนทบุรี|C|vase|Gốm đảo Ko Kret|Ko Kret pottery
pathum-thani|Pathum Thani|ปทุมธานี|C|lotus|Hoa sen Pathum Thani|Pathum Thani's lotus
pattani|Pattani|ปัตตานี|C|mosque|Thánh đường trung tâm Pattani|Pattani Central Mosque
phang-nga|Phang Nga|พังงา|O|karst_bay|Vịnh Phang Nga|Phang Nga Bay
phatthalung|Phatthalung|พัทลุง|C|lake|Hồ Thale Noi|Thale Noi Lake
phayao|Phayao|พะเยา|C|lake|Hồ Kwan Phayao|Kwan Phayao Lake
phetchabun|Phetchabun|เพชรบูรณ์|C|mountains|Núi Khao Kho|Khao Kho
phetchaburi|Phetchaburi|เพชรบุรี|C|hill_chedi|Cung điện Phra Nakhon Khiri|Phra Nakhon Khiri
phichit|Phichit|พิจิตร|C|river|Sông Nan|the Nan River
phitsanulok|Phitsanulok|พิษณุโลก|C|thai_temple|Wat Phra Si Rattana Mahathat|Wat Phra Si Rattana Mahathat
ayutthaya|Ayutthaya|พระนครศรีอยุธยา|G|prang|Cố đô Ayutthaya|Ayutthaya Historical Park
phrae|Phrae|แพร่|C|stilt_house|Nhà gỗ tếch Vongburi|Vongburi teak house
phuket|Phuket|ภูเก็ต|O|island|Đảo Phuket|Phuket Island
prachinburi|Prachinburi|ปราจีนบุรี|C|forest|Rừng Thap Lan|the Thap Lan forests
prachuap-khiri-khan|Prachuap Khiri Khan|ประจวบคีรีขันธ์|O|beach|Biển Hua Hin|Hua Hin Beach
ranong|Ranong|ระนอง|O|island|Đảo Koh Phayam|Koh Phayam
ratchaburi|Ratchaburi|ราชบุรี|C|boat|Chợ nổi Damnoen Saduak|Damnoen Saduak floating market
rayong|Rayong|ระยอง|O|island|Đảo Koh Samet|Koh Samet
roi-et|Roi Et|ร้อยเอ็ด|C|chedi|Phra Maha Chedi Chai Mongkol|Phra Maha Chedi Chai Mongkol
sa-kaeo|Sa Kaeo|สระแก้ว|R|border_gate|Cửa khẩu Aranyaprathet|the Aranyaprathet crossing
sakon-nakhon|Sakon Nakhon|สกลนคร|C|chedi|Phra That Choeng Chum|Phra That Choeng Chum
samut-prakan|Samut Prakan|สมุทรปราการ|C|thai_temple|Thành cổ Muang Boran|the Ancient City
samut-sakhon|Samut Sakhon|สมุทรสาคร|C|boat|Cảng cá Mahachai|Mahachai fishing port
samut-songkhram|Samut Songkhram|สมุทรสงคราม|C|boat|Chợ nổi Amphawa|Amphawa floating market
saraburi|Saraburi|สระบุรี|C|thai_temple|Wat Phra Phutthabat|Wat Phra Phutthabat
satun|Satun|สตูล|O|island|Đảo Koh Lipe|Koh Lipe
sing-buri|Sing Buri|สิงห์บุรี|C|rice_field|Đồng lúa Sing Buri|the Sing Buri rice fields
sisaket|Sisaket|ศรีสะเกษ|C|prasat|Prasat Sa Kamphaeng Yai|Prasat Sa Kamphaeng Yai
songkhla|Songkhla|สงขลา|O|beach|Biển Samila|Samila Beach
sukhothai|Sukhothai|สุโขทัย|G|chedi|Cố đô Sukhothai|Sukhothai Historical Park
suphan-buri|Suphan Buri|สุพรรณบุรี|C|rice_field|Đồng lúa Suphan Buri|the Suphan Buri rice fields
surat-thani|Surat Thani|สุราษฎร์ธานี|O|island|Đảo Koh Samui|Koh Samui
surin|Surin|สุรินทร์|C|elephant|Làng voi Surin|the Surin Elephant Village
tak|Tak|ตาก|C|waterfall|Thác Thi Lo Su|Thi Lo Su Waterfall
trang|Trang|ตรัง|O|karst_bay|Quần đảo Trang|the Trang islands
trat|Trat|ตราด|O|island|Đảo Koh Chang|Koh Chang
ubon-ratchathani|Ubon Ratchathani|อุบลราชธานี|C|mountains|Vách đá Pha Taem|the Pha Taem cliffs
udon-thani|Udon Thani|อุดรธานี|C|lotus|Biển sen đỏ Nong Han|the Red Lotus Sea
uthai-thani|Uthai Thani|อุทัยธานี|C|thai_temple|Wat Tha Sung|Wat Tha Sung
uttaradit|Uttaradit|อุตรดิตถ์|C|lake|Đập Sirikit|Sirikit Dam
yala|Yala|ยะลา|C|mosque|Thánh đường trung tâm Yala|Yala Central Mosque
yasothon|Yasothon|ยโสธร|C|rocket|Lễ hội pháo thăng thiên Bun Bang Fai|the Bun Bang Fai rockets
"""

LA = """
vientiane-capital|Vientiane|ນະຄອນຫຼວງວຽງຈັນ|C|that_luang|Pha That Luang|Pha That Luang
attapeu|Attapeu|ອັດຕະປື|C|river|Sông Sekong|the Sekong River
bokeo|Bokeo|ບໍ່ແກ້ວ|C|river|Tam Giác Vàng|the Golden Triangle
bolikhamxai|Bolikhamxai|ບໍລິຄຳໄຊ|C|forest|Khu bảo tồn Nam Kading|Nam Kading reserve
champasak|Champasak|ຈຳປາສັກ|G|prasat|Đền Wat Phou|Wat Phou
houaphanh|Houaphanh|ຫົວພັນ|C|cave|Hang Viêng Xay|the Viengxay Caves
khammouane|Khammouane|ຄຳມ່ວນ|C|cave|Hang Kong Lor|Kong Lor Cave
luang-namtha|Luang Namtha|ຫຼວງນ້ຳທາ|C|forest|Khu bảo tồn Nam Ha|Nam Ha reserve
luang-prabang|Luang Prabang|ຫຼວງພະບາງ|G|thai_temple|Wat Xieng Thong|Wat Xieng Thong
oudomxay|Oudomxay|ອຸດົມໄຊ|C|mountains|Núi rừng Oudomxay|the Oudomxay highlands
phongsaly|Phongsaly|ຜົ້ງສາລີ|C|tea_hills|Chè cổ thụ Phongsaly|Phongsaly's ancient tea
salavan|Salavan|ສາລະວັນ|C|waterfall|Thác Tad Lo|Tad Lo Waterfall
savannakhet|Savannakhet|ສະຫວັນນະເຂດ|C|that_luang|That Ing Hang|That Ing Hang
sekong|Sekong|ເຊກອງ|C|waterfall|Thác nước Sekong|the Sekong waterfalls
vientiane-province|Vientiane Province|ແຂວງວຽງຈັນ|C|karst_boat|Vang Vieng|Vang Vieng
xayaboury|Xayaboury|ໄຊຍະບູລີ|C|elephant|Lễ hội voi Xayaboury|the Elephant Festival
xaisomboun|Xaisomboun|ໄຊສົມບູນ|C|mountains|Núi Phou Bia|Phou Bia
xiangkhouang|Xiangkhouang|ຊຽງຂວາງ|G|jar|Cánh đồng Chum|the Plain of Jars
"""

KH = """
phnom-penh|Phnom Penh|ភ្នំពេញ|C|royal_palace|Hoàng cung Phnôm Pênh|the Royal Palace
banteay-meanchey|Banteay Meanchey|បន្ទាយមានជ័យ|R|border_gate|Cửa khẩu Poipet|the Poipet crossing
battambang|Battambang|បាត់ដំបង|C|prasat|Đền Wat Ek Phnom|Wat Ek Phnom
kampong-cham|Kampong Cham|កំពង់ចាម|C|river|Sông Mê Kông – Koh Paen|the Mekong at Koh Paen
kampong-chhnang|Kampong Chhnang|កំពង់ឆ្នាំង|C|vase|Gốm Kampong Chhnang|Kampong Chhnang pottery
kampong-speu|Kampong Speu|កំពង់ស្ពឺ|C|palm_sugar|Hàng thốt nốt|the sugar palms
kampong-thom|Kampong Thom|កំពង់ធំ|G|prasat|Sambor Prei Kuk|Sambor Prei Kuk
kampot|Kampot|កំពត|C|mountains|Núi Bokor|Bokor Mountain
kandal|Kandal|កណ្ដាល|C|river|Sông Mê Kông|the Mekong
kep|Kep|កែប|O|crab|Chợ cua Kep|the Kep Crab Market
koh-kong|Koh Kong|កោះកុង|C|waterfall|Thác Tatai|Tatai Waterfall
kratie|Kratié|ក្រចេះ|C|dolphin|Cá heo Irrawaddy|the Irrawaddy dolphins
mondulkiri|Mondulkiri|មណ្ឌលគិរី|C|waterfall|Thác Bou Sra|Bou Sra Waterfall
oddar-meanchey|Oddar Meanchey|ឧត្ដរមានជ័យ|C|forest|Rừng Oddar Meanchey|the Oddar Meanchey forests
pailin|Pailin|ប៉ៃលិន|C|mountains|Núi Phnom Yat|Phnom Yat
preah-sihanouk|Preah Sihanouk|ព្រះសីហនុ|O|island|Đảo Koh Rong|Koh Rong
preah-vihear|Preah Vihear|ព្រះវិហារ|G|prasat|Đền Preah Vihear|Preah Vihear Temple
prey-veng|Prey Veng|ព្រៃវែង|C|rice_field|Đồng lúa Prey Veng|the Prey Veng rice fields
pursat|Pursat|ពោធិ៍សាត់|C|mountains|Dãy Cardamom|the Cardamom Mountains
ratanakiri|Ratanakiri|រតនគិរី|C|lake|Hồ núi lửa Yeak Laom|Yeak Laom crater lake
siem-reap|Siem Reap|សៀមរាប|G|angkor|Angkor Wat|Angkor Wat
stung-treng|Stung Treng|ស្ទឹងត្រែង|C|waterfall|Thác Sopheakmit|Sopheakmit Falls
svay-rieng|Svay Rieng|ស្វាយរៀង|R|border_gate|Cửa khẩu Bavet|the Bavet crossing
takeo|Takéo|តាកែវ|C|hill_chedi|Đền Phnom Chisor|Phnom Chisor
tboung-khmum|Tboung Khmum|ត្បូងឃ្មុំ|C|forest|Rừng cao su|the rubber plantations
"""

ISO = {"VN": "VN", "TH": "TH", "LA": "LA", "KH": "KH"}
COUNTRY_EN = {"VN": "VIỆT NAM", "TH": "THAILAND", "LA": "LAOS", "KH": "CAMBODIA", "MM": "MYANMAR", "MY": "MALAYSIA",
              "SG": "SINGAPORE", "ID": "INDONESIA", "PH": "PHILIPPINES", "BN": "BRUNEI", "TL": "TIMOR-LESTE"}


def rows(block):
    out = []
    for line in block.strip().splitlines():
        slug, name, native, frame, icon, lm_vi, lm_en = line.split("|")
        out.append(dict(slug=slug, name=name, native=native, frame=frame, icon=icon, lm_vi=lm_vi, lm_en=lm_en))
    return out



COUNTRIES.update({
    "MM": dict(name="MYANMAR", en="Myanmar", native="မြန်မာ", icon="chedi", lm_vi="Chùa Shwedagon", lm_en="Shwedagon Pagoda"),
    "MY": dict(name="MALAYSIA", en="Malaysia", native="", icon="twin_towers", lm_vi="Tháp đôi Petronas", lm_en="the Petronas Towers"),
    "SG": dict(name="SINGAPORE", en="Singapore", native="", icon="marina_bay", lm_vi="Marina Bay Sands", lm_en="Marina Bay Sands"),
    "ID": dict(name="INDONESIA", en="Indonesia", native="", icon="stupa_terrace", lm_vi="Đền Borobudur", lm_en="Borobudur"),
    "PH": dict(name="PHILIPPINES", en="the Philippines", native="", icon="rice_terrace", lm_vi="Ruộng bậc thang Banaue", lm_en="the Banaue rice terraces"),
    "BN": dict(name="BRUNEI", en="Brunei", native="", icon="mosque", lm_vi="Thánh đường Omar Ali Saifuddien", lm_en="Omar Ali Saifuddien Mosque"),
    "TL": dict(name="TIMOR-LESTE", en="Timor-Leste", native="", icon="statue", lm_vi="Tượng Cristo Rei", lm_en="Cristo Rei of Dili"),
})

MM = """
naypyidaw|Naypyidaw|နေပြည်တော်|C|chedi|Chùa Uppatasanti|Uppatasanti Pagoda
yangon|Yangon|ရန်ကုန်|C|chedi|Chùa Shwedagon|Shwedagon Pagoda
mandalay|Mandalay|မန္တလေး|G|bagan|Quần thể đền Bagan|the temples of Bagan
ayeyarwady|Ayeyarwady|ဧရာဝတီ|O|beach|Biển Ngwe Saung|Ngwe Saung Beach
bago|Bago|ပဲခူး|C|chedi|Chùa Shwemawdaw|Shwemawdaw Pagoda
magway|Magway|မကွေး|C|river|Sông Ayeyarwady|the Ayeyarwady River
sagaing|Sagaing|စစ်ကိုင်း|C|hill_chedi|Đồi chùa Sagaing|Sagaing Hill
tanintharyi|Tanintharyi|တနင်္သာရီ|O|island|Quần đảo Mergui|the Mergui Archipelago
chin|Chin|ချင်း|C|mountains|Núi Victoria|Mount Victoria
kachin|Kachin|ကချင်|R|peak_flag|Đỉnh Hkakabo Razi – điểm cực Bắc|Hkakabo Razi, the northern tip
kayah|Kayah|ကယား|C|mountains|Núi Taungkwe|Taungkwe Hill
kayin|Kayin|ကရင်|C|cave|Hang Saddan|Saddan Cave
mon|Mon|မွန်|C|golden_rock|Hòn đá vàng Kyaiktiyo|the Golden Rock
rakhine|Rakhine|ရခိုင်|G|chedi|Phố cổ Mrauk U|Mrauk U
shan|Shan|ရှမ်း|C|inle_fisher|Ngư dân hồ Inle|the Inle Lake fishermen
"""

MY = """
kuala-lumpur|Kuala Lumpur||C|twin_towers|Tháp đôi Petronas|the Petronas Towers
putrajaya|Putrajaya||C|mosque|Thánh đường Putra|Putra Mosque
labuan|Labuan||O|island|Đảo Labuan|Labuan Island
johor|Johor||R|cape_marker|Tanjung Piai – cực Nam lục địa Á|Tanjung Piai, tip of mainland Asia
kedah|Kedah||O|karst_bay|Quần đảo Langkawi|Langkawi
kelantan|Kelantan||C|kite|Diều Wau Bulan|the Wau Bulan moon kite
malacca|Malacca||G|church|Phố cổ Malacca|historic Malacca
negeri-sembilan|Negeri Sembilan||C|rumah_gadang|Nhà mái sừng Minangkabau|the Minangkabau horn roofs
pahang|Pahang||C|tea_hills|Cao nguyên Cameron|the Cameron Highlands
penang|Penang||G|pagoda_tower|Chùa Kek Lok Si – George Town|Kek Lok Si, George Town
perak|Perak||C|cave|Đền hang Ipoh|Ipoh's cave temples
perlis|Perlis||C|rice_field|Đồng lúa Perlis|the Perlis rice fields
sabah|Sabah||C|peak_flag|Núi Kinabalu|Mount Kinabalu
sarawak|Sarawak||G|cave|Vườn quốc gia Gunung Mulu|Gunung Mulu National Park
selangor|Selangor||C|cave|Động Batu|the Batu Caves
terengganu|Terengganu||C|mosque|Thánh đường Pha lê|the Crystal Mosque
"""

SG = """
central|Central Region||C|marina_bay|Marina Bay Sands|Marina Bay Sands
east|East Region||O|beach|Công viên East Coast|East Coast Park
north|North Region||C|forest|Khu đất ngập nước Sungei Buloh|Sungei Buloh Wetland
north-east|North-East Region||O|island|Đảo Pulau Ubin|Pulau Ubin
west|West Region||C|pagoda_tower|Vườn Trung Hoa Jurong|the Jurong Chinese Garden
"""

ID = """
jakarta|Jakarta||C|monas|Tháp Monas|the Monas tower
aceh|Aceh||C|mosque|Thánh đường Baiturrahman|Baiturrahman Grand Mosque
north-sumatra|North Sumatra||C|lake|Hồ Toba|Lake Toba
west-sumatra|West Sumatra||C|rumah_gadang|Nhà Rumah Gadang|the Rumah Gadang houses
riau|Riau||C|river|Sông Siak|the Siak River
riau-islands|Riau Islands||O|island|Đảo Bintan|Bintan Island
jambi|Jambi||C|candi|Đền Muaro Jambi|the Muaro Jambi temples
bengkulu|Bengkulu||C|rafflesia|Hoa Rafflesia|the Rafflesia flower
south-sumatra|South Sumatra||C|ampera|Cầu Ampera|Ampera Bridge
bangka-belitung|Bangka Belitung||O|island|Bãi đá granite Belitung|Belitung's granite beaches
lampung|Lampung||C|elephant|Voi Way Kambas|the Way Kambas elephants
banten|Banten||C|lighthouse|Hải đăng Anyer|Anyer Lighthouse
west-java|West Java||C|volcano_smoke|Núi lửa Tangkuban Perahu|Tangkuban Perahu volcano
central-java|Central Java||G|stupa_terrace|Đền Borobudur|Borobudur
yogyakarta|Yogyakarta||G|candi|Đền Prambanan|Prambanan
east-java|East Java||C|volcano_smoke|Núi lửa Bromo|Mount Bromo
bali|Bali||C|split_gate|Cổng đền Candi Bentar|the Candi Bentar split gates
west-nusa-tenggara|West Nusa Tenggara||C|peak_flag|Núi Rinjani|Mount Rinjani
east-nusa-tenggara|East Nusa Tenggara||O|komodo|Rồng Komodo|the Komodo dragons
west-kalimantan|West Kalimantan||C|equator|Tượng đài Xích đạo Pontianak|the Pontianak Equator Monument
central-kalimantan|Central Kalimantan||C|forest|Vườn quốc gia Tanjung Puting|Tanjung Puting National Park
south-kalimantan|South Kalimantan||C|boat|Chợ nổi Lok Baintan|Lok Baintan floating market
east-kalimantan|East Kalimantan||O|island|Quần đảo Derawan|the Derawan Islands
north-kalimantan|North Kalimantan||C|river|Sông Kayan|the Kayan River
north-sulawesi|North Sulawesi||O|island|Đảo Bunaken|Bunaken
gorontalo|Gorontalo||O|whale_shark|Cá mập voi Botubarani|the Botubarani whale sharks
central-sulawesi|Central Sulawesi||C|lake|Hồ Poso|Lake Poso
west-sulawesi|West Sulawesi||C|boat|Thuyền buồm Sandeq|the Sandeq sailboats
south-sulawesi|South Sulawesi||C|tongkonan|Nhà Tongkonan Toraja|the Toraja tongkonan houses
southeast-sulawesi|Southeast Sulawesi||O|island|Quần đảo Wakatobi|Wakatobi
maluku|Maluku||O|island|Quần đảo Banda|the Banda Islands
north-maluku|North Maluku||C|volcano_smoke|Núi lửa Gamalama|Mount Gamalama
papua|Papua||C|lake|Hồ Sentani|Lake Sentani
west-papua|West Papua||O|whale_shark|Vịnh Cenderawasih|Cenderawasih Bay
south-papua|South Papua||C|forest|Vườn quốc gia Wasur|Wasur National Park
central-papua|Central Papua||C|peak_flag|Đỉnh Puncak Jaya|Puncak Jaya
highland-papua|Highland Papua||C|mountains|Thung lũng Baliem|the Baliem Valley
southwest-papua|Southwest Papua||O|karst_bay|Quần đảo Raja Ampat|Raja Ampat
"""

PH = """
metro-manila|Metro Manila||C|citadel_gate|Thành cổ Intramuros|Intramuros
abra|Abra||C|river|Sông Abra|the Abra River
agusan-del-norte|Agusan del Norte||C|river|Sông Agusan|the Agusan River
agusan-del-sur|Agusan del Sur||C|lake|Đầm lầy Agusan|the Agusan Marsh
aklan|Aklan||O|beach|Đảo Boracay|Boracay
albay|Albay||C|volcano_smoke|Núi lửa Mayon|Mayon Volcano
antique|Antique||C|mountains|Núi Madja-as|Mount Madja-as
apayao|Apayao||C|river|Sông Apayao|the Apayao River
aurora|Aurora||O|beach|Biển Baler|Baler Beach
basilan|Basilan||O|island|Đảo Basilan|Basilan Island
bataan|Bataan||C|peak_flag|Núi Samat|Mount Samat
batanes|Batanes||R|lighthouse|Hải đăng Basco – cực Bắc|Basco Lighthouse, the northern tip
batangas|Batangas||C|volcano_smoke|Núi lửa Taal|Taal Volcano
benguet|Benguet||C|pine_hills|Đồi thông Baguio|Baguio's pine hills
biliran|Biliran||C|waterfall|Thác Biliran|the Biliran falls
bohol|Bohol||C|chocolate_hills|Đồi Sô-cô-la|the Chocolate Hills
bukidnon|Bukidnon||C|mountains|Cao nguyên Bukidnon|the Bukidnon highlands
bulacan|Bulacan||C|church|Nhà thờ Barasoain|Barasoain Church
cagayan|Cagayan||C|cave|Hang Callao|Callao Cave
camarines-norte|Camarines Norte||O|island|Quần đảo Calaguas|the Calaguas Islands
camarines-sur|Camarines Sur||C|lake|Hồ Buhi|Lake Buhi
camiguin|Camiguin||O|volcano_smoke|Núi lửa Hibok-Hibok|Hibok-Hibok Volcano
capiz|Capiz||C|crab|Hải sản Capiz|Capiz seafood
catanduanes|Catanduanes||O|beach|Biển Puraran|Puraran Beach
cavite|Cavite||C|flagpole|Đền Aguinaldo|the Aguinaldo Shrine
cebu|Cebu||C|church|Vương cung thánh đường Santo Niño|the Basilica del Santo Niño
cotabato|Cotabato||C|waterfall|Thác Asik-Asik|Asik-Asik Falls
davao-de-oro|Davao de Oro||C|mountains|Núi rừng Davao de Oro|the Davao de Oro highlands
davao-del-norte|Davao del Norte||O|island|Đảo Samal|Samal Island
davao-del-sur|Davao del Sur||C|peak_flag|Núi Apo|Mount Apo
davao-occidental|Davao Occidental||O|island|Đảo Balut|Balut Island
davao-oriental|Davao Oriental||G|mountains|Núi Hamiguitan|Mount Hamiguitan
dinagat-islands|Dinagat Islands||O|island|Quần đảo Dinagat|the Dinagat Islands
eastern-samar|Eastern Samar||O|beach|Biển Calicoan|Calicoan
guimaras|Guimaras||C|lychee|Xoài Guimaras|Guimaras mangoes
ifugao|Ifugao||G|rice_terrace|Ruộng bậc thang Banaue|the Banaue rice terraces
ilocos-norte|Ilocos Norte||C|wind_turbines|Cối xay gió Bangui|the Bangui windmills
ilocos-sur|Ilocos Sur||G|colonial_house|Phố cổ Vigan|historic Vigan
iloilo|Iloilo||G|church|Nhà thờ Miagao|Miagao Church
isabela|Isabela||C|forest|Rừng Sierra Madre|the Sierra Madre forests
kalinga|Kalinga||C|mountains|Làng Buscalan|Buscalan village
la-union|La Union||O|beach|Bãi lướt sóng San Juan|San Juan's surf
laguna|Laguna||C|lake|Hồ Laguna de Bay|Laguna de Bay
lanao-del-norte|Lanao del Norte||C|waterfall|Thác Maria Cristina|Maria Cristina Falls
lanao-del-sur|Lanao del Sur||C|lake|Hồ Lanao|Lake Lanao
leyte|Leyte||C|monument|Đài tưởng niệm đổ bộ Leyte|the Leyte Landing Memorial
maguindanao-del-norte|Maguindanao del Norte||C|mosque|Thánh đường Lớn Cotabato|the Grand Mosque of Cotabato
maguindanao-del-sur|Maguindanao del Sur||C|lake|Đầm lầy Liguasan|the Liguasan Marsh
marinduque|Marinduque||O|island|Đảo Marinduque|Marinduque Island
masbate|Masbate||O|beach|Biển Masbate|the Masbate coast
misamis-occidental|Misamis Occidental||C|lake|Hồ Duminagat|Lake Duminagat
misamis-oriental|Misamis Oriental||C|river|Sông Cagayan de Oro|the Cagayan de Oro River
mountain-province|Mountain Province||C|cave|Hang Sagada|the Sagada caves
negros-occidental|Negros Occidental||C|church|Tàn tích The Ruins|The Ruins of Talisay
negros-oriental|Negros Oriental||O|dolphin|Cá heo vịnh Bais|the Bais Bay dolphins
northern-samar|Northern Samar||O|island|Đảo Biri|Biri Island
nueva-ecija|Nueva Ecija||C|rice_field|Vựa lúa Nueva Ecija|the Nueva Ecija rice bowl
nueva-vizcaya|Nueva Vizcaya||C|mountains|Núi rừng Nueva Vizcaya|the Nueva Vizcaya highlands
occidental-mindoro|Occidental Mindoro||O|island|Rạn san hô Apo|Apo Reef
oriental-mindoro|Oriental Mindoro||O|beach|Puerto Galera|Puerto Galera
palawan|Palawan||O|karst_bay|El Nido|El Nido
pampanga|Pampanga||C|lantern|Đèn lồng khổng lồ San Fernando|the San Fernando giant lanterns
pangasinan|Pangasinan||O|karst_bay|Hundred Islands|the Hundred Islands
quezon|Quezon||C|coconut|Rừng dừa Quezon|the Quezon coconut groves
quirino|Quirino||C|waterfall|Thác Quirino|the Quirino falls
rizal|Rizal||C|river|Đập Wawa|Wawa Dam
romblon|Romblon||O|island|Đảo Romblon|Romblon Island
samar|Samar||C|cave|Hang Sohoton|Sohoton Cave
sarangani|Sarangani||O|beach|Vịnh Sarangani|Sarangani Bay
siquijor|Siquijor||O|island|Đảo Siquijor|Siquijor Island
sorsogon|Sorsogon||O|whale_shark|Cá mập voi Donsol|the Donsol whale sharks
south-cotabato|South Cotabato||C|lake|Hồ Sebu|Lake Sebu
southern-leyte|Southern Leyte||O|island|Vịnh Sogod|Sogod Bay
sultan-kudarat|Sultan Kudarat||C|forest|Rừng Sultan Kudarat|the Sultan Kudarat forests
sulu|Sulu||O|island|Quần đảo Sulu|the Sulu Islands
surigao-del-norte|Surigao del Norte||O|beach|Siargao|Siargao
surigao-del-sur|Surigao del Sur||C|river|Sông Hinatuan|the Hinatuan Enchanted River
tarlac|Tarlac||C|rice_field|Đồng lúa Tarlac|the Tarlac rice fields
tawi-tawi|Tawi-Tawi||C|stilt_house|Nhà sàn Sama-Bajau|the Sama-Bajau stilt houses
zambales|Zambales||O|beach|Biển Zambales|the Zambales coast
zamboanga-del-norte|Zamboanga del Norte||O|beach|Biển Dakak|Dakak Beach
zamboanga-del-sur|Zamboanga del Sur||C|boat|Thuyền Vinta|the vinta sailboats
zamboanga-sibugay|Zamboanga Sibugay||O|island|Quần đảo Sibugay|the Sibugay islands
"""

BN = """
brunei-muara|Brunei-Muara||C|mosque|Thánh đường Omar Ali Saifuddien|Omar Ali Saifuddien Mosque
belait|Belait||C|oil_pump|Mỏ dầu Seria|the Seria oil field
tutong|Tutong||C|lake|Hồ Merimbun|Tasek Merimbun
temburong|Temburong||C|forest|Rừng Ulu Temburong|Ulu Temburong rainforest
"""

TL = """
dili|Dili||C|statue|Tượng Cristo Rei|Cristo Rei of Dili
aileu|Aileu||C|mountains|Núi rừng Aileu|the Aileu hills
ainaro|Ainaro||C|peak_flag|Núi Ramelau|Mount Ramelau
atauro|Atauro||O|island|Đảo Atauro|Atauro Island
baucau|Baucau||O|beach|Biển Baucau|the Baucau coast
bobonaro|Bobonaro||C|mountains|Núi rừng Bobonaro|the Bobonaro hills
covalima|Covalima||C|forest|Rừng Covalima|the Covalima forests
ermera|Ermera||C|tea_hills|Đồi cà phê Ermera|the Ermera coffee hills
lautem|Lautém||O|island|Đảo Jaco|Jaco Island
liquica|Liquiçá||O|beach|Biển Liquiçá|the Liquiçá coast
manatuto|Manatuto||C|rice_field|Đồng lúa Manatuto|the Manatuto rice fields
manufahi|Manufahi||C|mountains|Núi rừng Manufahi|the Manufahi hills
viqueque|Viqueque||C|river|Sông Viqueque|the Viqueque river
oecusse|Oecusse||O|beach|Biển Oecusse|the Oecusse coast
"""

REGION = {cc: "SEA" for cc in COUNTRY_EN}
DEST = {"VN": rows(VN), "TH": rows(TH), "LA": rows(LA), "KH": rows(KH), "MM": rows(MM), "MY": rows(MY), "SG": rows(SG),
        "ID": rows(ID), "PH": rows(PH), "BN": rows(BN), "TL": rows(TL)}


# ---- Khu vực châu Á khác (mỗi module: REGION, COUNTRIES, COUNTRY_EN, BLOCKS) ----
import importlib as _il
for _m in ("data_ea", "data_ea2", "data_na_ca", "data_sa", "data_wa1", "data_wa2", "data_extra", "data_eu1", "data_eu2", "data_eu3", "data_eu4", "data_eu5", "data_eu6", "data_overseas", "data_am1", "data_am2", "data_am3", "data_am4", "data_am5", "data_af1", "data_af2", "data_af3", "data_af4", "data_af5", "data_af6", "data_oc", "data_polar"):
    try:
        _mod = _il.import_module(_m)
    except ModuleNotFoundError: continue
    except Exception as _e:  # module đang soạn dở → bỏ qua, build vẫn chạy
        print("bỏ qua", _m, type(_e).__name__, _e); continue
    COUNTRIES.update(_mod.COUNTRIES); COUNTRY_EN.update(_mod.COUNTRY_EN)
    for _cc, _b in _mod.BLOCKS.items():
        DEST[_cc] = rows(_b); REGION[_cc] = _mod.REGION[_cc] if isinstance(_mod.REGION, dict) else _mod.REGION
