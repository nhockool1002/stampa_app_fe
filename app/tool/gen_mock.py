"""Sinh dữ liệu giả (assets/mock/*.json) theo đúng hình dạng phần `data` trong docs/api/stampaapp_api_orders_full.md.
Chạy: python3 tool/gen_mock.py"""
import json, math, os, random
random.seed(7)
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "mock")
os.makedirs(OUT, exist_ok=True)
def dump(name, obj): json.dump(obj, open(os.path.join(OUT, name), "w"), ensure_ascii=False, indent=1)

C = {  # tâm tỉnh gần đúng (lat, lng) + vùng kinh tế
 "VN-RRD": {"ha-noi": (21.03,105.85),"hai-phong": (20.86,106.68),"quang-ninh": (21.10,107.30),"bac-ninh": (21.18,106.07),"hai-duong": (20.94,106.33),
            "hung-yen": (20.65,106.05),"thai-binh": (20.45,106.34),"ha-nam": (20.54,105.92),"nam-dinh": (20.42,106.17),"ninh-binh": (20.25,105.97),"vinh-phuc": (21.31,105.60)},
 "VN-NMM": {"ha-giang": (22.80,104.98),"cao-bang": (22.67,106.26),"bac-kan": (22.15,105.83),"tuyen-quang": (21.82,105.21),"lao-cai": (22.48,103.97),"yen-bai": (21.72,104.90),
            "thai-nguyen": (21.59,105.84),"lang-son": (21.85,106.76),"bac-giang": (21.27,106.19),"phu-tho": (21.32,105.20),"dien-bien": (21.39,103.02),"lai-chau": (22.40,103.46),
            "son-la": (21.33,103.91),"hoa-binh": (20.81,105.34)},
 "VN-NCC": {"thanh-hoa": (19.81,105.78),"nghe-an": (19.23,104.92),"ha-tinh": (18.34,105.90),"quang-binh": (17.47,106.62),"quang-tri": (16.75,107.19),"thua-thien-hue": (16.46,107.59)},
 "VN-SCC": {"da-nang": (16.05,108.20),"quang-nam": (15.57,108.47),"quang-ngai": (15.12,108.80),"binh-dinh": (13.78,109.22),"phu-yen": (13.09,109.09),"khanh-hoa": (12.24,109.19),
            "ninh-thuan": (11.57,108.99),"binh-thuan": (10.93,108.10)},
 "VN-CHSE": {"kon-tum": (14.35,108.00),"gia-lai": (13.98,108.00),"dak-lak": (12.67,108.04),"dak-nong": (12.00,107.69),"lam-dong": (11.94,108.44),"ho-chi-minh": (10.77,106.70),
             "ba-ria-vung-tau": (10.35,107.08),"binh-duong": (11.00,106.65),"binh-phuoc": (11.75,106.72),"dong-nai": (10.95,106.82),"tay-ninh": (11.31,106.10)},
 "VN-MKD": {"can-tho": (10.03,105.78),"an-giang": (10.52,105.13),"bac-lieu": (9.29,105.72),"ben-tre": (10.24,106.38),"ca-mau": (9.18,105.15),"dong-thap": (10.49,105.63),
            "hau-giang": (9.78,105.47),"kien-giang": (10.01,105.08),"long-an": (10.54,106.41),"soc-trang": (9.60,105.97),"tien-giang": (10.36,106.36),"tra-vinh": (9.93,106.34),"vinh-long": (10.25,105.97)},
}
RN = {"VN-RRD":"Đồng bằng sông Hồng","VN-NMM":"Trung du & Miền núi Bắc Bộ","VN-NCC":"Bắc Trung Bộ","VN-SCC":"Duyên hải Nam Trung Bộ","VN-CHSE":"Tây Nguyên & Đông Nam Bộ","VN-MKD":"Đồng bằng sông Cửu Long"}
dump("vn_regions.json", {"regions":[{"code":k,"name":RN[k],"provinces":[{"slug":s,"lat":v[0],"lng":v[1]} for s,v in d.items()]} for k,d in C.items()],
     "islands":[{"name":"Quần đảo Hoàng Sa","province":"da-nang","lat":16.50,"lng":112.00},{"name":"Quần đảo Trường Sa","province":"khanh-hoa","lat":9.90,"lng":114.00}]})

