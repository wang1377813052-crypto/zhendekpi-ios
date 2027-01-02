import SwiftUI

struct RootView: View {
    @StateObject private var game = GameState()

    var body: some View {
        ZStack {
            if game.phase == .menu {
                StartView(game: game)
            } else {
                GameScreen(game: game)
            }
        }
        .preferredColorScheme(.light)
        .onAppear {
            #if DEBUG
            // 仅用于云端模拟器冒烟测试：带启动参数 -autostart / -autoevent 时自动进入游戏
            let args = ProcessInfo.processInfo.arguments
            if game.phase == .menu
                && (args.contains("-autostart")
                    || args.contains("-autotravel")
                    || args.contains("-autoharem")
                    || args.contains("-autowar")
                    || args.contains("-autohealth")) {
                game.startNewGame()
                game.dismissTutorial()
                if args.contains("-autoevent") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak game] in
                        game?.debugPresentEvent(npcId: "hubu", index: 0)
                    }
                }
                if args.contains("-autopick") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { [weak game] in
                        if let event = game?.activeEvent, let choice = event.choices.first {
                            game?.choose(choice)
                        }
                    }
                }
                if args.contains("-autowalk") {
                    // 从南门出生点向右下走，走到禁军统领铁柱身边应由「靠近触发」自动弹出奏折
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak game] in
                        game?.input.moveVector = CGVector(dx: 0.72, dy: -0.72)
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak game] in
                        game?.input.moveVector = .zero
                    }
                }
                if args.contains("-autoassess") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak game] in
                        game?.debugPrepareAssessment()
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.7) { [weak game] in
                        if let event = game?.activeEvent, let choice = event.choices.first {
                            game?.choose(choice)
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) { [weak game] in
                        game?.continueAfterResult()
                    }
                }
                if args.contains("-autoharem") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak game] in
                        game?.debugOpenPanel(.harem)
                    }
                }
                if args.contains("-autowar") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak game] in
                        game?.debugOpenPanel(.war)
                    }
                }
                if args.contains("-autohealth") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak game] in
                        game?.debugOpenPanel(.health)
                    }
                }
                if args.contains("-autotravel") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak game] in
                        game?.input.moveVector = CGVector(dx: 0, dy: -1)
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 9.0) { [weak game] in
                        game?.input.moveVector = .zero
                    }
                }
            }
            #endif
        }
    }
}
