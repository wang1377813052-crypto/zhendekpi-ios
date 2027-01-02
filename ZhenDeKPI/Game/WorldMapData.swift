import CoreGraphics

// 本文件由 Tools/make_map.py 自动生成；要改地图请修改脚本后重新运行。
struct MapObjectSpec {
    let texture: String
    let centerX: CGFloat
    let bottomY: CGFloat
}

struct NPCSpawnSpec {
    let id: String
    let x: CGFloat
    let y: CGFloat
    let bubble: String
}

struct MapZoneSpec {
    let name: String
    let rect: CGRect
}

struct CampaignDotSpec: Identifiable {
    let name: String
    let x: CGFloat
    let y: CGFloat
    let power: String
    let order: Int
    var id: String { name }
}

enum WorldMapData {
    static let width: CGFloat = 1536
    static let height: CGFloat = 1024
    static let groundTexture = "map_ground"
    static let campaignMapTexture = "map_campaign"
    static let playerStart = CGPoint(x: 760, y: 458)
    /// 可行走边界（SpriteKit 坐标系，y 向上）
    static let walkableMin = CGPoint(x: 10, y: 12)
    static let walkableMax = CGPoint(x: 1526, y: 1012)
    /// 郊野巡游区域（SpriteKit 坐标系）
    static let wilderness = CGRect(x: 64, y: 112, width: 1408, height: 240)

    static let zones: [MapZoneSpec] = [
        MapZoneSpec(name: "后宫西苑", rect: CGRect(x: 448, y: 576, width: 208, height: 160)),
        MapZoneSpec(name: "御花园", rect: CGRect(x: 896, y: 576, width: 192, height: 256)),
        MapZoneSpec(name: "太医院", rect: CGRect(x: 448, y: 736, width: 192, height: 160)),
        MapZoneSpec(name: "观星台", rect: CGRect(x: 1120, y: 736, width: 224, height: 224)),
        MapZoneSpec(name: "金銮殿", rect: CGRect(x: 576, y: 752, width: 384, height: 208)),
        MapZoneSpec(name: "街市", rect: CGRect(x: 96, y: 416, width: 624, height: 160)),
        MapZoneSpec(name: "校场", rect: CGRect(x: 784, y: 416, width: 224, height: 160)),
        MapZoneSpec(name: "南门", rect: CGRect(x: 688, y: 352, width: 144, height: 112)),
        MapZoneSpec(name: "郊野", rect: CGRect(x: 64, y: 112, width: 1408, height: 240)),
        MapZoneSpec(name: "皇城", rect: CGRect(x: 0, y: 0, width: 1536, height: 1024)),
    ]