STAMPED = [("ha-noi","2025-09-20T10:05:00+07:00","gps_auto","C"),("ha-giang","2025-10-02T07:40:00+07:00","gps_auto","R"),("ninh-binh","2025-10-06T15:20:00+07:00","gps_auto","G"),
           ("quang-ninh","2025-11-11T09:00:00+07:00","manual_checkin","O"),("thua-thien-hue","2025-12-24T16:30:00+07:00","gps_auto","G"),("da-nang","2025-12-26T11:10:00+07:00","gps_auto","C"),
           ("ho-chi-minh","2026-01-03T08:00:00+07:00","gps_auto","C"),("lam-dong","2026-02-17T09:12:00+07:00","gps_auto","C"),("binh-thuan","2026-04-28T14:45:00+07:00","gps_auto","C"),
           ("khanh-hoa","2026-04-30T17:20:00+07:00","gps_auto","O")]
dump("stamps_VN.json", {"items":[{"slug":s,"status":"stamped","stamped_at":t,"method":m,"frame":f,"variant":"primary","trips_count":1+(s in("lam-dong","ho-chi-minh"))} for s,t,m,f in STAMPED]})
dump("stamps_world.json", {"items":[{"iso":i,"stamped_at":t} for i,t in [("VN","2001-01-01T00:00:00+07:00"),("TH","2024-04-12T10:00:00+07:00"),("KH","2024-04-16T09:00:00+07:00"),
      ("LA","2024-11-02T12:00:00+07:00"),("SG","2025-03-08T08:30:00+08:00"),("JP","2025-07-15T14:00:00+09:00")]]})

def route(wps, n=60, jit=.03):
    pts=[]
    for (a,b),(c,d) in zip(wps, wps[1:]):
        for k in range(n):
            t=k/n; pts.append([round(a+(c-a)*t+random.uniform(-jit,jit)*math.sin(t*math.pi),5), round(b+(d-b)*t+random.uniform(-jit,jit)*math.sin(t*math.pi),5)])
    pts.append(list(wps[-1])); return pts
