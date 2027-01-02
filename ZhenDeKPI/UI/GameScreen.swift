import SwiftUI
import SpriteKit

/// 游戏主界面：SpriteKit 皇城场景 + 顶部 HUD（KPI/精力/面板入口）+ 摇杆 + 各类弹层。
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

            if game.phase == .playing && !game.showTutorial && game.activePanel == nil {
                controlLayer
            }

            overlayLayer
        }
        .animation(.easeOut(duration: 0.22), value: game.phase)
        .animation(.easeOut(duration: 0.2), value: game.showTutorial)
        .sheet(isPresented: panelBinding) {
            panelContent
        }
        .confirmationDialog(
            "要退朝返回主菜单吗？本月进度不会保留。",
            isPresented: $showQuitConfirm,
            titleVisibility: .visible
        ) {
            Button("退朝", role: .destructive) {
                game.backToMenu()
            }
            Button("继续理政", role: .cancel) { }
        }
    }

    private var panelBinding: Binding<Bool> {
        Binding(
            get: { game.activePanel != nil },
            set: { newValue in
                if !newValue {
                    game.closePanel()
                }
            }
        )
    }

    @ViewBuilder
    private var panelContent: some View {
        if let kind = game.activePanel {
            switch kind {
            case .harem:
                HaremView(game: game)
            case .war:
                WarView(game: game)
            case .health:
                HealthView(game: game)
            }
        }
    }

    // MARK: - 顶部渐变

    private var topVignette: some View {
        VStack {
            LinearGradient(
                colors: [Color.black.opacity(0.52), Color.black.opacity(0.18), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 190)
            Spacer()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - 顶部 HUD

    private var hudLayer: some View {
        VStack(spacing: 6) {
            topBar
            kpiRow
            statusRow
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
    }

    private var inkChip: some View {
        Capsule()
            .fill(Palette.navyDark.opacity(0.88))
            .overlay(Capsule().strokeBorder(Palette.gold.opacity(0.75), lineWidth: 1.2))
            .shadow(color: Color.black.opacity(0.32), radius: 4, x: 0, y: 2)
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "location.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Palette.goldBright)
                Text(game.locationName)
                    .font(Fonts.song(15))
                    .foregroundColor(Palette.paperLight)
                    .lineLimit(1)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(inkChip)

            HStack(spacing: 5) {
                Text("第\(game.month)月")
                    .font(Fonts.song(14))
                    .foregroundColor(Palette.goldBright)
                Text("折\(game.day)/\(game.daysPerTerm)")
                    .font(Fonts.sans(11))
                    .monospacedDigit()
                    .foregroundColor(Palette.paperLight.opacity(0.88))
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(inkChip)

            Spacer(minLength: 0)

            Button {
                showQuitConfirm = true
            } label: {
                Text("退朝")
                    .font(Fonts.song(14))
                    .foregroundColor(Palette.paperLight)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(LinearGradient(colors: [Palette.crimson, Palette.crimsonDark], startPoint: .top, endPoint: .bottom))
                    )
                    .overlay(Capsule().strokeBorder(Palette.goldBright.opacity(0.75), lineWidth: 1.2))
                    .shadow(color: Color.black.opacity(0.32), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(.plain)
        }
    }

    private var kpiRow: some View {
        HStack(spacing: 5) {
            ForEach(KPIStat.allCases) { stat in
                StatBadgeView(stat: stat, value: game.stats[stat])
            }
        }
    }

    private var statusRow: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Text("精力")
                    .font(Fonts.sans(11))
                    .foregroundColor(Palette.ink)
                InkBar(value: game.stamina, tint: game.stamina >= 30 ? Palette.gold : Palette.crimson, height: 7)
                    .frame(width: 68)
                Text("\(game.stamina)")
                    .font(Fonts.rounded(16))
                    .monospacedDigit()
                    .foregroundColor(Palette.ink)
                if game.ailment != .healthy {
                    Text(game.ailment.title)
                        .font(Fonts.sans(10))
                        .foregroundColor(Palette.paperLight)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Palette.crimson))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Palette.paperLight.opacity(0.95))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Palette.gold.opacity(0.8), lineWidth: 1.2)
                    )
                    .shadow(color: Color.black.opacity(0.28), radius: 4, x: 0, y: 2)
            )

            Spacer(minLength: 0)

            panelButton(.harem)
            panelButton(.war)
            panelButton(.health)
        }
    }

    private func panelButton(_ kind: PanelKind) -> some View {
        Button {
            game.openPanel(kind)
        } label: {
            VStack(spacing: 2) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Palette.navy, Palette.navyDark],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    Circle()
                        .strokeBorder(Palette.goldBright.opacity(0.9), lineWidth: 1.6)
                    bundleImage(kind.iconAsset)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 27, height: 27)
                }
                .frame(width: 46, height: 46)
                .shadow(color: Color.black.opacity(0.4), radius: 4, x: 0, y: 2)

                Text(kind.title)
                    .font(Fonts.sans(11))
                    .foregroundColor(Palette.goldBright)
                    .shadow(color: Color.black.opacity(0.9), radius: 2, x: 0, y: 1)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Toast

    private var toastLayer: some View {
        VStack {
            if let toast = game.toast {
                Text(toast)
                    .font(Fonts.song(14))
                    .foregroundColor(Palette.paperLight)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Palette.navyDark.opacity(0.93))
                            .overlay(Capsule().strokeBorder(Palette.gold.opacity(0.8), lineWidth: 1.2))
                    )
                    .padding(.top, 138)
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
            FaceFrame(name: npc.faceName, size: 46)

            VStack(alignment: .leading, spacing: 2) {
                Text(npc.name)
                    .font(Fonts.title(19))
                    .foregroundColor(Palette.crimson)
                Text("\(npc.title) · \(npc.locationName)")
                    .font(Fonts.sans(11))
                    .foregroundColor(Palette.inkSoft)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Palette.paperLight.opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .strokeBorder(Palette.gold.opacity(0.85), lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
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
                Color.black.opacity(0.55)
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
        VStack(spacing: 2) {
            HStack(spacing: 3) {
                bundleImage(stat.iconAsset)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 17, height: 17)
                Text("\(value)")
                    .font(Fonts.rounded(17))
                    .monospacedDigit()
                    .foregroundColor(Palette.ink)
            }
            InkBar(value: value, tint: stat.tint, height: 5)
            Text(stat.title)
                .font(Fonts.sans(10.5))
                .foregroundColor(Palette.inkSoft)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(Palette.paperLight.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .strokeBorder(Palette.gold.opacity(0.75), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 2)
        )
    }
}