    static let objects: [MapObjectSpec] = [
        MapObjectSpec(texture: "struct_hall", centerX: 768, bottomY: 854),
        MapObjectSpec(texture: "struct_temple", centerX: 1240, bottomY: 840),
        MapObjectSpec(texture: "shop_white", centerX: 560, bottomY: 814),
        MapObjectSpec(texture: "cabinet", centerX: 622, bottomY: 816),
        MapObjectSpec(texture: "lantern_stone", centerX: 502, bottomY: 818),
        MapObjectSpec(texture: "lantern_stone", centerX: 618, bottomY: 818),
        MapObjectSpec(texture: "shop_orange2f", centerX: 500, bottomY: 672),
        MapObjectSpec(texture: "inn_pink", centerX: 572, bottomY: 672),
        MapObjectSpec(texture: "house_brown", centerX: 640, bottomY: 668),
        MapObjectSpec(texture: "lantern_stone", centerX: 452, bottomY: 676),
        MapObjectSpec(texture: "lantern_stone", centerX: 668, bottomY: 676),
        MapObjectSpec(texture: "flower_rose", centerX: 476, bottomY: 628),
        MapObjectSpec(texture: "flower_rose", centerX: 542, bottomY: 624),
        MapObjectSpec(texture: "flower_sand", centerX: 606, bottomY: 626),
        MapObjectSpec(texture: "flower_sand", centerX: 470, bottomY: 724),
        MapObjectSpec(texture: "flower_rose", centerX: 620, bottomY: 724),
        MapObjectSpec(texture: "tree_dark", centerX: 920, bottomY: 764),
        MapObjectSpec(texture: "blossom_pink", centerX: 1010, bottomY: 784),
        MapObjectSpec(texture: "blossom_white", centerX: 1070, bottomY: 724),
        MapObjectSpec(texture: "blossom_green", centerX: 940, bottomY: 694),
        MapObjectSpec(texture: "blossom_orange", centerX: 1040, bottomY: 640),
        MapObjectSpec(texture: "bush", centerX: 986, bottomY: 722),
        MapObjectSpec(texture: "tree_dark", centerX: 1090, bottomY: 780),
        MapObjectSpec(texture: "bush", centerX: 902, bottomY: 634),
        MapObjectSpec(texture: "flower_rose", centerX: 1006, bottomY: 612),
        MapObjectSpec(texture: "flower_sand", centerX: 952, bottomY: 622),
        MapObjectSpec(texture: "lantern_stone", centerX: 906, bottomY: 718),
        MapObjectSpec(texture: "shop_red1", centerX: 150, bottomY: 544),
        MapObjectSpec(texture: "shop_blue", centerX: 214, bottomY: 544),
        MapObjectSpec(texture: "shop_herb", centerX: 278, bottomY: 544),
        MapObjectSpec(texture: "shop_green", centerX: 342, bottomY: 544),
        MapObjectSpec(texture: "stall_wood", centerX: 400, bottomY: 538),
        MapObjectSpec(texture: "stall_green", centerX: 448, bottomY: 538),
        MapObjectSpec(texture: "cart_a", centerX: 118, bottomY: 538),
        MapObjectSpec(texture: "cart_b", centerX: 492, bottomY: 536),
        MapObjectSpec(texture: "banner_rack", centerX: 398, bottomY: 494),
        MapObjectSpec(texture: "camp_hut", centerX: 880, bottomY: 464),
        MapObjectSpec(texture: "forge", centerX: 810, bottomY: 464),
        MapObjectSpec(texture: "cookset", centerX: 950, bottomY: 464),
        MapObjectSpec(texture: "banner_rack", centerX: 845, bottomY: 508),
        MapObjectSpec(texture: "prop_crate", centerX: 830, bottomY: 456),
        MapObjectSpec(texture: "prop_crate", centerX: 918, bottomY: 456),
        MapObjectSpec(texture: "prop_torii", centerX: 760, bottomY: 424),
        MapObjectSpec(texture: "camp_hut", centerX: 560, bottomY: 224),
        MapObjectSpec(texture: "hut_a", centerX: 460, bottomY: 218),
        MapObjectSpec(texture: "hut_b", centerX: 640, bottomY: 212),
        MapObjectSpec(texture: "boat", centerX: 830, bottomY: 118),
        MapObjectSpec(texture: "cart_a", centerX: 712, bottomY: 260),
        MapObjectSpec(texture: "bridge_rail", centerX: 760, bottomY: 160),
        MapObjectSpec(texture: "bridge_rail", centerX: 760, bottomY: 18),
        MapObjectSpec(texture: "tree_dark", centerX: 60, bottomY: 928),
        MapObjectSpec(texture: "tree_dark", centerX: 124, bottomY: 944),
        MapObjectSpec(texture: "blossom_green", centerX: 192, bottomY: 928),
        MapObjectSpec(texture: "tree_dark", centerX: 260, bottomY: 946),
        MapObjectSpec(texture: "blossom_pink", centerX: 316, bottomY: 900),
        MapObjectSpec(texture: "blossom_white", centerX: 44, bottomY: 848),
        MapObjectSpec(texture: "tree_dark", centerX: 100, bottomY: 816),
        MapObjectSpec(texture: "blossom_green", centerX: 292, bottomY: 828),
        MapObjectSpec(texture: "tree_dark", centerX: 236, bottomY: 852),
        MapObjectSpec(texture: "blossom_white", centerX: 336, bottomY: 964),
        MapObjectSpec(texture: "tree_dark", centerX: 400, bottomY: 934),
        MapObjectSpec(texture: "bush", centerX: 210, bottomY: 964),
        MapObjectSpec(texture: "blossom_white", centerX: 536, bottomY: 912),
        MapObjectSpec(texture: "tree_dark", centerX: 680, bottomY: 884),
        MapObjectSpec(texture: "blossom_pink", centerX: 692, bottomY: 800),
        MapObjectSpec(texture: "tree_dark", centerX: 528, bottomY: 792),
        MapObjectSpec(texture: "tree_dark", centerX: 712, bottomY: 944),
        MapObjectSpec(texture: "bush", centerX: 1140, bottomY: 904),
        MapObjectSpec(texture: "tree_dark", centerX: 1200, bottomY: 964),
        MapObjectSpec(texture: "blossom_green", centerX: 1300, bottomY: 924),
        MapObjectSpec(texture: "bush", centerX: 1420, bottomY: 934),
        MapObjectSpec(texture: "tree_dark", centerX: 1470, bottomY: 854),
        MapObjectSpec(texture: "blossom_pink", centerX: 1440, bottomY: 774),
        MapObjectSpec(texture: "bush", centerX: 1480, bottomY: 694),
        MapObjectSpec(texture: "tree_dark", centerX: 24, bottomY: 644),
        MapObjectSpec(texture: "blossom_white", centerX: 24, bottomY: 552),
        MapObjectSpec(texture: "bush", centerX: 30, bottomY: 724),
        MapObjectSpec(texture: "tree_dark", centerX: 1500, bottomY: 604),
        MapObjectSpec(texture: "blossom_green", centerX: 1490, bottomY: 504),
        MapObjectSpec(texture: "tree_dark", centerX: 1508, bottomY: 404),
        MapObjectSpec(texture: "blossom_pink", centerX: 700, bottomY: 324),
        MapObjectSpec(texture: "tree_dark", centerX: 380, bottomY: 324),
        MapObjectSpec(texture: "bush", centerX: 900, bottomY: 334),
        MapObjectSpec(texture: "tree_dark", centerX: 1000, bottomY: 294),
        MapObjectSpec(texture: "blossom_white", centerX: 1120, bottomY: 324),
        MapObjectSpec(texture: "bush", centerX: 1240, bottomY: 314),
        MapObjectSpec(texture: "tree_dark", centerX: 1350, bottomY: 294),
        MapObjectSpec(texture: "blossom_green", centerX: 300, bottomY: 264),
        MapObjectSpec(texture: "tree_dark", centerX: 180, bottomY: 234),
        MapObjectSpec(texture: "blossom_orange", centerX: 1180, bottomY: 224),
        MapObjectSpec(texture: "tree_dark", centerX: 1420, bottomY: 224),
        MapObjectSpec(texture: "bush", centerX: 90, bottomY: 164),
        MapObjectSpec(texture: "tree_dark", centerX: 980, bottomY: 164),
        MapObjectSpec(texture: "blossom_pink", centerX: 1300, bottomY: 154),
        MapObjectSpec(texture: "bush", centerX: 100, bottomY: 424),
        MapObjectSpec(texture: "bush", centerX: 660, bottomY: 554),
        MapObjectSpec(texture: "bush", centerX: 1090, bottomY: 554),
        MapObjectSpec(texture: "bush", centerX: 1130, bottomY: 414),
    ]