def photo(seed,label): return {"photo_id":f"pho_{seed}","seed":seed,"caption":label}
TRIPS = [
 dict(trip_id="trp_dalat", title="Đà Lạt mùa dã quỳ", visibility="public", started_at="2026-02-17T06:30:00+07:00", ended_at="2026-02-19T18:00:00+07:00", days=3, distance_km=612.4, moving_seconds=41200,
      transport="motorbike", stamps=["lam-dong"], likes_count=15, comments_count=3,
      wps=[(10.77,106.70),(11.12,107.18),(11.55,107.80),(11.94,108.44),(12.04,108.44),(11.94,108.44),(11.55,107.80),(10.77,106.70)],
      days_detail=[{"day":1,"date":"2026-02-17","distance_km":312.0,"places":[{"place_id":"plc_baoloc","name":"Đồi chè Bảo Lộc","arrived_at":"10:40"},{"place_id":"plc_xuanhuong","name":"Hồ Xuân Hương","arrived_at":"16:20"}],"photos":[photo(11,"Đồi chè Bảo Lộc"),photo(12,"Hồ Xuân Hương lúc chiều")]},
                   {"day":2,"date":"2026-02-18","distance_km":46.4,"places":[{"place_id":"plc_langbiang","name":"Đỉnh Langbiang","arrived_at":"05:50"},{"place_id":"plc_datanla","name":"Thác Datanla","arrived_at":"14:10"}],"photos":[photo(13,"Săn mây Langbiang"),photo(14,"Dã quỳ ven đường"),photo(15,"Thác Datanla")]},
                   {"day":3,"date":"2026-02-19","distance_km":254.0,"places":[{"place_id":"plc_cauvan","name":"Đồi Cù","arrived_at":"07:30"}],"photos":[photo(16,"Đồi Cù sáng sớm")]}]),
 dict(trip_id="trp_hagiang", title="Hà Giang mùa tam giác mạch", visibility="friends", started_at="2025-10-01T05:00:00+07:00", ended_at="2025-10-04T19:00:00+07:00", days=4, distance_km=742.0, moving_seconds=58000,
      transport="motorbike", stamps=["ha-giang"], likes_count=0, comments_count=0,
      wps=[(21.03,105.85),(21.82,105.21),(22.82,104.98),(23.07,104.98),(23.28,105.36),(23.36,105.32),(23.23,105.42),(23.16,105.41),(22.82,104.98),(21.03,105.85)],
      days_detail=[{"day":1,"date":"2025-10-01","distance_km":300.0,"places":[{"place_id":"plc_hagiang_city","name":"TP. Hà Giang","arrived_at":"14:00"}],"photos":[photo(21,"Cột mốc số 0")]},
                   {"day":2,"date":"2025-10-02","distance_km":150.0,"places":[{"place_id":"plc_lungcu","name":"Cột cờ Lũng Cú","arrived_at":"07:40"},{"place_id":"plc_quanba","name":"Cổng trời Quản Bạ","arrived_at":"10:00"}],"photos":[photo(22,"Cột cờ Lũng Cú"),photo(23,"Núi đôi Quản Bạ")]},
                   {"day":3,"date":"2025-10-03","distance_km":92.0,"places":[{"place_id":"plc_mapileng","name":"Đèo Mã Pí Lèng","arrived_at":"09:30"}],"photos":[photo(24,"Sông Nho Quế"),photo(25,"Tam giác mạch")]},
                   {"day":4,"date":"2025-10-04","distance_km":200.0,"places":[],"photos":[]}]),
 dict(trip_id="trp_coast", title="Cung biển Mũi Né – Nha Trang", visibility="private", started_at="2026-04-27T05:30:00+07:00", ended_at="2026-05-01T20:00:00+07:00", days=5, distance_km=1232.0, moving_seconds=70000,
      transport="car", stamps=["binh-thuan","khanh-hoa"], likes_count=0, comments_count=0,
      wps=[(10.77,106.70),(10.93,108.10),(10.95,108.28),(11.56,108.99),(11.92,109.15),(12.24,109.19),(11.56,108.99),(10.93,108.10),(10.77,106.70)],
      days_detail=[{"day":1,"date":"2026-04-27","distance_km":230.0,"places":[{"place_id":"plc_kega","name":"Hải đăng Kê Gà","arrived_at":"11:00"}],"photos":[photo(31,"Hải đăng Kê Gà")]},
                   {"day":2,"date":"2026-04-28","distance_km":60.0,"places":[{"place_id":"plc_muine","name":"Đồi cát Mũi Né","arrived_at":"05:30"}],"photos":[photo(32,"Đồi cát bay"),photo(33,"Suối Tiên")]},
                   {"day":3,"date":"2026-04-29","distance_km":210.0,"places":[{"place_id":"plc_vinhhy","name":"Vịnh Vĩnh Hy","arrived_at":"10:20"}],"photos":[photo(34,"Vịnh Vĩnh Hy")]},
                   {"day":4,"date":"2026-04-30","distance_km":102.0,"places":[{"place_id":"plc_ponagar","name":"Tháp Bà Ponagar","arrived_at":"16:00"}],"photos":[photo(35,"Tháp Bà Ponagar")]},
                   {"day":5,"date":"2026-05-01","distance_km":630.0,"places":[],"photos":[]}]),
]
for t in TRIPS:
    t["route"]=route(t.pop("wps")); t["photos_count"]=sum(len(d["photos"]) for d in t["days_detail"])
    t["cover_seed"]=t["days_detail"][0]["photos"][0]["seed"] if t["days_detail"][0]["photos"] else 1
dump("trips.json", {"items":TRIPS})

ME={"user_id":"usr_01JF2K9X7Q","username":"nhut.travel","display_name":"Nhựt Nguyễn","bio":"Đi để kể. Gom dấu khắp 63 tỉnh.","avatar_seed":3,"home_country":"VN",
    "followers_count":128,"following_count":64,"is_pro":False,"passport_mini":{"vn_stamped":10,"vn_total":63,"countries_stamped":6,"total_distance_km":2586}}
