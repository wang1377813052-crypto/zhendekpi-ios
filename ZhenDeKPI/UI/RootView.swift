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
    }
}
