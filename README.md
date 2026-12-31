# 朕的KPI（ZhenDeKPI）

古风俯视角探索 + 奏折决策 + 月度 KPI 考核的 iPhone / iPad 原生小游戏（SwiftUI + SpriteKit，iPhone/iPad 通用）。

> 拖动摇杆在皇城四处走走，走近王公大臣就会被拦驾启奏；每批一件奏折耗一日，满 12 日进行「吏部月度 KPI 考核」，国库 / 民心 / 威望 / 龙体任何一项归零即触发退位结局。

## 当前内容

- 48×40 格古风皇城地图：金銮殿、观星台（寺庙）、集市街（钱庄/药铺/客栈/酒楼）、民居、御花园、南门牌坊
- 1 位可操控皇帝：四方向行走动画、脚下影子、建筑/树木/牌坊/大臣碰撞、相机跟随与按设备自适应缩放、虚拟摇杆
- 6 位可交互大人（王太傅、钱侍郎、赵老农、玄机子、长公主、铁柱），每人 3 份奏折共 18 个事件，随机顺序、选项影响 KPI
- 月度考核报告（S~D 评级、吏部评语、最佳/短板指标）与 4 种 KPI 归零结局
- 宣纸 / 朱红 / 墨色古风 UI、开始页、新帝上岗指南、App 图标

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
    │   ├── WorldMapData.swift      # 自动生成的地图数据（物件、碰撞框、站位）
    │   └── GameScene.swift         # SpriteKit 场景：角色、NPC、碰撞、相机、触发
    ├── UI/
    │   ├── Theme.swift             # 配色、字体、宣纸卡片、按钮样式
    │   ├── RootView.swift          # 根视图（菜单 ↔ 游戏）
    │   ├── StartView.swift         # 开始页
    │   ├── GameScreen.swift        # 主界面 HUD、摇杆、弹层调度
    │   ├── JoystickView.swift      # 虚拟摇杆
    │   ├── EventDialogView.swift   # 奏折弹窗（选项 / 结果）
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
