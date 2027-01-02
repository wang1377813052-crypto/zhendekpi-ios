import SwiftUI
import Combine
import CoreGraphics

/// 摇杆输入：由 SwiftUI 摇杆直接写入，SpriteKit 每帧读取，避免 60Hz 刷新 SwiftUI。
final class InputState {
    var moveVector: CGVector = .zero
}

enum GamePhase: Equatable {
    case menu
    case playing
    case event
    case eventResult
    case assessment
    case gameOver
}

/// 皇子培养方向
enum ChildAspect {
    case learning, valor, virtue
}

/// 全局游戏状态：KPI、精力健康、后宫、征战、巡游与阶段流转。
final class GameState: ObservableObject {

    static let termDays = 12

    // MARK: - 对界面公开的状态
    @Published var phase: GamePhase = .menu
    @Published var stats = KPIStats()
    @Published var stamina = 80
    @Published var ailment: HealthState = .healthy
    @Published var month = 1
    @Published var day = 0
    @Published var activeEvent: CourtEvent?
    @Published var activeNPC: NPCDefinition?
    @Published var lastResult: String?
    @Published var lastDeltas: [AppliedDelta] = []
    @Published var assessment: Assessment?
    @Published var gameOver: GameOverInfo?
    @Published var nearbyNPC: NPCDefinition?
    @Published var toast: String?
    @Published var showTutorial = false
    @Published var monthlyGrades: [KPIGrade] = []

    @Published var harem: [Consort] = EventLibrary.initialConsorts
    @Published var children: [PrinceChild] = []
    @Published var enemies: [EnemyPower] = EventLibrary.initialEnemies
    @Published var ownedStates = 9
    @Published var conqueredCounts: [String: Int] = [:]
    @Published var activePanel: PanelKind?
    @Published var lastBattle: BattleReport?
    @Published var locationName = "南门"

    let input = InputState()
    let daysPerTerm = GameState.termDays

    /// SpriteKit 场景由状态持有，保证切回主菜单再进入时世界仍然保留。
    lazy var scene: GameScene = {
        GameScene(game: self)
    }()

    private var queues: [String: [CourtEvent]] = [:]
    private var travelQueue: [CourtEvent] = []
    private var npcCooldown: Set<String> = []
    private var toastWorkItem: DispatchWorkItem?
    private var hasSeenTutorial = false
    private var usedPrinceNames: Set<String> = []
    private var usedPrincessNames: Set<String> = []
    private var travelMeters: CGFloat = 0

    // MARK: - 开局 / 回主菜单

    func startNewGame() {
        toastWorkItem?.cancel()
        toast = nil
        stats = KPIStats()
        stamina = 80
        ailment = .healthy
        month = 1
        day = 0
        monthlyGrades = []
        activeEvent = nil
        activeNPC = nil
        lastResult = nil
        lastDeltas = []
        assessment = nil
        gameOver = nil
        nearbyNPC = nil
        npcCooldown = []
        harem = EventLibrary.initialConsorts
        children = []
        enemies = EventLibrary.initialEnemies
        ownedStates = 9
        conqueredCounts = [:]
        activePanel = nil
        lastBattle = nil
        locationName = "南门"
        usedPrinceNames = []
        usedPrincessNames = []
        travelMeters = 0
        prepareQueues()
        input.moveVector = .zero
        scene.prepareForNewGame()
        scene.setInputEnabled(true)
        phase = .playing
        showTutorial = !hasSeenTutorial
        hasSeenTutorial = true
    }

    func backToMenu() {
        toastWorkItem?.cancel()
        toast = nil
        activeEvent = nil
        activeNPC = nil
        lastResult = nil
        lastDeltas = []
        assessment = nil
        gameOver = nil
        nearbyNPC = nil
        showTutorial = false
        activePanel = nil
        lastBattle = nil
        input.moveVector = .zero
        scene.prepareForNewGame()
        phase = .menu
    }