    static let blockers: [CGRect] = [
        CGRect(x: 738, y: 857, width: 59, height: 70),
        CGRect(x: 1208, y: 843, width: 65, height: 113),
        CGRect(x: 530, y: 816, width: 60, height: 58),
        CGRect(x: 584, y: 818, width: 76, height: 25),
        CGRect(x: 489, y: 820, width: 26, height: 23),
        CGRect(x: 605, y: 820, width: 26, height: 23),
        CGRect(x: 482, y: 674, width: 36, height: 42),
        CGRect(x: 542, y: 674, width: 60, height: 58),
        CGRect(x: 614, y: 670, width: 52, height: 52),
        CGRect(x: 439, y: 678, width: 26, height: 23),
        CGRect(x: 655, y: 678, width: 26, height: 23),
        CGRect(x: 915, y: 764, width: 10, height: 9),
        CGRect(x: 1005, y: 784, width: 10, height: 9),
        CGRect(x: 1065, y: 724, width: 10, height: 9),
        CGRect(x: 935, y: 694, width: 10, height: 9),
        CGRect(x: 1035, y: 640, width: 10, height: 9),
        CGRect(x: 980, y: 722, width: 12, height: 8),
        CGRect(x: 1085, y: 780, width: 10, height: 9),
        CGRect(x: 896, y: 634, width: 12, height: 8),
        CGRect(x: 893, y: 720, width: 26, height: 23),
        CGRect(x: 120, y: 546, width: 60, height: 56),
        CGRect(x: 194, y: 546, width: 40, height: 44),
        CGRect(x: 257, y: 546, width: 42, height: 46),
        CGRect(x: 320, y: 546, width: 44, height: 44),
        CGRect(x: 374, y: 540, width: 52, height: 40),
        CGRect(x: 422, y: 540, width: 52, height: 40),
        CGRect(x: 106, y: 540, width: 23, height: 21),
        CGRect(x: 480, y: 538, width: 23, height: 22),
        CGRect(x: 851, y: 466, width: 58, height: 72),
        CGRect(x: 790, y: 466, width: 41, height: 57),
        CGRect(x: 921, y: 466, width: 58, height: 42),
        CGRect(x: 823, y: 457, width: 14, height: 12),
        CGRect(x: 911, y: 457, width: 14, height: 12),
        CGRect(x: 744, y: 424, width: 6, height: 12),
        CGRect(x: 770, y: 424, width: 6, height: 12),
        CGRect(x: 531, y: 226, width: 58, height: 72),
        CGRect(x: 441, y: 220, width: 38, height: 33),
        CGRect(x: 618, y: 214, width: 43, height: 26),
        CGRect(x: 700, y: 262, width: 23, height: 21),
        CGRect(x: 55, y: 928, width: 10, height: 9),
        CGRect(x: 119, y: 944, width: 10, height: 9),
        CGRect(x: 187, y: 928, width: 10, height: 9),
        CGRect(x: 255, y: 946, width: 10, height: 9),
        CGRect(x: 311, y: 900, width: 10, height: 9),
        CGRect(x: 39, y: 848, width: 10, height: 9),
        CGRect(x: 95, y: 816, width: 10, height: 9),
        CGRect(x: 287, y: 828, width: 10, height: 9),
        CGRect(x: 231, y: 852, width: 10, height: 9),
        CGRect(x: 331, y: 964, width: 10, height: 9),
        CGRect(x: 395, y: 934, width: 10, height: 9),
        CGRect(x: 204, y: 964, width: 12, height: 8),
        CGRect(x: 531, y: 912, width: 10, height: 9),
        CGRect(x: 675, y: 884, width: 10, height: 9),
        CGRect(x: 687, y: 800, width: 10, height: 9),
        CGRect(x: 523, y: 792, width: 10, height: 9),
        CGRect(x: 707, y: 944, width: 10, height: 9),
        CGRect(x: 1134, y: 904, width: 12, height: 8),
        CGRect(x: 1195, y: 964, width: 10, height: 9),
        CGRect(x: 1295, y: 924, width: 10, height: 9),
        CGRect(x: 1414, y: 934, width: 12, height: 8),
        CGRect(x: 1465, y: 854, width: 10, height: 9),
        CGRect(x: 1435, y: 774, width: 10, height: 9),
        CGRect(x: 1474, y: 694, width: 12, height: 8),
        CGRect(x: 19, y: 644, width: 10, height: 9),
        CGRect(x: 19, y: 552, width: 10, height: 9),
        CGRect(x: 24, y: 724, width: 12, height: 8),
        CGRect(x: 1495, y: 604, width: 10, height: 9),
        CGRect(x: 1485, y: 504, width: 10, height: 9),
        CGRect(x: 1503, y: 404, width: 10, height: 9),
        CGRect(x: 695, y: 324, width: 10, height: 9),
        CGRect(x: 375, y: 324, width: 10, height: 9),
        CGRect(x: 894, y: 334, width: 12, height: 8),
        CGRect(x: 995, y: 294, width: 10, height: 9),
        CGRect(x: 1115, y: 324, width: 10, height: 9),
        CGRect(x: 1234, y: 314, width: 12, height: 8),
        CGRect(x: 1345, y: 294, width: 10, height: 9),
        CGRect(x: 295, y: 264, width: 10, height: 9),
        CGRect(x: 175, y: 234, width: 10, height: 9),
        CGRect(x: 1175, y: 224, width: 10, height: 9),
        CGRect(x: 1415, y: 224, width: 10, height: 9),
        CGRect(x: 84, y: 164, width: 12, height: 8),
        CGRect(x: 975, y: 164, width: 10, height: 9),
        CGRect(x: 1295, y: 154, width: 10, height: 9),
        CGRect(x: 94, y: 424, width: 12, height: 8),
        CGRect(x: 654, y: 554, width: 12, height: 8),
        CGRect(x: 1084, y: 554, width: 12, height: 8),
        CGRect(x: 1124, y: 414, width: 12, height: 8),
        CGRect(x: 32, y: 0, width: 688, height: 112),
        CGRect(x: 800, y: 0, width: 688, height: 112),
    ]