dump("me.json", ME)
dump("passport_summary_VN.json", {"scope":"country","country":"VN","headline":{"stamped":10,"total":63,"percent":15.9},
  "stats":{"distance_km":2586.4,"moving_seconds":169200,"trips_count":3,"landmarks_count":16,"likes_received":15},
  "quick":{"collection":{"stamped":10,"total":63},"extreme_points":{"touched":1,"total":4}},"last_stamp":{"slug":"khanh-hoa","stamped_at":"2026-04-30T17:20:00+07:00"}})
dump("passport_summary_world.json", {"scope":"world","headline":{"stamped":6,"total":238,"percent":2.5},
  "stats":{"distance_km":2586.4,"moving_seconds":169200,"trips_count":3,"landmarks_count":16,"likes_received":15},
  "quick":{"collection":{"stamped":6,"total":238},"extreme_points":{"touched":1,"total":4}},"covered_continents":[{"code":"AS","stamped":6,"total":52}]})
dump("extreme_points_VN.json", {"country":"VN","points":[
  {"code":"north","name":"Cột cờ Lũng Cú","province":"Hà Giang","lat":23.3638,"lng":105.3164,"touched":True,"touched_at":"2025-10-02T07:40:00+07:00"},
  {"code":"west","name":"Ngã ba biên giới A Pa Chải","province":"Điện Biên","lat":22.4032,"lng":102.1442,"touched":False,"touched_at":None},
  {"code":"east","name":"Mũi Đôi","province":"Khánh Hoà","lat":12.6478,"lng":109.4626,"touched":False,"touched_at":None},
  {"code":"south","name":"Mũi Cà Mau","province":"Cà Mau","lat":8.6111,"lng":104.7247,"touched":False,"touched_at":None}],"touched":1,"total":4})
TYPES=[("pass","Đèo dốc","#DF9B74"),("lighthouse","Hải đăng","#76C7C0"),("island","Đảo","#7DAAD6"),("peak","Đỉnh núi","#86C798"),("waterfall","Thác","#76C7C0"),
       ("cave","Hang động","#CFA0A2"),("extreme","Điểm cực","#E38F8B"),("lake","Hồ & sông","#7DAAD6"),("border","Mốc biên giới","#D6BE76"),("beach","Bãi biển","#B19CD9")]
dump("place_types.json", {"types":[{"code":c,"name":n,"color":col} for c,n,col in TYPES]})
dump("visited_places.json", {"groups":[
  {"type":"pass","type_name":"Đèo dốc","items":[{"place_id":"plc_mapileng","name":"Đèo Mã Pí Lèng","province":"Hà Giang","visits":1},{"place_id":"plc_prenn","name":"Đèo Prenn","province":"Lâm Đồng","visits":2}]},
  {"type":"lighthouse","type_name":"Hải đăng","items":[{"place_id":"plc_kega","name":"Hải đăng Kê Gà","province":"Bình Thuận","visits":3}]},
  {"type":"peak","type_name":"Đỉnh núi","items":[{"place_id":"plc_langbiang","name":"Đỉnh Langbiang","province":"Lâm Đồng","visits":2}]},
  {"type":"waterfall","type_name":"Thác","items":[{"place_id":"plc_datanla","name":"Thác Datanla","province":"Lâm Đồng","visits":1}]},
  {"type":"extreme","type_name":"Điểm cực","items":[{"place_id":"plc_lungcu","name":"Cột cờ Lũng Cú","province":"Hà Giang","visits":1}]},
  {"type":"beach","type_name":"Bãi biển","items":[{"place_id":"plc_muine","name":"Đồi cát & biển Mũi Né","province":"Bình Thuận","visits":1},{"place_id":"plc_vinhhy","name":"Vịnh Vĩnh Hy","province":"Ninh Thuận","visits":1}]}]})
