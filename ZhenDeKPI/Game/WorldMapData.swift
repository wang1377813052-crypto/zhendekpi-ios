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
}

enum WorldMapData {
    static let width: CGFloat = 768
    static let height: CGFloat = 640
    static let groundTexture = "map_ground"
    static let playerStart = CGPoint(x: 392, y: 84)
    /// 可行走边界（SpriteKit 坐标系，y 向上）
    static let walkableMin = CGPoint(x: 10, y: 12)
    static let walkableMax = CGPoint(x: 758, y: 628)

    static let objects: [MapObjectSpec] = [
        MapObjectSpec(texture: "struct_hall", centerX: 392, bottomY: 464),
        MapObjectSpec(texture: "struct_temple", centerX: 600, bottomY: 456),
        MapObjectSpec(texture: "shop_red1", centerX: 74, bottomY: 340),
        MapObjectSpec(texture: "shop_blue", centerX: 134, bottomY: 340),
        MapObjectSpec(texture: "shop_herb", centerX: 190, bottomY: 340),
        MapObjectSpec(texture: "shop_green", centerX: 246, bottomY: 340),
        MapObjectSpec(texture: "inn_pink", centerX: 322, bottomY: 340),
        MapObjectSpec(texture: "shop_orange2f", centerX: 444, bottomY: 340),
        MapObjectSpec(texture: "hut_a", centerX: 96, bottomY: 208),
        MapObjectSpec(texture: "hut_b", centerX: 160, bottomY: 208),
        MapObjectSpec(texture: "house_brown", centerX: 236, bottomY: 200),
        MapObjectSpec(texture: "prop_torii", centerX: 392, bottomY: 40),
        MapObjectSpec(texture: "prop_crate", centerX: 362, bottomY: 336),
        MapObjectSpec(texture: "prop_crate", centerX: 466, bottomY: 338),
        MapObjectSpec(texture: "prop_crate", centerX: 64, bottomY: 334),
        MapObjectSpec(texture: "tree_dark", centerX: 56, bottomY: 544),
        MapObjectSpec(texture: "tree_dark", centerX: 124, bottomY: 560),
        MapObjectSpec(texture: "blossom_green", centerX: 192, bottomY: 544),
        MapObjectSpec(texture: "tree_dark", centerX: 260, bottomY: 562),
        MapObjectSpec(texture: "blossom_pink", centerX: 316, bottomY: 516),
        MapObjectSpec(texture: "blossom_white", centerX: 44, bottomY: 464),
        MapObjectSpec(texture: "tree_dark", centerX: 100, bottomY: 432),
        MapObjectSpec(texture: "blossom_green", centerX: 292, bottomY: 444),
        MapObjectSpec(texture: "tree_dark", centerX: 236, bottomY: 468),
        MapObjectSpec(texture: "blossom_white", centerX: 536, bottomY: 528),
        MapObjectSpec(texture: "tree_dark", centerX: 680, bottomY: 500),
        MapObjectSpec(texture: "blossom_pink", centerX: 692, bottomY: 416),
        MapObjectSpec(texture: "tree_dark", centerX: 528, bottomY: 408),
        MapObjectSpec(texture: "tree_dark", centerX: 712, bottomY: 560),
        MapObjectSpec(texture: "blossom_pink", centerX: 576, bottomY: 268),
        MapObjectSpec(texture: "blossom_white", centerX: 664, bottomY: 280),
        MapObjectSpec(texture: "blossom_green", centerX: 720, bottomY: 240),
        MapObjectSpec(texture: "blossom_orange", centerX: 552, bottomY: 210),
        MapObjectSpec(texture: "blossom_pink", centerX: 712, bottomY: 184),
        MapObjectSpec(texture: "blossom_white", centerX: 584, bottomY: 152),
        MapObjectSpec(texture: "blossom_green", centerX: 664, bottomY: 144),
        MapObjectSpec(texture: "blossom_orange", centerX: 736, bottomY: 304),
        MapObjectSpec(texture: "tree_dark", centerX: 64, bottomY: 16),
        MapObjectSpec(texture: "blossom_green", centerX: 140, bottomY: 24),
        MapObjectSpec(texture: "tree_dark", centerX: 220, bottomY: 12),
        MapObjectSpec(texture: "blossom_pink", centerX: 540, bottomY: 16),
        MapObjectSpec(texture: "tree_dark", centerX: 620, bottomY: 20),
        MapObjectSpec(texture: "blossom_white", centerX: 700, bottomY: 14),
        MapObjectSpec(texture: "tree_dark", centerX: 744, bottomY: 80),
        MapObjectSpec(texture: "blossom_green", centerX: 740, bottomY: 352),
        MapObjectSpec(texture: "tree_dark", centerX: 24, bottomY: 260),
        MapObjectSpec(texture: "blossom_white", centerX: 24, bottomY: 168),
        MapObjectSpec(texture: "tree_dark", centerX: 744, bottomY: 140),
        MapObjectSpec(texture: "bush", centerX: 48, bottomY: 296),
        MapObjectSpec(texture: "bush", centerX: 168, bottomY: 184),
        MapObjectSpec(texture: "bush", centerX: 288, bottomY: 170),
        MapObjectSpec(texture: "bush", centerX: 600, bottomY: 296),
        MapObjectSpec(texture: "bush", centerX: 696, bottomY: 320),
        MapObjectSpec(texture: "bush", centerX: 520, bottomY: 44),
        MapObjectSpec(texture: "bush", centerX: 748, bottomY: 460),
    ]