    func dismissTutorial() {
        showTutorial = false
    }

    // MARK: - 事件队列

    private func prepareQueues() {
        var q: [String: [CourtEvent]] = [:]
        for npc in EventLibrary.npcs where npc.panel == nil {
            if let list = EventLibrary.eventsByNPC[npc.id] {
                q[npc.id] = list.shuffled()
            }
        }
        queues = q
        travelQueue = EventLibrary.travelEvents.shuffled()
        scene.setAllBubbles(visible: true)
    }

    // MARK: - 靠近大臣

    /// 由 GameScene 每帧调用：传入当前触发范围内最近的大人 id（没有则 nil）。
    func updateNearbyNPC(_ id: String?) {
        guard phase == .playing && !showTutorial && activePanel == nil else {
            if nearbyNPC != nil { nearbyNPC = nil }
            return
        }
        let resolved = id.flatMap { EventLibrary.npc($0) }
        if nearbyNPC?.id != resolved?.id {
            nearbyNPC = resolved
        }
        if !npcCooldown.isEmpty {
            if let nearId = resolved?.id {
                if npcCooldown.contains(where: { $0 != nearId }) {
                    npcCooldown = npcCooldown.filter { $0 == nearId }
                }
            } else {
                npcCooldown.removeAll()
            }
        }
        if let npc = resolved, !npcCooldown.contains(npc.id) {
            npcCooldown.insert(npc.id)
            triggerEncounter(npc)
        }
    }

    private func triggerEncounter(_ npc: NPCDefinition) {
        guard phase == .playing, activePanel == nil else { return }
        if let panel = npc.panel {
            openPanel(panel)
            return
        }
        guard var list = queues[npc.id], !list.isEmpty else {
            showToast("\(npc.name)今日无本可奏，去别处转转吧")
            return
        }
        let event = list.removeFirst()
        queues[npc.id] = list
        if list.isEmpty {
            scene.setBubble(npcId: npc.id, visible: false)
        }
        beginEvent(event, npc: npc)
    }

    private func beginEvent(_ event: CourtEvent, npc: NPCDefinition?) {
        activeEvent = event
        activeNPC = npc
        lastResult = nil
        lastDeltas = []
        input.moveVector = .zero
        scene.setInputEnabled(false)
        phase = .event
    }

    // MARK: - 巡游奇遇

