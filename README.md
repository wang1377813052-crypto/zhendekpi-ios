# 朕的KPI（ZhenDeKPI）

古风俯视角探索 + 奏折决策 + 征战 / 后宫 / 健康 / 巡游系统的 iPhone / iPad 原生小游戏 v2.0（SwiftUI + SpriteKit，通用设备）。

> 拖动摇杆巡视 96×64 的皇城与郊野：在宫内走近大人会被拦驾启奏；走出南门巡游会随机触发十四种奇遇；兵部可北上征讨北狄、南下平定南诏、东进剿灭海寇；后宫可与妃嫔互动、侍寝得子并培养皇嗣；太医院掌管龙体与精力——精力见底会积劳成乏，奏折效果打七折。每批一件奏折耗一日，满 12 日进行「吏部月度 KPI 考核」，国库 / 民心 / 威望 / 龙体 / 兵力任何一项归零即触发退位结局。

## 当前内容

- 96×64 格古风大地图：金銮殿、太医院、后宫西苑（三位妃嫔+掌事姑姑）、御花园、观星台、街市（钱庄/药铺/布庄+摊位货车）、校场（军帐/灶炉/旗架）、南门官道、郊野驿站与渡口海船
- 12 位可交互人物（6 位奏折大人 + 太医令/掌事姑姑/三位妃嫔/老驿丞），头顶「奏/医/宫/妃/驿」气泡；皇帝四方向行走、影子、碰撞、相机自适应
- 征战系统：天下舆图（势力州点随战果变色）、北狄/南诏/海寇军力与州数、出征（兵力/粮草滑杆）、战报结算与灭国、招兵犒赏；疆域扩大提升月度岁入
- 巡游系统：郊野行走自动触发 14 种随机奇遇（山贼/灾民/郎中/古寺/细作/商队/绣娘/遇虎…）
- 后宫系统：妃嫔圣眷（聊天/赏赐/侍寝）、怀孕 3 月产子（随机命名皇子/公主）、皇嗣学识/武艺/仁德培养，子嗣数量计入月度考核
- 健康系统：精力（批折 -6 / 侍寝 -12 / 征战 -15 / 巡游 -3）与病症（积劳成乏·奏折七折 / 风寒·八折），太医诊治、静养半日、参汤进补
- 月度 KPI 考核（五项指标 S~D + 吏部评语 + 疆域/子嗣/兵力栏）与五种归零结局
- 水墨山水开始页、宣纸纹理面板、朱红印章 UI、新 App 图标

## 目录结构

```
ZhenDeKPI/
├── project.yml                     # XcodeGen 工程描述（仓库不含 .xcodeproj）
├── README.md
├── CREDITS.md                      # 素材来源与许可
├── LICENSES/NinjaAdventure-CC0.txt # CC0 许可全文
├── Tools/
│   ├── make_map.py                 # 地图生成脚本（地面 PNG + WorldMapData.swift + 预览图）
│   ├── map_preview.png             # 地图合成预览（含碰撞框与站位）
│   └── source_tiles/               # 地图用到的原始图块集
└── ZhenDeKPI/
    ├── App/ZhenDeKPIApp.swift      # @main 入口
    ├── Models/
    │   ├── GameModels.swift        # KPI、事件、评级、结局等数据模型
    │   ├── EventLibrary.swift      # 六位大人 + 18 份奏折文案与数值
    │   └── GameState.swift         # 全局状态与阶段流转
    ├── Game/
    │   ├── WorldMapData.swift      # 自动生成的地图数据（物件、碰撞框、站位、舆图州点）
    │   └── GameScene.swift         # SpriteKit 场景：角色、NPC、碰撞、相机、巡游触发
    ├── UI/
    │   ├── Theme.swift             # 配色、字体、宣纸卡片、印章、面板抬头
    │   ├── RootView.swift          # 根视图（菜单 ↔ 游戏）
    │   ├── StartView.swift         # 水墨山水开始页
    │   ├── GameScreen.swift        # 主界面 HUD（五维 KPI+精力）、摇杆、弹层调度
    │   ├── JoystickView.swift      # 虚拟摇杆
    │   ├── EventDialogView.swift   # 奏折 / 巡游奇遇弹窗
    │   ├── HaremView.swift         # 后宫面板（妃嫔互动、子嗣培养）
    │   ├── WarView.swift           # 征战面板（舆图、出征、战报）
    │   ├── HealthView.swift        # 太医院面板（诊治、静养、进补）
    │   ├── AssessmentView.swift    # 月度考核报告 + 退位结局
    │   └── RulesCardView.swift     # 玩法说明 / 教学卡
    └── Resources/
        ├── Assets.xcassets/        # AppIcon、AccentColor
        └── Art/                    # 裁切好的像素素材（角色帧、建筑、树木、地面图）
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
3. 编译模拟器 Debug 包，在 iPhone 16 Pro 模拟器里自动跑冒烟测试并截图（开始页 → 进入游戏 → 自动走路到铁柱身边触发奏折 → 批阅结果与 KPI 增减 → 月度考核报告）
4. 把 IPA、构建日志与截图上传为 Bitrise Artifact

最近一次云端构建的产物保存在本地 `build-out/`（已加入 `.gitignore`）：

- `ZhenDeKPI-unsigned.ipa`：未签名设备包（arm64，iPhone/iPad 通用，iOS 16.0+），自签名后即可安装
- `sim_1_start.png` ~ `sim_6_walk.png`：模拟器实机截图
- `build.log`：完整 xcodebuild 日志

> 模拟器冒烟测试用的启动参数（仅 `#if DEBUG` 生效）：`-autostart`、`-autoevent`、`-autopick`、`-autoassess`、`-autowalk`，可让 App 启动后自动切到对应界面。

## 操作说明

- 左下角摇杆控制皇帝四方向走动；走到大臣身边（约一格内）自动触发奏折，头顶「奏」字消失表示该大人本月词穷
- 每个选项选完会显示批阅结果与 KPI 增减，点「继续理政」继续
- 每批一件奏折计一日，满 12 日弹出月度考核；KPI 任意一项归零立刻进入结局
- 右上角「退朝」可回主菜单（不保存进度）

## 修改与扩展

- **事件文案 / 数值**：`ZhenDeKPI/Models/EventLibrary.swift`。每位大人的数组里增删 `CourtEvent` 即可；`fx((.treasury, 8), (.people, -5))` 表示 KPI 变化，`result` 是批阅结果文案
- **地图**：修改 `Tools/make_map.py`（物件坐标、NPC 站位、草地/土路分区、树木、碰撞框会自动生成），然后运行 `python Tools/make_map.py`（需安装 Pillow）重新生成 `Resources/Art/map_ground.png` 与 `Game/WorldMapData.swift`
- **换角色**：替换 `Resources/Art/{key}_{down|up|left|right}_{0..3}.png`（16×16，四方向各四帧，脚底对齐）即可；现有 key：`player`、`taifu`、`hubu`、`nong`、`guoshi`、`gongzhu`、`wujiang`，头像为 `face_{key}.png`
- **配色 / 字体**：`ZhenDeKPI/UI/Theme.swift`

## 素材与许可

全部美术素材来自开放素材库 **Ninja Adventure Asset Pack**（作者 Pixel-Boy 与 AAA，CC0 1.0 公有领域，可商用、无需署名）。本工程仅做了裁切、拼图与地图预渲染，详见 `CREDITS.md` 与 `LICENSES/NinjaAdventure-CC0.txt`。
