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
            if game.phase == .menu && args.contains("-autostart") {
                game.startNewGame()
                game.dismissTutorial()
                if args.contains("-autoevent") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak game] in
                        game?.debugPresentEvent(npcId: "hubu", index: 0)
                    }
                }
            }
            #endif
        }
    }
}