dump("badges.json", {"badges":[{"code":"passes_100","name":"100 con đèo","progress":12,"target":100},{"code":"coastal_28","name":"28 tỉnh ven biển","progress":7,"target":28},
  {"code":"unesco_vn","name":"Di sản UNESCO Việt Nam","progress":3,"target":8}]})
PLACES={
 "plc_langbiang":dict(name="Đỉnh Langbiang",type="peak",summary="Nóc nhà Đà Lạt, săn mây buổi sớm.",lat=12.0469,lng=108.4414,elevation_m=2167,visited=True,visits=2,wishlisted=False,visitors_count=5230,seed=13),
 "plc_xuanhuong":dict(name="Hồ Xuân Hương",type="lake",summary="Trái tim thành phố, đẹp nhất lúc sương tan.",lat=11.9414,lng=108.4419,elevation_m=1480,visited=True,visits=2,wishlisted=False,visitors_count=12030,seed=12),
 "plc_datanla":dict(name="Thác Datanla",type="waterfall",summary="Máng trượt xuyên rừng thông xuống chân thác.",lat=11.9036,lng=108.4497,elevation_m=1350,visited=True,visits=1,wishlisted=False,visitors_count=8100,seed=15),
 "plc_prenn":dict(name="Đèo Prenn",type="pass",summary="Cửa ngõ phía nam vào Đà Lạt giữa rừng thông.",lat=11.8761,lng=108.4632,elevation_m=1300,visited=True,visits=2,wishlisted=False,visitors_count=4300,seed=17),
 "plc_tuyenlam":dict(name="Hồ Tuyền Lâm",type="lake",summary="Hồ lớn giữa rừng thông, chèo SUP lúc bình minh.",lat=11.8964,lng=108.4211,elevation_m=1350,visited=False,visits=0,wishlisted=True,visitors_count=3900,seed=18),
 "plc_pongour":dict(name="Thác Pongour",type="waterfall",summary="Thác bậc thang 'Nam thiên đệ nhất thác'.",lat=11.6889,lng=108.2639,elevation_m=900,visited=False,visits=0,wishlisted=False,visitors_count=2100,seed=19),
 "plc_tadung":dict(name="Hồ Tà Đùng",type="lake",summary="'Vịnh Hạ Long trên cao nguyên' lúc sương sớm.",lat=11.8417,lng=107.9667,elevation_m=780,visited=False,visits=0,wishlisted=True,visitors_count=1800,seed=20),
 "plc_baoloc":dict(name="Đồi chè Bảo Lộc",type="peak",summary="Đồi chè xanh mướt, hương trà B'Lao.",lat=11.5480,lng=107.8070,elevation_m=850,visited=True,visits=1,wishlisted=False,visitors_count=2600,seed=11),
}
for k,v in PLACES.items(): v.update(place_id=k, province={"slug":"lam-dong","name":"Lâm Đồng","country":"VN"}, type_name=dict((c,n) for c,n,_ in TYPES)[v["type"]])
dump("places.json", {"places":list(PLACES.values())})
dump("destination_lam-dong.json", {"slug":"lam-dong","country":"VN","name":"Lâm Đồng","region_name":"Tây Nguyên","hero_seed":13,
  "my_status":{"stamped":True,"stamped_at":"2026-02-17T09:12:00+07:00"},
  "best_season":{"months":[11,12,1,2,3],"text":"Tháng 11 – Tháng 3: Mùa hoa dã quỳ & nắng hanh"},
  "stats":{"places_count":31,"my_visits":11,"types_count":10},"place_ids":list(PLACES.keys())})
