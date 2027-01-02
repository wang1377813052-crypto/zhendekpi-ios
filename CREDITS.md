# 素材来源与许可 / Credits

## Ninja Adventure Asset Pack

- 作者：Pixel-Boy 与 AAA
- 素材包页面：https://pixel-boy.itch.io/ninja-adventure-asset-pack
- 许可：Creative Commons Zero 1.0 Universal（CC0，公有领域，可商用、无需署名；此处主动署名致谢）
- 获取途径：通过 GitHub 镜像仓库 `MarioLDD/Kuroshiro-adventure` 中 `Assets/NinjaAdventure/` 目录下的文件（经 jsDelivr 拉取）。这些文件是 Ninja Adventure Asset Pack 的未改动拷贝；本工程仅做裁切、透明底清理、拼图与地图预渲染，未手绘或生成新图。

### 使用到的素材

| 游戏内文件 | 来源（素材包内路径） | 说明 |
| --- | --- | --- |
| `struct_hall.png`、`struct_temple.png` | `Backgrounds/Tilesets/TilesetHouse.png` | 金銮殿、寺庙（裁切并清除杂边） |
| `shop_red1.png`、`shop_white.png`、`shop_red2.png`、`shop_blue.png`、`shop_green.png`、`shop_herb.png`、`shop_orange2f.png`、`inn_pink.png` | `Backgrounds/Tilesets/TilesetHouse.png` | 集市铺子、钱庄、客栈、酒楼 |
| `house_brown.png`、`hut_a.png`、`hut_b.png` | `Backgrounds/Tilesets/TilesetHouse.png` | 民居、茅屋 |
| `prop_torii.png`、`prop_crate.png` | `Backgrounds/Tilesets/TilesetHouse.png` | 南门牌坊、木箱 |
| `tree_dark.png`、`blossom_pink.png`、`blossom_green.png`、`blossom_white.png`、`blossom_orange.png`、`bush.png` | `Backgrounds/Tilesets/TilesetNature.png` | 松树与各色花树、灌木 |
| `map_ground.png` | `Backgrounds/Tilesets/TilesetField.png`（草地、土路）、`TilesetFloor.png`（夯土/地砖） | 由 `Tools/make_map.py` 用 16×16 图块拼接预渲染的 768×640 地面图 |
| 角色帧 `player_*` | `Actor/Characters/Samurai/SpriteSheet.png` | 皇帝（4 方向 × 4 帧，16×16） |
| 角色帧 `taifu_*`、`face_taifu.png` | `Actor/Characters/OldMan/` | 王太傅 |
| 角色帧 `hubu_*`、`face_hubu.png` | `Actor/Characters/Inspector/` | 钱侍郎 |
| 角色帧 `nong_*`、`face_nong.png` | `Actor/Characters/Villager3/` | 赵老农 |
| 角色帧 `guoshi_*`、`face_guoshi.png` | `Actor/Characters/Monk/` | 玄机子 |
| 角色帧 `gongzhu_*`、`face_gongzhu.png` | `Actor/Characters/Princess/` | 长公主 |
| 角色帧 `wujiang_*`、`face_wujiang.png` | `Actor/Characters/FighterWhite/` | 铁柱 |
| `shadow.png` | `Actor/Characters/Shadow.png` | 脚下影子 |
| 角色帧 `taiyi_*`、`face_taiyi.png` | `Actor/Characters/Master/` | 太医令 |
| 角色帧 `gufei_*`、`face_gufei.png` | `Actor/Characters/Woman/` | 贵妃·苏氏 |
| 角色帧 `shufei_*`、`face_shufei.png` | `Actor/Characters/Villager2/` | 淑妃·柳氏 |
| 角色帧 `wanpin_*`、`face_wanpin.png` | `Actor/Characters/Villager4/` | 婉嫔·陈氏 |
| 角色帧 `gugu_*`、`face_gugu.png` | `Actor/Characters/OldWoman/` | 掌事姑姑 |
| 角色帧 `yicheng_*`、`face_yicheng.png` | `Actor/Characters/OldMan3/` | 老驿丞 |
| `camp_hut.png`、`forge.png`、`lantern_stone.png`、`cookset.png`、`stall_wood.png`、`stall_green.png` | `Backgrounds/Tilesets/TilesetHouse.png` | 军帐/驿站、丹炉、石灯笼、灶台、集市摊位（裁切清理） |
| `cart_a.png`、`cart_b.png`、`banner_rack.png`、`cabinet.png`、`bridge_rail.png` | `Backgrounds/Tilesets/TilesetElement.png` | 矿车、旗架、药柜、桥栏 |
| `flower_rose.png`、`flower_sand.png`、`flower_stone.png` | `Backgrounds/Tilesets/TilesetFloorDetail.png` | 花丛点缀 |
| `water_plain.png`、`water_deep.png`、`water_shore.png`、`sand.png` | `Backgrounds/Tilesets/TilesetWater.png` | 水面/沙滩图块（make_map 拼接河海） |
| `boat.png` | `Backgrounds/Vehicles/Boat.png` | 渡口小船 |
| `ui_paper.png`、`ui_title_bg.png` | 由 `Tools/` 脚本程序化生成 | 宣纸纹理、水墨山水开始页（非素材包内容） |
| `Assets.xcassets/AppIcon.appiconset/AppIcon.png` | 由上述建筑、人物、花树、牌坊素材与水墨背景拼合 | 应用图标 |
| `map_campaign.png` | 程序化绘制（宣纸底+势力色块+州点+罗盘） | 征战面板的「天下舆图」 |

### 许可文本

CC0 1.0 Universal 全文见 `LICENSES/NinjaAdventure-CC0.txt`，或访问 https://creativecommons.org/publicdomain/zero/1.0/ 。

## 其他

- 界面字体使用 iOS 系统自带的宋体（Songti SC）与系统字体，未内嵌第三方字体文件。
- 其余代码、文案与玩法设计为本项目原创。
