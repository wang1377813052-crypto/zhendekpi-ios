import SwiftUI

// MARK: - KPI 指标

enum KPIStat: String, CaseIterable, Identifiable {
    case treasury, people, prestige, health, troops

    var id: String { rawValue }

    var title: String {
        switch self {
        case .treasury: return "国库"
        case .people: return "民心"
        case .prestige: return "威望"
        case .health: return "龙体"
        case .troops: return "兵力"
        }
    }

    var iconName: String {
        switch self {
        case .treasury: return "yensign.circle.fill"
        case .people: return "person.3.fill"
        case .prestige: return "crown.fill"
        case .health: return "heart.fill"
        case .troops: return "shield.fill"
        }
    }

    /// 国风手绘图标（East Asian UI Starter Kit）
    var iconAsset: String {
        switch self {
        case .treasury: return "ui_icon_chest"
        case .people: return "ui_icon_home"
        case .prestige: return "ui_icon_star"
        case .health: return "ui_icon_heart"
        case .troops: return "ui_icon_battle"
        }
    }

    var tint: Color {
        switch self {
        case .treasury: return Color(red: 0.80, green: 0.58, blue: 0.16)
        case .people: return Color(red: 0.24, green: 0.55, blue: 0.40)
        case .prestige: return Color(red: 0.72, green: 0.24, blue: 0.18)
        case .health: return Color(red: 0.82, green: 0.36, blue: 0.42)
        case .troops: return Color(red: 0.30, green: 0.42, blue: 0.64)
        }
    }

    var motto: String {
        switch self {
        case .treasury: return "内库有银，心里不慌"
        case .people: return "水能载舟，也能吐槽"
        case .prestige: return "说话得有人听"
        case .health: return "身体是治国的本钱"
        case .troops: return "枪杆子里面出政权"
        }
    }
}

struct KPIStats: Equatable {
    var treasury: Int = 60
    var people: Int = 60
    var prestige: Int = 60
    var health: Int = 60
    var troops: Int = 55

    subscript(stat: KPIStat) -> Int {
        get {
            switch stat {
            case .treasury: return treasury
            case .people: return people
            case .prestige: return prestige
            case .health: return health
            case .troops: return troops
            }
        }
        set {
            let clamped = min(max(newValue, 0), 100)
            switch stat {
            case .treasury: treasury = clamped
            case .people: people = clamped
            case .prestige: prestige = clamped
            case .health: health = clamped
            case .troops: troops = clamped
            }
        }
    }

    var average: Double {
        Double(treasury + people + prestige + health + troops) / 5.0
    }
}

// MARK: - 奏折 / 巡游事件

struct StatEffect: Identifiable {
    let id = UUID()
    let stat: KPIStat
    let delta: Int
}

struct EventChoice: Identifiable {
    let id = UUID()
    let text: String
    let effects: [StatEffect]
    let result: String
}

struct CourtEvent: Identifiable {
    let id: String
    let npcId: String        // 大人 id 或 "travel"（巡游奇遇）
    let title: String
    let body: String
    let choices: [EventChoice]
}

struct AppliedDelta: Identifiable, Equatable {
    let id = UUID()
    let stat: KPIStat
    let delta: Int
}

// MARK: - 人物设定

struct NPCDefinition: Identifiable {
    let id: String
    let name: String
    let title: String
    let role: String
    let locationName: String
    let intro: String
    let faceName: String
    /// 走近时打开的面板（nil 表示按奏折队列触发事件）
    let panel: PanelKind?
}

// MARK: - 面板

enum PanelKind: String, CaseIterable, Identifiable {
    case harem, war, health

    var id: String { rawValue }

    var title: String {
        switch self {
        case .harem: return "后宫"
        case .war: return "征战"
        case .health: return "太医院"
        }
    }

    var iconName: String {
        switch self {
        case .harem: return "person.2.fill"
        case .war: return "shield.lefthalf.filled"
        case .health: return "cross.case.fill"
        }
    }

    /// 国风手绘图标（East Asian UI Starter Kit）
    var iconAsset: String {
        switch self {
        case .harem: return "ui_icon_bell"
        case .war: return "ui_icon_battle"
        case .health: return "ui_icon_jar"
        }
    }
}

// MARK: - 健康状态

enum HealthState: String, Equatable {
    case healthy
    case tired
    case cold

    var title: String {
        switch self {
        case .healthy: return "圣体康健"
        case .tired: return "积劳成乏"
        case .cold: return "偶感风寒"
        }
    }

    var detail: String {
        switch self {
        case .healthy: return "龙精虎猛，批折子都带风。"
        case .tired: return "精力不济，决断力下降（奏折效果打七折）。多静养，少熬夜。"
        case .cold: return "鼻塞头疼，奏折效果打八折。太医诊治或静养月余可愈。"
        }
    }
}

// MARK: - 后宫

struct Consort: Identifiable, Equatable {
    let id: String
    let name: String
    let title: String
    let spriteKey: String
    let faceName: String
    var favor: Int                 // 0~100
    var pregnantMonths: Int?       // 剩余月数，nil 为未孕

    var favorTitle: String {
        switch favor {
        case 80...: return "圣眷正浓"
        case 60..<80: return "颇得圣心"
        case 40..<60: return "平平淡淡"
        case 20..<40: return "渐被冷落"
        default: return "形同冷宫"
        }
    }
}