dump("guide_lam-dong.json", {"durations":{
  "2d":[{"day":1,"distance_km":42,"slots":[{"part":"morning","items":["Săn mây đỉnh Langbiang"]},{"part":"afternoon","items":["Thác Datanla","Hồ Tuyền Lâm"]},{"part":"evening","items":["Chợ đêm Đà Lạt, ăn bánh tráng nướng"]}]},
        {"day":2,"distance_km":28,"slots":[{"part":"morning","items":["Đồi chè Cầu Đất"]},{"part":"afternoon","items":["Đèo Prenn, cà phê view rừng thông"]},{"part":"evening","items":["Dạo hồ Xuân Hương"]}]}],
  "3-4d":[{"day":1,"distance_km":42,"slots":[{"part":"morning","items":["Săn mây đỉnh Langbiang"]},{"part":"afternoon","items":["Thác Datanla"]},{"part":"evening","items":["Chợ đêm Đà Lạt"]}]},
          {"day":2,"distance_km":120,"slots":[{"part":"morning","items":["Hồ Tà Đùng (đi sớm)"]},{"part":"afternoon","items":["Cắm trại ven hồ"]},{"part":"evening","items":["Về Đà Lạt"]}]},
          {"day":3,"distance_km":60,"slots":[{"part":"morning","items":["Thác Pongour"]},{"part":"afternoon","items":["Đồi chè Cầu Đất"]},{"part":"evening","items":["Lẩu gà lá é"]}]}],
  "5d+":[{"day":1,"distance_km":42,"slots":[{"part":"morning","items":["Langbiang"]},{"part":"afternoon","items":["Datanla"]},{"part":"evening","items":["Chợ đêm"]}]}]},
  "faq":[{"key":"weather","question":"Không khí & Thời tiết","answer":"Mát quanh năm 15–24°C; sáng sớm và tối se lạnh, mang áo khoác mỏng."},
         {"key":"stay","question":"Chỗ ngủ gợi ý","answer":"Homestay quanh hồ Xuân Hương tiện đi bộ; muốn yên tĩnh chọn khu Trại Mát hoặc Tà Nung."},
         {"key":"local_tips","question":"Mẹo của dân địa phương","answer":"Săn mây Langbiang trước 5h30; tránh cuối tuần lễ để không kẹt đèo Prenn."},
         {"key":"best_season","question":"Mùa đẹp nhất","answer":"Tháng 11 – 3: dã quỳ, nắng hanh; tháng 1–2 có mai anh đào."},
         {"key":"transport","question":"Đường đi & Lưu ý xe máy/ô tô","answer":"Từ TP.HCM ~300 km qua đèo Bảo Lộc; đèo dốc, đi xe máy nên kiểm tra phanh và tránh đi đêm."}]})
USERS=[("usr_minh","minh.phuot","Minh",5),("usr_linh","linh.dalat","Linh",6),("usr_ha","ha.camera","Hà",7),("usr_tuan","tuan.trek","Tuấn",8)]
dump("explore_home.json", {
  "featured_trips":[{"trip_id":"trp_x1","title":"Hà Giang mùa tam giác mạch","author":"Minh","author_seed":5,"distance_km":412,"days":4,"likes_count":892,"cover_seed":41},
                    {"trip_id":"trp_x2","title":"Tà Xùa săn mây","author":"Tuấn","author_seed":8,"distance_km":356,"days":3,"likes_count":540,"cover_seed":42},
                    {"trip_id":"trp_x3","title":"Côn Đảo 3 ngày","author":"Hà","author_seed":7,"distance_km":120,"days":3,"likes_count":311,"cover_seed":43}],
  "popular_destinations":[{"slug":s,"name":n,"visited_by_me":v,"visitors_count":c,"seed":sd} for s,n,v,c,sd in
      [("lam-dong","Lâm Đồng",True,15230,13),("ha-giang","Hà Giang",True,12100,22),("quang-ninh","Quảng Ninh",True,11800,44),("kien-giang","Kiên Giang",False,9800,45),("lao-cai","Lào Cai",False,9400,46),("quang-nam","Quảng Nam",False,8800,47)]],
  "regions":[{"code":k,"name":RN[k]} for k in C]})
