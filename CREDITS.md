# 素材来源与许可 / Credits（v3.0 国风重制）

v3.0 起全部美术与字体均改用开源国风素材；v2 的 Ninja Adventure 像素素材已全部移除。

## 1. Guofeng Tea House & Courtyard — Free 32x32 Pixel Art Starter Pack（v1.0）

- 作者：ann96619
- 页面：https://ann96619.itch.io/guofeng-tea-house-courtyard-free-32x32-pixel-art-starter-pack
- 许可：作者免费商用许可（可无限用于个人 / 商业作品，可修改、重上色、缩放；不可将原始素材单独转售 / 再分发为素材包）
- 工程内使用方式：
  - **10 块 32×32 国风地砖**（青砖、木地板、锦鲤池、花格窗、红毯、朱柱白墙、青瓦屋檐、石板、青石桥、粉墙）→ 由 `Tools/make_map.py` 拼成 48×32 格大地图与 16 座建筑（金銮殿重檐、太医院、观星台、栖凤宫、漱玉轩、街市六铺、校场、南门双阙、驿站、水榭），见 `Resources/Art/bld_*.png` 与 `map_ground.png`
  - **16 件庭院道具**（竹丛、山水屏风、古琴案、铜香炉、朱红宫灯、桃树、石灯、青花瓷瓶、卷轴架、茶桌、柜台、酒坛、木栏、绣墩、荷花）→ `Resources/Art/prop_*.png`
  - **汉服人物行走帧**（青衫书生 / 粉裙少女，32×32，四方向各 4 帧）→ 由 `Tools/make_characters.py` 做配色重上色，生成皇帝、六部大臣、太医令、长公主、三位妃嫔、掌事姑姑、老驿丞共 13 套角色与头像（`{key}_{dir}_{0..3}.png`、`face_{key}.png`）；复制的基础帧存放于 `Tools/source_chars/`

## 2. East Asian UI Starter Kit (free)

- 作者：gamecharworkshop
- 页面：https://gamecharworkshop.itch.io/east-asian-ui-starter-kit-free
- 许可：作者免费许可（可用于个人 / 商业作品，可编辑、裁切、缩放；不可转售或再分发原始素材）；该套件说明标注其原画由生成式 AI 辅助制作后人工挑选修整
- 工程内使用：靛蓝描金云纹匾额 `ui_plaque.png`（面板抬头）、青花描金宣纸面板 `ui_panel_paper.png`（弹窗九宫格）、靛蓝金角大按钮 `ui_btn_wide_*.png`（主按钮）、圆形关闭钮 `ui_btn_close.png`、手绘图标 `ui_icon_chest / home / star / heart / battle / bell / jar.png`（五项 KPI 与后宫 / 征战 / 太医院入口）

## 3. Xianxia Pixel Pack

- 作者：willYEE
- 页面：https://willyee.itch.io/xianxia-pixel-pack
- 许可：CC0 1.0 Universal（公有领域）
- 工程内使用：朱漆云纹按钮 `ui_btn_jade*.png`（次要按钮）、金云纹分隔饰 `ui_divider_cloud.png`

## 4. Xuanhuan Mood Art — 24 Eastern Fantasy Illustrations

- 作者：willYEE
- 页面：https://willyee.itch.io/xuanhuan-mood-art
- 许可：CC0 1.0 Universal（公有领域）；作者说明为 AI（Krea 2）生成并人工挑选
- 工程内使用（1920×1080 原图缩放为 1600×900 / 1280×720 PNG）：
  - `bg_title.png`（04 Celestial Palace）开始页
  - `bg_harem.png`（22 Peach Blossom Stream）后宫面板
  - `bg_war.png`（20 Blood Moon Battlefield）征战面板
  - `bg_health.png`（21 Herb Valley）太医院面板
  - `bg_assess.png`（17 Star Platform）月度考核
  - `bg_over.png`（24 Shattered Sky）退位结局
  - `ev_01.png` ~ `ev_08.png`（07 Immortal Gate、05 Lotus Lake、12 Moonlit Bamboo、23 Star River Boat、01 Sword Flight、09 Floating Isles、06 Bronze Gate、03 Dragon in the Clouds）奏折 / 巡游奇遇横幅

## 5. 字体（SIL Open Font License 1.1）

| 文件 | 字体 | 来源 | 用途 |
| --- | --- | --- | --- |
| `MaShanZheng-Regular.ttf` | Ma Shan Zheng 马善政毛笔楷书 | https://github.com/google/fonts/tree/main/ofl/mashanzheng | 标题、印章、数字、描金按钮 |
| `ZCOOLXiaoWei-Regular.ttf` | ZCOOL XiaoWei 站酷小薇体 | https://github.com/google/fonts/tree/main/ofl/zcoolxiaowei | 正文、徽章、标签 |
| `LongCang-Regular.ttf` | Long Cang 龙藏体 | https://github.com/google/fonts/tree/main/ofl/longcang | 副题、批注、题跋 |

字体文件位于 `ZhenDeKPI/Resources/Fonts/`，已在 `Info.plist` 的 `UIAppFonts` 中注册；许可全文见 https://openfontlicense.org 。

## 6. 程序化生成内容

- `map_campaign.png`：由 `Tools/make_map.py` 以宣纸底 + 水墨山形 + 河流 + 州点绘制的「天下舆图」（节点名称使用上述 OFL 字体）
- `sign_*.png`：金銮殿、太医院、观星台、栖凤宫、漱玉轩、茶酒药书布当、校场、驿站等描金牌匾，脚本用 OFL 字体渲染
- `shadow.png`：角色脚下柔影
- `AppIcon.png`：靛蓝底 + 描金回纹边框 + 金砂「朕」字 + 朱砂「KPI」印，脚本用 Ma Shan Zheng 字体绘制
- 其余玩法文案、代码与版式为项目原创

## 许可文本

CC0 1.0 Universal 全文见 `LICENSES/CC0-1.0.txt`。