enum ChildGender: String, Equatable {
    case prince = "皇子"
    case princess = "公主"
}

struct PrinceChild: Identifiable, Equatable {
    let id: String
    let name: String
    let gender: ChildGender
    let motherId: String
    var ageMonths: Int
    var learning: Int              // 学识
    var valor: Int                 // 武艺
    var virtue: Int                // 仁德
    let talent: Int                // 天资（出生即定）
    var trainedThisMonth: Bool = false

    var ageText: String {
        if ageMonths < 12 { return "\(ageMonths) 个月" }
        let y = ageMonths / 12
        let m = ageMonths % 12
        return m == 0 ? "\(y) 岁" : "\(y) 岁 \(m) 个月"
    }
}

// MARK: - 征战

struct EnemyPower: Identifiable, Equatable {
    let id: String
    let name: String
    let style: String
    var strength: Int              // 军力
    var states: Int                // 州数
    var hostility: Int             // 敌意 0~100
    var defeated: Bool = false

    var statesTitle: String { defeated ? "已灭国" : "剩 \(states) 州" }
}

struct BattleReport: Equatable {
    let enemyName: String
    let win: Bool
    let lines: [String]
}

// MARK: - 评级与结算

enum KPIGrade: String {
    case s = "S"
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"

    init(average: Double) {
        if average >= 88 {
            self = .s
        } else if average >= 76 {
            self = .a
        } else if average >= 64 {
            self = .b
        } else if average >= 52 {
            self = .c
        } else {
            self = .d
        }
    }

    var title: String {
        switch self {
        case .s: return "千古一帝"
        case .a: return "一代明君"
        case .b: return "守成之君"
        case .c: return "中庸之主"
        case .d: return "昏君预备役"
        }
    }

    var comment: String {
        switch self {
        case .s:
            return "吏部、户部、御史台联名上表：陛下本月表现堪称典范，连太后都难得地夸了一句「还算像话」。隔壁邻国的皇帝听说后，连夜派人来取经。"
        case .a:
            return "朝野上下交口称赞：陛下勤政爱民，颇有明君气象。王太傅捻须微笑：「孺子可教，孺子可教啊。」——转头就给你布置了下月的加练。"
        case .b:
            return "不好不坏，稳中有进。吏部评语：「各项指标均在及格线以上，继续保持。」陛下看着评语，总觉得像极了当年太傅批你的课业。"
        case .c:
            return "朝堂上已有窃窃私语。长公主劝你少熬夜，户部尚书劝你少花钱，太医令劝你少生气——你决定先劝他们少说话。"
        case .d:
            return "太后把考核表拍在御案上，痛心疾首：「先帝当年再难，也没考出过这个分数！」宗室里已经有人开始翻族谱，研究哪位王爷更适合坐这把椅子。"
        }
    }

    var color: Color {
        switch self {
        case .s: return Color(red: 0.80, green: 0.58, blue: 0.16)
        case .a: return Color(red: 0.72, green: 0.24, blue: 0.18)
        case .b: return Color(red: 0.24, green: 0.52, blue: 0.34)
        case .c: return Color(red: 0.45, green: 0.40, blue: 0.36)
        case .d: return Color(red: 0.30, green: 0.28, blue: 0.28)
        }
    }
}

struct Assessment: Equatable {
    let month: Int
    let grade: KPIGrade
    let average: Double
    let stats: KPIStats
    let highlight: KPIStat
    let weakness: KPIStat
    let ownedStates: Int
    let childrenCount: Int
}

// MARK: - 失败结局

struct GameOverInfo: Equatable {
    let stat: KPIStat
    let title: String
    let body: String

    static func make(for stat: KPIStat) -> GameOverInfo {
        switch stat {
        case .treasury:
            return GameOverInfo(
                stat: stat,
                title: "国库见底 · 破产退位",
                body: "内库空了，连宫里的蜡烛都点不起了。户部尚书连夜跑路，临走前把算盘端端正正地留在了御案上——算是最后的体面。\n太后把账本拍在你面前：「退位吧，孩子，这个 KPI 你把握不住。」"
            )
        case .people:
            return GameOverInfo(
                stat: stat,
                title: "民心归零 · 被请出宫",
                body: "宫门外挤满了来讨说法的百姓。几位德高望重的老者进了宫，客客气气地把你请上龙椅——然后连人带椅一起抬出了皇城。\n据说路上，他们还塞给你两个热乎的窝头。"
            )
        case .prestige:
            return GameOverInfo(
                stat: stat,
                title: "威望扫地 · 旨意没人听",
                body: "早朝上，你清了清嗓子准备训话，满朝文武却在下面热烈讨论中午吃什么。\n太监宣旨时都忍不住叹气，凑近小声说：「陛下，要不……您先歇歇？」"
            )
        case .health:
            return GameOverInfo(
                stat: stat,
                title: "龙体告急 · 被强制休假",
                body: "太医令诊完脉，开了三十六副苦药，又郑重地递上一份奏折：《关于请陛下长期休养（永久）的请示》。\n太后提笔批了两个字：准奏。"
            )
        case .troops:
            return GameOverInfo(
                stat: stat,
                title: "兵力归零 · 无兵可用",
                body: "校场空了，禁军打散的打散、跑路的跑路。北狄使者送来一封国书：「听闻贵国缺人，孤王愿友情赞助十万铁骑——顺便把皇城也接管了。」"
            )
        }
    }
}