    /// 由 GameScene 在郊野行走时调用。
    func updateTravelProgress(_ distance: CGFloat, x: CGFloat, y: CGFloat) {
        guard phase == .playing, activePanel == nil, !showTutorial, activeEvent == nil else { return }
        guard WorldMapData.wilderness.contains(CGPoint(x: x, y: y)) else { return }
        travelMeters += distance
        if travelMeters >= 55 {
            travelMeters = 0
            var chance = 65
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-autotravel") {
                chance = 100
            }
            #endif
            if Int.random(in: 0..<100) < chance {
                triggerTravelEvent()
            }
        }
    }

    private func triggerTravelEvent() {
        if travelQueue.isEmpty {
            travelQueue = EventLibrary.travelEvents.shuffled()
        }
        guard !travelQueue.isEmpty else { return }
        let event = travelQueue.removeFirst()
        stamina = max(0, stamina - 3)
        updateAilmentAfterSpend()
        beginEvent(event, npc: nil)
    }

    // MARK: - 位置

    func updateLocation(x: CGFloat, y: CGFloat) {
        let p = CGPoint(x: x, y: y)
        let name = WorldMapData.zones.first { $0.rect.contains(p) }?.name ?? "皇城"
        if locationName != name {
            locationName = name
        }
    }

    // MARK: - 批阅奏折

    var effectScale: Double {
        switch ailment {
        case .cold: return 0.8
        case .tired: return 0.65
        case .healthy: return 1.0
        }
    }

    @discardableResult
    private func applyStatEffect(_ stat: KPIStat, _ delta: Int) -> Int {
        guard delta != 0 else { return 0 }
        var scaled = Int((Double(delta) * effectScale).rounded())
        if scaled == 0 { scaled = delta > 0 ? 1 : -1 }
        let before = stats[stat]
        stats[stat] = before + scaled
        return stats[stat] - before
    }

    func choose(_ choice: EventChoice) {
        guard phase == .event else { return }
        var deltas: [AppliedDelta] = []
        for effect in choice.effects {
            let actual = applyStatEffect(effect.stat, effect.delta)
            if actual != 0 {
                deltas.append(AppliedDelta(stat: effect.stat, delta: actual))
            }
        }
        lastDeltas = deltas
        lastResult = choice.result
        stamina = max(0, stamina - 6)
        updateAilmentAfterSpend()
        day += 1
        phase = .eventResult
    }

    func continueAfterResult() {
        guard phase == .eventResult else { return }
        activeEvent = nil
        lastResult = nil
        activeNPC = nil

        if let deadStat = KPIStat.allCases.first(where: { $0 != .troops && stats[$0] <= 0 }) {
            gameOver = GameOverInfo.make(for: deadStat)
            phase = .gameOver
            return
        }
        if day >= daysPerTerm {
            assessment = makeAssessment()
            phase = .assessment
            return
        }
        phase = .playing
        scene.setInputEnabled(true)
    }

    private func consumeDayQuiet() {
        day += 1
        guard day >= daysPerTerm else { return }
        if let deadStat = KPIStat.allCases.first(where: { $0 != .troops && stats[$0] <= 0 }) {
            gameOver = GameOverInfo.make(for: deadStat)
            phase = .gameOver
            return
        }
        assessment = makeAssessment()
        phase = .assessment
    }

    // MARK: - 月度考核与结算

    private func makeAssessment() -> Assessment {
        let avg = stats.average
        let grade = KPIGrade(average: avg)
        let best = KPIStat.allCases.max { stats[$0] < stats[$1] } ?? .treasury
        let worst = KPIStat.allCases.min { stats[$0] < stats[$1] } ?? .treasury
        return Assessment(
            month: month,
            grade: grade,
            average: avg,
            stats: stats,
            highlight: best,
            weakness: worst,
            ownedStates: ownedStates,
            childrenCount: children.count
        )
    }

    func proceedToNextMonth() {
        guard let finished = assessment else { return }
        monthlyGrades.append(finished.grade)
        assessment = nil
        month += 1
        day = 0

        // 精力与病症
        stamina = min(100, stamina + 35)
        if ailment == .cold {
            if Int.random(in: 0..<100) < 55 {
                ailment = .healthy
                showToast("太医的药起效了，风寒痊愈")
            }
        } else if ailment == .tired && stamina >= 50 {
            ailment = .healthy
        }
        if ailment == .healthy && Int.random(in: 0..<100) < 18 {
            ailment = .cold
            showToast("天凉了，陛下偶感风寒")
        }

        // 疆域岁入
        let extra = max(0, ownedStates - 9)
        stats[.treasury] = stats[.treasury] + 2 + extra
        if extra > 0 {
            showToast("新拓疆土岁入增加，国库 +\(2 + extra)")
        }

        // 敌国动向
        for i in enemies.indices where !enemies[i].defeated {
            enemies[i].strength = min(95, enemies[i].strength + Int.random(in: 1...4))
        }

        // 后宫结算：恩宠、孕期、添丁
        for i in harem.indices {
            harem[i].favor = max(5, harem[i].favor - Int.random(in: 1...4))
            if var monthsLeft = harem[i].pregnantMonths {
                monthsLeft -= 1
                if monthsLeft <= 0 {
                    harem[i].pregnantMonths = nil
                    let child = makeChild(mother: harem[i])
                    children.insert(child, at: 0)
                    showToast("\(harem[i].title)\(harem[i].name)诞下\(child.gender.rawValue)「\(child.name)」，宫中添丁！")
                } else {
                    harem[i].pregnantMonths = monthsLeft
                }
            }
        }
        for i in children.indices {
            children[i].ageMonths += 1
            children[i].trainedThisMonth = false
        }

        npcCooldown = []
        prepareQueues()
        scene.setInputEnabled(true)
        phase = .playing
    }

    private func makeChild(mother: Consort) -> PrinceChild {
        let isPrince = Bool.random()
        var name = ""
        if isPrince {
            let pool = EventLibrary.princeNames.filter { !usedPrinceNames.contains($0) }
            name = pool.randomElement() ?? ("承" + String(children.count + 1))
            usedPrinceNames.insert(name)
        } else {
            let pool = EventLibrary.princessNames.filter { !usedPrincessNames.contains($0) }
            name = pool.randomElement() ?? ("乐" + String(children.count + 1))
            usedPrincessNames.insert(name)
        }
        let base = 35 + mother.favor / 4
        return PrinceChild(
            id: UUID().uuidString,
            name: name,
            gender: isPrince ? .prince : .princess,
            motherId: mother.id,
            ageMonths: 0,
            learning: min(70, base + Int.random(in: 0...12)),
            valor: min(70, base + Int.random(in: 0...12)),
            virtue: min(70, base + Int.random(in: 0...12)),
            talent: Int.random(in: 55...92)
        )
    }

    // MARK: - 后宫

    private func bumpFavor(_ id: String, _ delta: Int) {
        if let i = harem.firstIndex(where: { $0.id == id }) {
            harem[i].favor = min(max(harem[i].favor + delta, 0), 100)
        }
    }

    private func updateAilmentAfterSpend() {
        if stamina <= 10 && ailment == .healthy {
            ailment = .tired
            showToast("陛下略显疲惫，注意休息")
        }
    }

    func chatWithConsort(_ id: String) {
        guard let i = harem.firstIndex(where: { $0.id == id }) else { return }
        guard stamina >= 4 else {
            showToast("陛下乏了，改日再聊")
            return
        }
        stamina -= 4
        bumpFavor(id, 4)
        updateAilmentAfterSpend()
        showToast("\(harem[i].name)陪陛下说了半个时辰的话，芳心甚悦")
    }

    func giftConsort(_ id: String) {
        guard let i = harem.firstIndex(where: { $0.id == id }) else { return }
        guard stamina >= 2, stats.treasury >= 4 else {
            showToast("国库或圣体不允许，赏赐改日吧")
            return
        }
        stamina -= 2
        stats[.treasury] -= 4
        bumpFavor(id, 8)
        updateAilmentAfterSpend()
        showToast("\(harem[i].name)收到赏赐，笑靥如花")
    }

    func summonConsort(_ id: String) {
        guard let i = harem.firstIndex(where: { $0.id == id }) else { return }
        if harem[i].pregnantMonths != nil {
            showToast("\(harem[i].name)已有喜，太医令不许惊扰")
            return
        }
        guard stamina >= 12 else {
            showToast("龙体乏了，今夜还是早些安置")
            return
        }
        stamina -= 12
        bumpFavor(id, 10)
        updateAilmentAfterSpend()
        if Int.random(in: 0..<100) < 35 {
            harem[i].pregnantMonths = 3
            showToast("喜脉！\(harem[i].name)有喜了，太医院上下忙作一团")
        } else {
            showToast("一夜温言软语，\(harem[i].name)圣眷更浓")
        }
    }

    func trainChild(_ childId: String, aspect: ChildAspect) {
        guard let idx = children.firstIndex(where: { $0.id == childId }) else { return }
        if children[idx].trainedThisMonth {
            showToast("本月已教导过\(children[idx].name)，不可拔苗助长")
            return
        }
        guard stamina >= 5 else {
            showToast("陛下乏了，明日再来教导")
            return
        }
        stamina -= 5
        children[idx].trainedThisMonth = true
        let gain = Int.random(in: 2...4) + (children[idx].talent >= 80 ? 1 : 0)
        switch aspect {
        case .learning:
            children[idx].learning = min(100, children[idx].learning + gain)
            showToast("\(children[idx].name)开蒙读书，学识 +\(gain)")
        case .valor:
            children[idx].valor = min(100, children[idx].valor + gain)
            showToast("\(children[idx].name)校场习武，武艺 +\(gain)")
        case .virtue:
            children[idx].virtue = min(100, children[idx].virtue + gain)
            showToast("\(children[idx].name)随太傅育德，仁德 +\(gain)")
        }
    }

    // MARK: - 征战

    func launchCampaign(enemyId: String, troopsCommitted: Int, supply: Int) {
        guard phase == .playing, activePanel != nil else { return }
        guard let idx = enemies.firstIndex(where: { $0.id == enemyId }), !enemies[idx].defeated else { return }
        guard troopsCommitted >= 10 else {
            showToast("至少派十个营，不然是去踏青吗")
            return
        }
        guard stats.troops >= troopsCommitted else {
            showToast("兵力不足，先募兵再战")
            return
        }
        guard stamina >= 15 else {
            showToast("陛下乏了，御驾亲征太伤身")
            return
        }
        guard stats.treasury >= supply else {
            showToast("粮草银两不足")
            return
        }
        stamina -= 15
        stats[.treasury] -= supply
        stats[.troops] -= troopsCommitted
        updateAilmentAfterSpend()

        var lines: [String] = []
        lines.append("我军 \(troopsCommitted) 营将士、粮草 \(supply) 万石，出征\(enemies[idx].name)。")
        let ourPower = Double(troopsCommitted) + Double(supply) * 0.8
            + Double(Int.random(in: 0...12)) + (stamina >= 60 ? 5 : 0)
        let theirPower = Double(enemies[idx].strength) + Double(Int.random(in: 0...10))
        let win = ourPower >= theirPower

        if win {
            let casualty = max(1, troopsCommitted * Int.random(in: 2...3) / 10)
            stats[.troops] += troopsCommitted - casualty
            ownedStates += 1
            enemies[idx].states = max(0, enemies[idx].states - 1)
            enemies[idx].strength = max(8, enemies[idx].strength - 6 - supply / 4)
            let loot = 8 + supply / 2 + Int.random(in: 0...5)
            stats[.treasury] = min(100, stats[.treasury] + loot)
            stats[.prestige] += 7
            stats[.people] += 2
            conqueredCounts[enemyId, default: 0] += 1
            lines.append("两军交锋，我军大胜！斩敌先锋，缴获辎重 \(loot) 万两。")
            lines.append("我军伤亡 \(casualty) 营，\(enemies[idx].name)痛失一州之地。")
            if enemies[idx].states <= 0 {
                enemies[idx].defeated = true
                stats[.prestige] += 10
                stats[.people] += 6
                stats[.treasury] = min(100, stats[.treasury] + 25)
                lines.append("\(enemies[idx].name)举国而降——舆图上从此少了一个名字！")
            }
        } else {
            let lost = troopsCommitted * Int.random(in: 4...6) / 10
            stats[.troops] += troopsCommitted - lost
            stats[.people] -= 4
            stats[.prestige] -= 5
            stats[.treasury] = max(0, stats[.treasury] - 3)
            enemies[idx].strength = min(95, enemies[idx].strength + 2)
            lines.append("战事不利，我军折损 \(lost) 营，无奈退兵。")
            lines.append("朝野震动。下一战，得把粮草和兵马备得更足些。")
        }
        lastBattle = BattleReport(enemyName: enemies[idx].name, win: win, lines: lines)
        showToast(win ? "大捷！\(enemies[idx].name)败退" : "出征失利，全军休整")
        consumeDayQuiet()
    }

    func recruitTroops() {
        guard phase == .playing, activePanel != nil else { return }
        guard stats.treasury >= 8 else {
            showToast("募兵要八万两，国库先补补")
            return
        }
        stats[.treasury] -= 8
        stats[.troops] = min(100, stats[.troops] + 10)
        showToast("募兵令下，校场营帐又满了三分")
    }

    func rewardTroops() {
        guard phase == .playing, activePanel != nil else { return }
        guard stats.treasury >= 6 else {
            showToast("犒赏要六万两，国库吃不消")
            return
        }
        stats[.treasury] -= 6
        stats[.troops] = min(100, stats[.troops] + 5)
        stats[.prestige] += 1
        showToast("牛酒犒赏三军，将士用命")
    }

    // MARK: - 太医院 / 健康

    func treatByPhysician() {
        guard phase == .playing, activePanel != nil else { return }
        guard stats.treasury >= 3 else {
            showToast("诊金三万两，国库先垫垫")
            return
        }
        stats[.treasury] -= 3
        stamina = min(100, stamina + 25)
        if ailment != .healthy {
            ailment = .healthy
            showToast("太医令三针下去，龙体大安")
        } else {
            showToast("太医令细细把脉：「陛下万事俱备，只缺睡觉。」")
        }
    }

    func restHalfDay() {
        guard phase == .playing, activePanel != nil else { return }
        guard day < daysPerTerm else {
            showToast("本月政务已满，先看考核吧")
            return
        }
        stamina = min(100, stamina + 35)
        if ailment == .tired {
            ailment = .healthy
        }
        showToast("静养半日，精神恢复了不少")
        consumeDayQuiet()
    }

    func nourishingMeal() {
        guard phase == .playing, activePanel != nil else { return }
        guard stats.treasury >= 2 else {
            showToast("汤膳要两万两……御膳房看着国库的脸色")
            return
        }
        stats[.treasury] -= 2
        stamina = min(100, stamina + 15)
        stats[.health] = min(100, stats[.health] + 2)
        showToast("参汤入喉，通体舒畅")
    }

    // MARK: - 面板

    func openPanel(_ kind: PanelKind) {
        guard phase == .playing, activePanel == nil, activeEvent == nil else { return }
        activePanel = kind
        input.moveVector = .zero
        scene.setInputEnabled(false)
    }

    func closePanel() {
        activePanel = nil
        if phase == .playing {
            scene.setInputEnabled(true)
        }
    }

    // MARK: - 提示条

    private func showToast(_ text: String) {
        toastWorkItem?.cancel()
        toast = text
        let item = DispatchWorkItem { [weak self] in
            self?.toast = nil
        }
        toastWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2, execute: item)
    }

    #if DEBUG
    /// 仅供云端模拟器冒烟测试使用：直接弹出指定奏折，不消耗队列。
    func debugPresentEvent(npcId: String, index: Int) {
        guard phase == .playing,
              let npc = EventLibrary.npc(npcId),
              let list = EventLibrary.eventsByNPC[npcId],
              index < list.count else { return }
        beginEvent(list[index], npc: npc)
    }

    /// 仅供云端模拟器冒烟测试使用：把本月进度推到最后一折，用于验证月度考核界面。
    func debugPrepareAssessment() {
        guard phase == .playing else { return }
        day = GameState.termDays - 1
        stats = KPIStats(treasury: 78, people: 66, prestige: 82, health: 58, troops: 70)
        guard let npc = EventLibrary.npc("nong"),
              let event = EventLibrary.eventsByNPC["nong"]?.first else { return }
        beginEvent(event, npc: npc)
    }

    /// 仅供云端模拟器冒烟测试使用：打开指定面板。
    func debugOpenPanel(_ kind: PanelKind) {
        if phase == .menu {
            startNewGame()
            dismissTutorial()
        }
        activePanel = kind
        scene.setInputEnabled(false)
    }
    #endif
}
