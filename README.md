# 朕的KPI（ZhenDeKPI）

国风俯视角探索 + 奏折决策 + 征战 / 后宫 / 健康 / 巡游系统的 iPhone / iPad 原生小游戏 v3.0（SwiftUI + SpriteKit，通用设备）。

> v3.0 是一次彻底的美术重制：32×32 汉服人物与国风建筑地砖（Guofeng Tea House 开源像素素材）、仙侠意境插画（Xuanhuan Mood Art，CC0）、靛蓝描金匾额与青花描金宣纸面板（East Asian UI Starter Kit）、三款 OFL 开源书法字体，取代了 v2 的旧像素素材与系统字体。
>
> 玩法不变：拖动摇杆巡视 48×32 格（1536×1024）的皇城与郊野——在宫内走近大人会被拦驾启奏；走出南门巡游会随机触发十四种奇遇；兵部可北上征讨北狄、南下平定南诏、东进剿灭海寇；后宫可与妃嫔互动、侍寝得子并培养皇嗣；太医院掌管龙体与精力。每批一件奏折耗一日，满 12 日进行「吏部月度 KPI 考核」，国库 / 民心 / 威望 / 龙体 / 兵力任何一项归零即触发退位结局。

## 当前内容

- 48×32 格（32px 地砖）国风大地图：金銮殿（重檐双阙样式）、太医院、后宫西苑（栖凤宫 / 漱玉轩 + 锦鲤池）、御花园、观星台、街市（茶酒药书布当六铺）、校场、南门双阙、郊野驿站、水榭、码头与南河石桥
- 13 套 32×32 汉服角色（皇帝玄色龙袍 + 金冠，太傅紫袍银发，六部大臣各色官袍，长公主 / 贵妃 / 淑妃 / 婉嫔各色襦裙，掌事姑姑，太医令，驿丞），四向行走帧 + 100×100 像素头像
- 12 位可交互人物（6 位奏折大人 + 太医令 / 掌事姑姑 / 三位妃嫔 / 老驿丞），头顶「奏 / 医 / 宫 / 妃 / 驿」毛笔字气泡
- 征战系统：水墨舆图（势力州点随战果变色）、北狄 / 南诏 / 海寇军力与州数、出征（兵力 / 粮草滑杆）、战报结算与灭国、招兵犒赏；疆域扩大提升月度岁入
- 巡游系统：郊野行走自动触发 14 种随机奇遇（山贼 / 灾民 / 郎中 / 古寺 / 细作 / 商队 / 绣娘 / 遇虎…）
- 后宫系统：妃嫔圣眷（聊天 / 赏赐 / 侍寝）、怀孕 3 月产子（随机命名皇子 / 公主）、皇嗣学识 / 武艺 / 仁德培养，子嗣数量计入月度考核
- 健康系统：精力与病症（积劳成乏·奏折七折 / 风寒·八折），太医诊治、静养半日、参汤进补
- 月度 KPI 考核（五项指标 S~D + 吏部评语 + 疆域 / 子嗣 / 兵力栏）与五种归零结局
- 界面：仙侠插画开始页 / 事件横幅 / 弹窗底图、靛蓝云纹匾额抬头、青花描金九宫格宣纸面板、金玉双色按钮、手绘图标、新 App 图标

## 目录结构

```
ZhenDeKPI/
├── project.yml                     # XcodeGen 工程描述（仓库不含 .xcodeproj）
├── README.md
├── CREDITS.md                      # 素材来源与许可
├── LICENSES/CC0-1.0.txt            # CC0 许可全文
├── Tools/
│   ├── make_characters.py          # 13 套汉服角色帧 + 头像生成（配色重上色）
│   ├── make_map.py                 # 地图生成脚本（地砖 + 建筑合成 + WorldMapData.swift + 舆图）
│   ├── chars_preview.png           # 角色配色预览
│   ├── map_preview.png             # 地图合成预览（含碰撞框与站位）
│   ├── source_chars/               # 汉服书生 / 少女基础行走帧（32×32）
│   └── source_guofeng/             # 32×32 国风地砖与庭院道具源素材
└── ZhenDeKPI/
    ├── App/ZhenDeKPIApp.swift      # @main 入口
    ├── Models/
    │   ├── GameModels.swift        # KPI、事件、评级、结局等数据模型
    │   ├── EventLibrary.swift      # 六位大人 + 18 份奏折文案与数值
    │   └── GameState.swift         # 全局状态与阶段流转
    ├── Game/
    │   ├── WorldMapData.swift      # 自动生成的地图数据（物件、碰撞框、站位、舆图州点、区域）
    │   └── GameScene.swift         # SpriteKit 场景：32px 角色、NPC 气泡、碰撞、相机、巡游触发
    ├── UI/
    │   ├── Theme.swift             # 配色、OFL 字体、九宫格面板 / 匾额、按钮样式、印章、插画底图
    │   ├── RootView.swift          # 根视图（菜单 ↔ 游戏）
    │   ├── StartView.swift         # 天宫插画开始页
    │   ├── GameScreen.swift        # 主界面 HUD（五维 KPI + 精力 + 三个圆形入口）、摇杆、弹层调度
    │   ├── JoystickView.swift      # 描金云纹虚拟摇杆
    │   ├── EventDialogView.swift   # 奏折 / 巡游奇遇弹窗（插画横幅 + 宣纸面板）
    │   ├── HaremView.swift         # 后宫面板（桃花溪插画底）
    │   ├── WarView.swift           # 征战面板（血月战场插画底 + 水墨舆图）
    │   ├── HealthView.swift        # 太医院面板（药谷插画底）
    │   ├── AssessmentView.swift    # 月度考核报告 + 退位结局
    │   └── RulesCardView.swift     # 玩法说明 / 教学卡
    └── Resources/
        ├── Assets.xcassets/        # AppIcon、AccentColor
        ├── Fonts/                  # MaShanZheng / ZCOOLXiaoWei / LongCang（OFL 1.1）
        └── Art/                    # 角色帧、头像、建筑、道具、地砖、UI 部件、插画
```

