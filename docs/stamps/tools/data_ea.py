# Bộ dấu Stampa — Đông Á: CN (31 đơn vị cấp tỉnh), HK (4 vùng), MO (2 vùng), TW (22 đơn vị).
# Mỗi dòng: slug | Tên hiển thị | Tên bản gốc | khuôn | icon | địa danh VI | địa danh EN
REGION = "EA"

COUNTRIES = {
    "CN": dict(name="CHINA", en="China", native="中国", icon="great_wall",
               lm_vi="Vạn Lý Trường Thành", lm_en="the Great Wall"),
    "HK": dict(name="HONG KONG", en="Hong Kong", native="香港", icon="skyline",
               lm_vi="Cảng Victoria", lm_en="Victoria Harbour"),
    "MO": dict(name="MACAU", en="Macau", native="澳門", icon="church",
               lm_vi="Tàn tích nhà thờ Thánh Phaolô", lm_en="the Ruins of St. Paul's"),
    "TW": dict(name="TAIWAN", en="Taiwan", native="臺灣", icon="taipei101",
               lm_vi="Tháp Taipei 101", lm_en="Taipei 101"),
}

COUNTRY_EN = {"CN": "CHINA", "HK": "HONG KONG", "MO": "MACAU", "TW": "TAIWAN"}