    static let blockers: [CGRect] = [
        CGRect(x: 362, y: 467, width: 59, height: 70),
        CGRect(x: 568, y: 459, width: 65, height: 113),
        CGRect(x: 44, y: 342, width: 60, height: 56),
        CGRect(x: 114, y: 342, width: 40, height: 44),
        CGRect(x: 169, y: 342, width: 42, height: 46),
        CGRect(x: 224, y: 342, width: 44, height: 44),
        CGRect(x: 292, y: 342, width: 60, height: 58),
        CGRect(x: 426, y: 342, width: 36, height: 42),
        CGRect(x: 77, y: 210, width: 38, height: 33),
        CGRect(x: 138, y: 210, width: 43, height: 26),
        CGRect(x: 210, y: 202, width: 52, height: 52),
        CGRect(x: 376, y: 40, width: 6, height: 12),
        CGRect(x: 402, y: 40, width: 6, height: 12),
        CGRect(x: 355, y: 337, width: 14, height: 12),
        CGRect(x: 459, y: 339, width: 14, height: 12),
        CGRect(x: 57, y: 335, width: 14, height: 12),
        CGRect(x: 51, y: 544, width: 10, height: 9),
        CGRect(x: 119, y: 560, width: 10, height: 9),
        CGRect(x: 187, y: 544, width: 10, height: 9),
        CGRect(x: 255, y: 562, width: 10, height: 9),
        CGRect(x: 311, y: 516, width: 10, height: 9),
        CGRect(x: 39, y: 464, width: 10, height: 9),
        CGRect(x: 95, y: 432, width: 10, height: 9),
        CGRect(x: 287, y: 444, width: 10, height: 9),
        CGRect(x: 231, y: 468, width: 10, height: 9),
        CGRect(x: 531, y: 528, width: 10, height: 9),
        CGRect(x: 675, y: 500, width: 10, height: 9),
        CGRect(x: 687, y: 416, width: 10, height: 9),
        CGRect(x: 523, y: 408, width: 10, height: 9),
        CGRect(x: 707, y: 560, width: 10, height: 9),
        CGRect(x: 571, y: 268, width: 10, height: 9),
        CGRect(x: 659, y: 280, width: 10, height: 9),
        CGRect(x: 715, y: 240, width: 10, height: 9),
        CGRect(x: 547, y: 210, width: 10, height: 9),
        CGRect(x: 707, y: 184, width: 10, height: 9),
        CGRect(x: 579, y: 152, width: 10, height: 9),
        CGRect(x: 659, y: 144, width: 10, height: 9),
        CGRect(x: 731, y: 304, width: 10, height: 9),
        CGRect(x: 59, y: 16, width: 10, height: 9),
        CGRect(x: 135, y: 24, width: 10, height: 9),
        CGRect(x: 215, y: 12, width: 10, height: 9),
        CGRect(x: 535, y: 16, width: 10, height: 9),
        CGRect(x: 615, y: 20, width: 10, height: 9),
        CGRect(x: 695, y: 14, width: 10, height: 9),
        CGRect(x: 739, y: 80, width: 10, height: 9),
        CGRect(x: 735, y: 352, width: 10, height: 9),
        CGRect(x: 19, y: 260, width: 10, height: 9),
        CGRect(x: 19, y: 168, width: 10, height: 9),
        CGRect(x: 739, y: 140, width: 10, height: 9),
        CGRect(x: 42, y: 296, width: 12, height: 8),
        CGRect(x: 162, y: 184, width: 12, height: 8),
        CGRect(x: 282, y: 170, width: 12, height: 8),
        CGRect(x: 594, y: 296, width: 12, height: 8),
        CGRect(x: 690, y: 320, width: 12, height: 8),
        CGRect(x: 514, y: 44, width: 12, height: 8),
        CGRect(x: 742, y: 460, width: 12, height: 8),
    ]

    static let npcSpawns: [NPCSpawnSpec] = [
        NPCSpawnSpec(id: "taifu", x: 350, y: 434),
        NPCSpawnSpec(id: "hubu", x: 134, y: 317),
        NPCSpawnSpec(id: "nong", x: 246, y: 314),
        NPCSpawnSpec(id: "guoshi", x: 600, y: 432),
        NPCSpawnSpec(id: "gongzhu", x: 634, y: 200),
        NPCSpawnSpec(id: "wujiang", x: 424, y: 52),
    ]
}