dump("feed.json", {"items":[
  {"trip_id":"trp_x1","author":{"user_id":"usr_minh","display_name":"Minh","seed":5},"title":"Hà Giang mùa tam giác mạch","cover_seed":41,"days":4,"distance_km":412,"photos_count":36,"new_stamps":["ha-giang"],"likes_count":892,"comments_count":41,"liked_by_me":False,"published_at":"2026-12-10T12:00:00+07:00","place":"Hà Giang",
   "route":route([(22.82,104.98),(23.07,104.98),(23.28,105.36),(23.36,105.32),(23.16,105.41)],20)},
  {"trip_id":"trp_x2","author":{"user_id":"usr_tuan","display_name":"Tuấn","seed":8},"title":"Tà Xùa săn mây","cover_seed":42,"days":3,"distance_km":356,"photos_count":22,"new_stamps":["son-la"],"likes_count":540,"comments_count":12,"liked_by_me":True,"published_at":"2026-12-08T08:00:00+07:00","place":"Sơn La",
   "route":route([(21.03,105.85),(21.30,104.70),(21.33,104.45)],25)},
  {"trip_id":"trp_x4","author":{"user_id":"usr_linh","display_name":"Linh","seed":6},"title":"Phú Yên – xứ hoa vàng cỏ xanh","cover_seed":48,"days":2,"distance_km":188,"photos_count":17,"new_stamps":["phu-yen"],"likes_count":203,"comments_count":8,"liked_by_me":False,"published_at":"2026-12-05T19:00:00+07:00","place":"Phú Yên",
   "route":route([(13.09,109.30),(13.40,109.25),(13.22,109.10)],25)}]})
dump("notifications.json", {"unread_count":3,"items":[
  {"id":"n1","type":"like","actor":"Hà","seed":7,"text":"Hà đã thích hành trình Đà Lạt mùa dã quỳ","at":"2026-12-13T08:30:00+07:00","read":False},
  {"id":"n2","type":"comment","actor":"Minh","seed":5,"text":"Minh bình luận: \"Đường lên Langbiang có khó đi không?\"","at":"2026-12-12T21:10:00+07:00","read":False},
  {"id":"n3","type":"follow","actor":"Linh","seed":6,"text":"Linh đã bắt đầu theo dõi bạn","at":"2026-12-12T09:00:00+07:00","read":False},
  {"id":"n4","type":"milestone","actor":None,"seed":0,"text":"Bạn đã đi được 2.500 km với Stampa!","at":"2026-05-01T20:00:00+07:00","read":True},
  {"id":"n5","type":"stamp_reminder","actor":None,"seed":0,"text":"Còn 53 tỉnh đang chờ con dấu của bạn.","at":"2026-04-02T09:00:00+07:00","read":True}]})
dump("comments_trp_dalat.json", {"items":[{"id":"c1","author":"Minh","seed":5,"text":"Đẹp quá! Đường lên Langbiang có khó đi không?","at":"2026-02-20T08:00:00+07:00"},
  {"id":"c2","author":"Nhựt Nguyễn","seed":3,"text":"Đi xe jeep lên đỉnh là nhẹ nhàng nhất nha.","at":"2026-02-20T09:12:00+07:00"},
  {"id":"c3","author":"Hà","seed":7,"text":"Dã quỳ năm nay nở sớm ghê.","at":"2026-02-21T07:30:00+07:00"}]})
dump("settings.json", {"privacy":{"home_zone_enabled":True,"home_zone_radius_m":1000,"publish_delay_hours":24,"strip_exif_on_public":True,"default_trip_visibility":"private"},
  "appearance":{"theme":"system","language":"vi","stamp_sound":True,"haptic":True,"reduce_motion":False}})
dump("pro_plans.json", {"headline":"Mở rộng cuốn hộ chiếu của bạn.","plans":[{"plan":"monthly","label":"Tháng","price":"59.000 ₫","per":"/tháng","badge":None,"trial_days":7},
  {"plan":"yearly","label":"Năm","price":"419.000 ₫","per":"/năm","badge":"Tiết kiệm 40%","trial_days":7}],
  "compare":[["Ghi hành trình & đóng dấu","Không giới hạn","Không giới hạn"],["Bản đồ offline vùng núi / đèo","—","✓"],["Xuất video hành trình 9:16 HD","—","✓"],
             ["Thống kê nâng cao","—","✓"],["Bộ con dấu đặc biệt","—","✓"],["Ảnh mỗi chuyến","50","Không giới hạn"]]})
print("ok", len(os.listdir(OUT)), "file")