BLOCKS = {"CN": """
beijing|Beijing|北京|G|temple_of_heaven|Thiên Đàn Bắc Kinh|the Temple of Heaven
tianjin|Tianjin|天津|C|tv_tower|Tháp truyền hình Thiên Tháp|the Tianjin Radio and TV Tower
shanghai|Shanghai|上海|C|pearl_tower|Tháp Đông Phương Minh Châu|the Oriental Pearl Tower
chongqing|Chongqing|重庆|C|skyline|Bến Triều Thiên Môn – Hồng Nhai Động|the Chaotianmen skyline and Hongyadong
hebei|Hebei|河北|G|great_wall|Vạn Lý Trường Thành – Sơn Hải Quan|the Great Wall at Shanhaiguan
shanxi|Shanxi|山西|G|citadel_gate|Cổ thành Bình Dao|the Ancient City of Pingyao
liaoning|Liaoning|辽宁|G|gate_pavilion|Thẩm Dương Cố Cung|the Mukden Palace in Shenyang
jilin|Jilin|吉林|C|volcano|Núi Trường Bạch – hồ Thiên Trì|Changbai Mountain and its Heaven Lake
heilongjiang|Heilongjiang|黑龙江|C|onion_dome|Nhà thờ Thánh Sophia, Cáp Nhĩ Tân|Saint Sophia Cathedral in Harbin
jiangsu|Jiangsu|江苏|G|pagoda_tower|Tháp Vân Nham – Hổ Khâu, Tô Châu|the Tiger Hill Pagoda in Suzhou
zhejiang|Zhejiang|浙江|G|lake|Tây Hồ Hàng Châu|the West Lake of Hangzhou
anhui|Anhui|安徽|G|mountains|Hoàng Sơn|the peaks of Huangshan
fujian|Fujian|福建|G|tea_hills|Núi Vũ Di và đồi trà|the tea hills of Mount Wuyi
jiangxi|Jiangxi|江西|C|gate_pavilion|Đằng Vương Các|the Pavilion of Prince Teng
shandong|Shandong|山东|G|temple_gate|Khổng Miếu Khúc Phụ|the Temple of Confucius in Qufu
henan|Henan|河南|G|buddha|Hang đá Long Môn|the Longmen Grottoes
hubei|Hubei|湖北|C|pagoda_tower|Hoàng Hạc Lâu|the Yellow Crane Tower
hunan|Hunan|湖南|G|mountains|Rừng cột đá Trương Gia Giới|the sandstone pillars of Zhangjiajie
guangdong|Guangdong|广东|C|tv_tower|Tháp Quảng Châu|the Canton Tower
hainan|Hainan|海南|O|beach|Vịnh Á Long, Tam Á|Yalong Bay in Sanya
sichuan|Sichuan|四川|C|panda|Gấu trúc Thành Đô|the giant pandas of Chengdu
guizhou|Guizhou|贵州|C|waterfall|Thác Hoàng Quả Thụ|Huangguoshu Waterfall
yunnan|Yunnan|云南|G|rice_terrace|Ruộng bậc thang Hồng Hà Cáp Nhì|the Honghe Hani rice terraces
shaanxi|Shaanxi|陕西|G|terracotta|Binh mã dũng Tần Thủy Hoàng|the Terracotta Army
gansu|Gansu|甘肃|C|camel|Minh Sa Sơn – Nguyệt Nha Tuyền, Đôn Hoàng|the Singing Sand Dunes of Dunhuang
qinghai|Qinghai|青海|C|lake|Hồ Thanh Hải|Qinghai Lake
inner-mongolia|Inner Mongolia|内蒙古|C|yurt|Thảo nguyên Hô Luân Bối Nhĩ|the Hulunbuir grasslands
guangxi|Guangxi|广西|G|karst_boat|Sông Ly, Quế Lâm|the Li River karsts of Guilin
tibet|Tibet|西藏|G|potala|Cung điện Potala|the Potala Palace
ningxia|Ningxia|宁夏|C|dunes|Đồi cát Sa Pha Đầu|the Shapotou sand dunes
xinjiang|Xinjiang|新疆|C|horse|Thảo nguyên Na Lạp Đề|the Nalati grasslands
""",
"HK": """
hong-kong-island|Hong Kong Island|香港島|C|skyline|Đỉnh Thái Bình nhìn cảng Victoria|Victoria Peak over the harbour
kowloon|Kowloon|九龍|C|clock_tower|Tháp đồng hồ Tiêm Sa Chủy|the Tsim Sha Tsui Clock Tower
new-territories|New Territories|新界|O|beach|Vịnh Đại Lãng, Tây Cống|Tai Long Wan in Sai Kung
lantau-island|Lantau Island|大嶼山|C|buddha|Tượng Phật Thiên Đàn|the Tian Tan Buddha
""",
"MO": """
macau-peninsula|Macau Peninsula|澳門半島|G|church|Tàn tích nhà thờ Thánh Phaolô|the Ruins of St. Paul's
taipa-coloane|Taipa & Coloane|氹仔及路環|C|colonial_house|Nhà cổ Taipa|the Taipa Houses
""",
"TW": """
taipei|Taipei|臺北|C|taipei101|Tháp Taipei 101|Taipei 101
new-taipei|New Taipei|新北|C|lantern|Thả đèn trời Thập Phần|the sky lanterns of Shifen
taoyuan|Taoyuan|桃園|C|lake|Hồ Thạch Môn|Shimen Reservoir
taichung|Taichung|臺中|C|wind_turbines|Đất ngập nước Cao Mỹ|the Gaomei Wetlands
tainan|Tainan|臺南|G|fort|Pháo đài An Bình cổ|Fort Zeelandia in Anping
kaohsiung|Kaohsiung|高雄|C|pagoda_tower|Tháp Long Hổ, đầm Liên Trì|the Dragon and Tiger Pagodas
keelung|Keelung|基隆|O|island|Công viên địa chất đảo Hòa Bình|Heping Island Geopark
hsinchu-city|Hsinchu City|新竹市|C|citadel_gate|Cổng Đông Môn (Nghênh Hi Môn)|the East Gate of Hsinchu
chiayi-city|Chiayi City|嘉義市|C|train|Đường sắt rừng A Lý Sơn|the Alishan Forest Railway
hsinchu-county|Hsinchu County|新竹縣|C|forest|Rừng cổ thụ Smangus|the giant trees of Smangus
miaoli|Miaoli|苗栗|C|railway_bridge|Di tích cầu Long Đằng|the Longteng Bridge ruins
changhua|Changhua|彰化|C|buddha|Đại Phật Bát Quái Sơn|the Great Buddha of Baguashan
nantou|Nantou|南投|C|lake|Hồ Nhật Nguyệt|Sun Moon Lake
yunlin|Yunlin|雲林|C|temple_gate|Đền Triều Thiên Bắc Cảng|Beigang Chaotian Temple
chiayi-county|Chiayi County|嘉義縣|C|tea_hills|Đồi trà A Lý Sơn|the tea hills of Alishan
pingtung|Pingtung|屏東|R|lighthouse|Hải đăng Nga Loan Tị – mũi cực Nam|Eluanbi Lighthouse, the southern tip
yilan|Yilan|宜蘭|C|onsen|Suối nước nóng Tiêu Khê|the Jiaoxi hot springs
hualien|Hualien|花蓮|C|mountains|Hẻm núi Thái Lỗ Các|Taroko Gorge
taitung|Taitung|臺東|C|rice_field|Đồng lúa Trì Thượng|the Chishang rice fields
penghu|Penghu|澎湖|O|beach|Đập đá đôi tim Thất Mỹ|the Twin Hearts Stone Weir of Qimei
kinmen|Kinmen|金門|C|pagoda_tower|Tháp cổ Văn Đài|the Wentai Pagoda
lienchiang|Matsu|連江|O|island|Quần đảo Mã Tổ – "nước mắt xanh"|the blue tears of the Matsu Islands
"""}
