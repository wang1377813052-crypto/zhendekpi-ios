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

/// 全局游戏状态：KPI 数值、每月考核、奏折队列与阶段流转。
final class GameState: ObservableObject {

    static let termDays = 12

    // MARK: - 对界面公开的状态
    @Published var phase: GamePhase = .menu
    @Published var stats = KPIStats()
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

    let input = InputState()
    let daysPerTerm = GameState.termDays

    /// SpriteKit 场景由状态持有，保证切回主菜单再进入时世界仍然保留。
    lazy var scene: GameScene = {
        GameScene(game: self)
    }()

    private var queues: [String: [CourtEvent]] = [:]
    private var npcCooldown: Set<String> = []
    private var toastWorkItem: DispatchWorkItem?
    private var hasSeenTutorial = false

    // MARK: - 开局 / 回主菜单

    func startNewGame() {
        toastWorkItem?.cancel()
        toast = nil
        stats = KPIStats()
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
        input.moveVector = .zero
        scene.prepareForNewGame()
        phase = .menu
    }

    func dismissTutorial() {
        showTutorial = false
    }

    // MARK: - 奏折队列

    private func prepareQueues() {
        var q: [String: [CourtEvent]] = [:]
        for npc in EventLibrary.npcs {
            if let list = EventLibrary.eventsByNPC[npc.id] {
                q[npc.id] = list.shuffled()
            }
        }
        queues = q
        scene.setAllBubbles(visible: true)
    }

    // MARK: - 靠近大臣

    /// 由 GameScene 每帧调用：传入当前触发范围内最近的大人 id（没有则 nil）。
    func updateNearbyNPC(_ id: String?) {
        guard phase == .playing && !showTutorial else {
            if nearbyNPC != nil { nearbyNPC = nil }
            return
        }
        let resolved = id.flatMap { EventLibrary.npc($0) }
        if nearbyNPC?.id != resolved?.id {
            nearbyNPC = resolved
        }
        // 只保留「当前仍在身边」的大人锁定，离开后自动解除，再次靠近可触发下一份奏折。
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
        guard phase == .playing else { return }
        guard var list = queues[npc.id], !list.isEmpty else {
            showToast("\(npc.name)今日无本可奏，去别处转转吧")
            return
        }
        let event = list.removeFirst()
        queues[npc.id] = list
        if list.isEmpty {
            scene.setBubble(npcId: npc.id, visible: false)
        }
        activeEvent = event
        activeNPC = npc
        lastResult = nil
        lastDeltas = []
        input.moveVector = .zero
        scene.setInputEnabled(false)
        phase = .event
    }

    // MARK: - 批阅奏折

    func choose(_ choice: EventChoice) {
        guard phase == .event else { return }
        var deltas: [AppliedDelta] = []
        for effect in choice.effects {
            let before = stats[effect.stat]
            stats[effect.stat] = before + effect.delta
            let actual = stats[effect.stat] - before
            if actual != 0 {
                deltas.append(AppliedDelta(stat: effect.stat, delta: actual))
            }
        }
        lastDeltas = deltas
        lastResult = choice.result
        day += 1
        phase = .eventResult
    }

    func continueAfterResult() {
        guard phase == .eventResult else { return }
        activeEvent = nil
        lastResult = nil
        activeNPC = nil

        if let deadStat = KPIStat.allCases.first(where: { stats[$0] <= 0 }) {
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

    // MARK: - 月度考核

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
            weakness: worst
        )
    }

    func proceedToNextMonth() {
        guard let finished = assessment else { return }
        monthlyGrades.append(finished.grade)
        assessment = nil
        month += 1
        day = 0
        npcCooldown = []
        prepareQueues()
        scene.setInputEnabled(true)
        phase = .playing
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
        activeEvent = list[index]
        activeNPC = npc
        lastResult = nil
        lastDeltas = []
        input.moveVector = .zero
        scene.setInputEnabled(false)
        phase = .event
    }

    /// 仅供云端模拟器冒烟测试使用：把本月进度推到最后一折，用于验证月度考核界面。
    func debugPrepareAssessment() {
        guard phase == .playing else { return }
        day = GameState.termDays - 1
        stats = KPIStats(treasury: 78, people: 66, prestige: 82, health: 58)
        guard let npc = EventLibrary.npc("nong"),
              let event = EventLibrary.eventsByNPC["nong"]?.first else { return }
        activeEvent = event
        activeNPC = npc
        lastResult = nil
        lastDeltas = []
        input.moveVector = .zero
        scene.setInputEnabled(false)
        phase = .event
    }
    #endif
}