## 在 Mac 上构建

需要 macOS + Xcode 15 或更新版本；最低部署版本 iOS 16.0。工程文件由 XcodeGen 生成，仓库里不包含 `.xcodeproj`：

```bash
brew install xcodegen
cd ZhenDeKPI
xcodegen generate
open ZhenDeKPI.xcodeproj
```

在 Xcode 里选择任意 iPhone / iPad 模拟器直接 Run 即可。真机运行需在 target 的 Signing & Capabilities 里选择自己的 Team，并按需修改 Bundle Identifier（默认 `com.zhendekpi.game`）。

没有 Mac 时的替代方案：租用云 Mac（如 MacinCloud 等）；或者直接用下面已经跑通的云端构建。

## 云端构建（已跑通）

没有 Mac 也可以构建：代码托管在 GitHub 仓库 `wang1377813052-crypto/zhendekpi-ios`，并接到了 Bitrise（现有 App 里新增的 workflow：`zhendekpi-unsigned`）。每次构建自动完成：

1. `xcodegen generate` 生成工程
2. `xcodebuild` 编译 Release 未签名设备包并打成 `ZhenDeKPI-unsigned.ipa`
3. 编译模拟器 Debug 包，在 iPhone 16 Pro 模拟器里自动跑冒烟测试并截图（开始页 → 进入游戏 → 自动走路触发奏折 → 批阅结果 → 巡游奇遇 / 后宫 / 征战 / 太医院 / 月度考核）
4. 把 IPA、构建日志与截图上传为 Bitrise Artifact

最近一次云端构建的产物保存在本地 `build-out/`（已加入 `.gitignore`）：

- `ZhenDeKPI-unsigned.ipa`：未签名设备包（arm64，iPhone / iPad 通用，iOS 16.0+），自签名后即可安装
- `sim_*.png`：模拟器实机截图
- `build.log`：完整 xcodebuild 日志

> 模拟器冒烟测试用的启动参数（仅 `#if DEBUG` 生效）：`-autostart`、`-autoevent`、`-autopick`、`-autoassess`、`-autowalk`、`-autotravel`、`-autoharem`、`-autowar`、`-autohealth`，可让 App 启动后自动切到对应界面。

## 操作说明

- 左下角描金摇杆控制皇帝四方向走动；走到大臣身边自动触发奏折，头顶「奏」字消失表示该大人本月词穷
- 每个选项选完会显示批阅结果与 KPI 增减，点「继续理政」继续
- 每批一件奏折计一日，满 12 日弹出月度考核；KPI 任何一项归零立刻进入结局
- 右上角「退朝」可回主菜单（不保存进度）；右上三个圆形按钮分别打开后宫、征战、太医院

## 修改与扩展

- **事件文案 / 数值**：`ZhenDeKPI/Models/EventLibrary.swift`。每位大人的数组里增删 `CourtEvent` 即可；`fx((.treasury, 8), (.people, -5))` 表示 KPI 变化，`result` 是批阅结果文案
- **地图**：修改 `Tools/make_map.py`（地砖分区 `kind()`、建筑配方 `BUILDING_SPECS`、道具 `PROPS`、树木 `TREES`、NPC 站位 `NPCS`，碰撞框自动生成并校验站位），然后运行 `python Tools/make_map.py`（需 Pillow）重新生成 `Resources/Art/map_ground.png`、`bld_*.png`、`prop_*.png`、`sign_*.png`、`map_campaign.png` 与 `Game/WorldMapData.swift`
- **角色**：修改 `Tools/make_characters.py` 里的 `CHARS` 配色表后运行 `python Tools/make_characters.py`，重新生成 13 套 `{key}_{down|up|left|right}_{0..3}.png`（32×32，脚底对齐）与 `face_{key}.png`（100×100）
- **配色 / 字体**：`ZhenDeKPI/UI/Theme.swift`；字体注册在 `project.yml` 的 `UIAppFonts`

## 素材与许可

全部素材均为开源 / 可免费商用素材：Guofeng Tea House（ann96619，免费商用许可）、East Asian UI Starter Kit Free（gamecharworkshop，免费商用许可）、Xianxia Pixel Pack 与 Xuanhuan Mood Art（willYEE，CC0 1.0）、三款 Google Fonts OFL 字体。详见 `CREDITS.md`。
