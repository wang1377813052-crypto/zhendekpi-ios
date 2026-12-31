import SwiftUI
import SpriteKit

/// 游戏主界面：SpriteKit 皇城场景 + 顶部 KPI HUD + 摇杆 + 各类弹层。
struct GameScreen: View {
    @ObservedObject var game: GameState
    @State private var showQuitConfirm = false

    var body: some View {
        ZStack {
            SpriteView(scene: game.scene, options: [.ignoresSiblingOrder])
                .ignoresSafeArea()

            topVignette

            hudLayer

            toastLayer

            if game.phase == .playing && !game.showTutorial {
                controlLayer
            }

            overlayLayer
        }
        .animation(.easeOut(duration: 0.22), value: game.phase)
        .animation(.easeOut(duration: 0.2), value: game.showTutorial)
        .confirmationDialog(
            "要退朝回主菜单吗？本月进度不会保留。",
            isPresented: $showQuitConfirm,
            titleVisibility: .visible
        ) {
            Button("退朝", role: .destructive) {
                game.backToMenu()
            }
            Button("继续理政", role: .cancel) { }
        }
    }

    // MARK: - 顶部渐变

    private var topVignette: some View {
        VStack {
            LinearGradient(
                colors: [Color.black.opacity(0.38), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 150)
            Spacer()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - 顶部 HUD

    private var hudLayer: some View {
        VStack(spacing: 8) {
            topBar
            kpiRow
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Palette.crimson)
                Text("第 \(game.month) 月")
                    .font(Fonts.song(15))
                    .foregroundColor(Palette.ink)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(Palette.paper.opacity(0.96)))
            .overlay(Capsule().strokeBorder(Palette.ink.opacity(0.15), lineWidth: 1))

            HStack(spacing: 8) {
                Text("奏折 \(game.day)/\(game.daysPerTerm)")
                    .font(Fonts.sans(12, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(Palette.ink)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Palette.ink.opacity(0.15))
                        Capsule()
                            .fill(Palette.crimson)
                            .frame(
                                width: max(
                                    4,
                                    geo.size.width * CGFloat(min(game.day, game.daysPerTerm)) / CGFloat(game.daysPerTerm)
                                )
                            )
                    }
                }
                .frame(width: 52, height: 6)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(Palette.paper.opacity(0.96)))
            .overlay(Capsule().strokeBorder(Palette.ink.opacity(0.15), lineWidth: 1))

            Spacer(minLength: 0)

            Button {
                showQuitConfirm = true
            } label: {
                Text("退朝")
                    .font(Fonts.sans(12, weight: .bold))
                    .foregroundColor(Palette.paperLight)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Palette.ink.opacity(0.80)))
            }
        }
    }

    private var kpiRow: some View {
        HStack(spacing: 6) {
            ForEach(KPIStat.allCases) { stat in
                StatBadgeView(stat: stat, value: game.stats[stat])
            }
        }
    }

    // MARK: - Toast

    private var toastLayer: some View {
        VStack {
            if let toast = game.toast {
                Text(toast)
                    .font(Fonts.sans(13, weight: .semibold))
                    .foregroundColor(Palette.paperLight)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Palette.ink.opacity(0.90)))
                    .padding(.top, 118)
                    .padding(.horizontal, 24)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            Spacer()
        }
        .allowsHitTesting(false)
        .animation(.easeOut(duration: 0.2), value: game.toast)
    }

    // MARK: - 摇杆与靠近提示

    private var controlLayer: some View {
        VStack {
            Spacer()
            HStack(alignment: .bottom) {
                JoystickView { vector in
                    game.input.moveVector = vector
                }
                .padding(.leading, 18)
                .padding(.bottom, 18)

                Spacer()

                if let npc = game.nearbyNPC {
                    nearNPCCard(npc)
                        .padding(.trailing, 16)
                        .padding(.bottom, 24)
                        .transition(.opacity)
                }
            }
        }
    }

    private func nearNPCCard(_ npc: NPCDefinition) -> some View {
        HStack(spacing: 10) {
            bundleImage(npc.faceName)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Palette.crimson.opacity(0.6), lineWidth: 1.5)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(npc.name)
                    .font(Fonts.song(15))
                    .foregroundColor(Palette.ink)
                Text("\(npc.title) · \(npc.locationName)")
                    .font(Fonts.sans(10, weight: .medium))
                    .foregroundColor(Palette.inkSoft)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Palette.paper.opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Palette.ink.opacity(0.16), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
        )
    }

    // MARK: - 弹层

    @ViewBuilder
    private var overlayLayer: some View {
        if game.phase == .event || game.phase == .eventResult {
            EventDialogView(game: game)
                .transition(.opacity)
        }
        if game.phase == .assessment, let assessment = game.assessment {
            AssessmentView(game: game, assessment: assessment)
                .transition(.opacity)
        }
        if game.phase == .gameOver, let info = game.gameOver {
            GameOverView(game: game, info: info)
                .transition(.opacity)
        }
        if game.showTutorial {
            ZStack {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                RulesCardView {
                    game.dismissTutorial()
                }
            }
            .transition(.opacity)
        }
    }
}

// MARK: - 顶部 KPI 徽章

struct StatBadgeView: View {
    let stat: KPIStat
    let value: Int

    var body: some View {
        VStack(spacing: 3) {
            HStack(spacing: 3) {
                Image(systemName: stat.iconName)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(stat.tint)
                Text("\(value)")
                    .font(Fonts.rounded(15))
                    .monospacedDigit()
                    .foregroundColor(Palette.ink)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Palette.ink.opacity(0.14))
                    Capsule()
                        .fill(stat.tint)
                        .frame(width: max(4, geo.size.width * CGFloat(min(max(value, 0), 100)) / 100.0))
                }
            }
            .frame(height: 5)
            Text(stat.title)
                .font(Fonts.sans(10, weight: .semibold))
                .foregroundColor(Palette.inkSoft)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Palette.paper.opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Palette.ink.opacity(0.14), lineWidth: 1)
                )
        )
    }
}