    static let npcSpawns: [NPCSpawnSpec] = [
        NPCSpawnSpec(id: "taifu", x: 700, y: 818, bubble: "奏"),
        NPCSpawnSpec(id: "hubu", x: 214, y: 520, bubble: "奏"),
        NPCSpawnSpec(id: "nong", x: 310, y: 508, bubble: "奏"),
        NPCSpawnSpec(id: "guoshi", x: 1240, y: 810, bubble: "奏"),
        NPCSpawnSpec(id: "gongzhu", x: 1000, y: 684, bubble: "奏"),
        NPCSpawnSpec(id: "wujiang", x: 884, y: 424, bubble: "奏"),
        NPCSpawnSpec(id: "taiyi", x: 560, y: 788, bubble: "医"),
        NPCSpawnSpec(id: "gugu", x: 456, y: 650, bubble: "宫"),
        NPCSpawnSpec(id: "gufei", x: 500, y: 640, bubble: "妃"),
        NPCSpawnSpec(id: "shufei", x: 572, y: 638, bubble: "妃"),
        NPCSpawnSpec(id: "wanpin", x: 640, y: 634, bubble: "妃"),
        NPCSpawnSpec(id: "yicheng", x: 560, y: 196, bubble: "驿"),
    ]

    /// 舆图上的州点（x/y 为 0~1 归一化坐标）
    static let campaignDots: [CampaignDotSpec] = [
        CampaignDotSpec(name: "京城", x: 0.5000, y: 0.6120, power: "mine", order: 0),
        CampaignDotSpec(name: "京畿", x: 0.4590, y: 0.5599, power: "mine", order: 0),
        CampaignDotSpec(name: "河东", x: 0.3906, y: 0.5469, power: "mine", order: 0),
        CampaignDotSpec(name: "河北", x: 0.5664, y: 0.5208, power: "mine", order: 0),
        CampaignDotSpec(name: "中原", x: 0.5078, y: 0.6510, power: "mine", order: 0),
        CampaignDotSpec(name: "江东", x: 0.6055, y: 0.6771, power: "mine", order: 0),
        CampaignDotSpec(name: "巴蜀", x: 0.3516, y: 0.6771, power: "mine", order: 0),
        CampaignDotSpec(name: "岭南", x: 0.5469, y: 0.7812, power: "mine", order: 0),
        CampaignDotSpec(name: "陇西", x: 0.3125, y: 0.5729, power: "mine", order: 0),
        CampaignDotSpec(name: "雁门", x: 0.4199, y: 0.2995, power: "beidi", order: 0),
        CampaignDotSpec(name: "云中", x: 0.5859, y: 0.2865, power: "beidi", order: 1),
        CampaignDotSpec(name: "朔方", x: 0.3418, y: 0.2214, power: "beidi", order: 2),
        CampaignDotSpec(name: "漠北", x: 0.5000, y: 0.1953, power: "beidi", order: 3),
        CampaignDotSpec(name: "狼山", x: 0.6641, y: 0.2083, power: "beidi", order: 4),
        CampaignDotSpec(name: "单庭", x: 0.5078, y: 0.1172, power: "beidi", order: 5),
        CampaignDotSpec(name: "建宁", x: 0.4199, y: 0.8464, power: "nanzhao", order: 0),
        CampaignDotSpec(name: "苍山", x: 0.2930, y: 0.8333, power: "nanzhao", order: 1),
        CampaignDotSpec(name: "洱海", x: 0.3516, y: 0.8984, power: "nanzhao", order: 2),
        CampaignDotSpec(name: "永昌", x: 0.3711, y: 0.9505, power: "nanzhao", order: 3),
        CampaignDotSpec(name: "澎湖", x: 0.8594, y: 0.8333, power: "haikou", order: 0),
        CampaignDotSpec(name: "东澳", x: 0.8008, y: 0.7292, power: "haikou", order: 1),
        CampaignDotSpec(name: "夷洲", x: 0.8203, y: 0.9115, power: "haikou", order: 2),
    ]
}
