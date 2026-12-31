import SwiftUI

// MARK: - KPI 指标

enum KPIStat: String, CaseIterable, Identifiable {
    case treasury, people, prestige, health

    var id: String { rawValue }

    var title: String {
        switch self {
        case .treasury: return "国库"
        case .people: return "民心"
        case .prestige: return "威望"
        case .health: return "龙体"
        }
    }

    var iconName: String {
        switch self {
        case .treasury: return "yensign.circle.fill"
        case .people: return "person.3.fill"
        case .prestige: return "crown.fill"
        case .health: return "heart.fill"
        }
    }

    var tint: Color {
        switch self {
        case .treasury: return Color(red: 0.80, green: 0.58, blue: 0.16)
        case .people: return Color(red: 0.24, green: 0.56, blue: 0.34)
        case .prestige: return Color(red: 0.72, green: 0.24, blue: 0.18)
        case .health: return Color(red: 0.82, green: 0.36, blue: 0.42)
        }
    }

    var motto: String {
        switch self {
        case .treasury: return "内库有银，心里不慌"
        case .people: return "水能载舟，也能吐槽"
        case .prestige: return "说话得有人听"
        case .health: return "身体是治国的本钱"
        }
    }
}

struct KPIStats: Equatable {
    var treasury: Int = 60
    var people: Int = 60
    var prestige: Int = 60
    var health: Int = 60

    subscript(stat: KPIStat) -> Int {
        get {
            switch stat {
            case .treasury: return treasury
            case .people: return people
            case .prestige: return prestige
            case .health: return health
            }
        }
        set {
            let clamped = min(max(newValue, 0), 100)
            switch stat {
            case .treasury: treasury = clamped
            case .people: people = clamped
            case .prestige: prestige = clamped
            case .health: health = clamped
            }
        }
    }

    var average: Double {
        Double(treasury + people + prestige + health) / 4.0
    }
}

// MARK: - 奏折事件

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
    let npcId: String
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
        }
    }
}
