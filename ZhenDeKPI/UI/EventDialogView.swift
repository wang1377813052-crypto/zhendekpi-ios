import SwiftUI

/// 奏折弹窗：仙侠意境横幅 + 青花描金宣纸面板；先展示事件与选项，选择后展示批阅结果与 KPI 变化。
struct EventDialogView: View {
    @ObservedObject var game: GameState

    private let choiceTags = ["甲", "乙", "丙", "丁"]

    var body: some View {
        ZStack {
            Color.black.opacity(0.52)
                .ignoresSafeArea()

            if let event = game.activeEvent {
                VStack(spacing: 0) {
                    banner(event)
                    Spacer(minLength: 0)
                }
                .ignoresSafeArea()

                GeometryReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            if let npc = game.activeNPC {
                                header(npc: npc, event: event)
                            } else {
                                travelHeader(event)
                            }

                            bundleImage("ui_divider_cloud")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 150, height: 20)
                                .frame(maxWidth: .infinity)

                            Text(event.body)
                                .font(Fonts.body(17))
                                .foregroundColor(Palette.ink)
                                .lineSpacing(6)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            if game.phase == .event {
                                choicesSection(event: event)
                            } else {
                                resultSection()
                            }
                        }
                        .paperCard(padding: 26)
                        .frame(width: min(proxy.size.width - 28, 560))
                        .padding(.top, 128)
                        .padding(.bottom, 24)
                        .frame(width: proxy.size.width, alignment: .center)
                        .frame(minHeight: proxy.size.height, alignment: .center)
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
        }
    }

    // MARK: - 横幅意境图

    private func banner(_ event: CourtEvent) -> some View {
        let sum = event.id.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        let name = "ev_0\((sum % 8) + 1)"
        return ZStack(alignment: .bottom) {
            bundleImage(name)
                .resizable()
                .scaledToFill()
                .frame(height: 230)
                .frame(maxWidth: .infinity)
                .clipped()
            LinearGradient(
                colors: [Color.black.opacity(0.35), Color.clear, Color.black.opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 230)
        }
    }

    // MARK: - 抬头

    private func header(npc: NPCDefinition, event: CourtEvent) -> some View {
        HStack(alignment: .top, spacing: 12) {
            FaceFrame(name: npc.faceName, size: 58)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(npc.name)
                        .font(Fonts.title(21))
                        .foregroundColor(Palette.crimson)
                    Text("· \(npc.role) · \(npc.locationName)")
                        .font(Fonts.sans(11))
                        .foregroundColor(Palette.inkSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Text(event.title)
                    .font(Fonts.title(24))
                    .foregroundColor(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    /// 巡游奇遇抬头（无 NPC 头像）
    private func travelHeader(_ event: CourtEvent) -> some View {
        HStack(spacing: 12) {
            SealTag(text: "奇", size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text("巡游途中 · 天高皇帝远")
                    .font(Fonts.brush(19))
                    .foregroundColor(Palette.crimson)
                Text(event.title)
                    .font(Fonts.title(24))
                    .foregroundColor(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - 选项

    private func choicesSection(event: CourtEvent) -> some View {
        VStack(spacing: 10) {
            ForEach(Array(event.choices.indices), id: \.self) { index in
                let choice = event.choices[index]
                Button {
                    game.choose(choice)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        SealTag(text: index < choiceTags.count ? choiceTags[index] : "·", size: 28)

                        Text(choice.text)
                            .font(Fonts.body(16.5))
                            .foregroundColor(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(Palette.cardButton.opacity(0.92))
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .strokeBorder(Palette.gold.opacity(0.7), lineWidth: 1.2)
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 结果

    private func resultSection() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let result = game.lastResult {
                HStack(alignment: .top, spacing: 9) {
                    SealTag(text: "批", size: 26)
                    Text(result)
                        .font(Fonts.body(17))
                        .foregroundColor(Palette.ink)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(Palette.paperLight.opacity(0.92))
                        .overlay(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .strokeBorder(Palette.crimson.opacity(0.35), lineWidth: 1)
                        )
                )
            }

            if !game.lastDeltas.isEmpty {
                HStack(spacing: 8) {
                    ForEach(game.lastDeltas) { delta in
                        deltaChip(delta)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }

            Button(continueTitle) {
                game.continueAfterResult()
            }
            .buttonStyle(CrimsonButtonStyle())
            .padding(.top, 2)
        }
    }

    private func deltaChip(_ delta: AppliedDelta) -> some View {
        let positive = delta.delta > 0
        return HStack(spacing: 4) {
            bundleImage(delta.stat.iconAsset)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
            Text("\(delta.stat.title) \(positive ? "+" : "")\(delta.delta)")
                .font(Fonts.sans(13))
                .monospacedDigit()
        }
        .foregroundColor(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(positive ? Palette.jadeDark : Palette.crimsonDark)
                .overlay(Capsule().strokeBorder(Palette.goldBright.opacity(0.65), lineWidth: 1))
        )
    }

    private var continueTitle: String {
        if KPIStat.allCases.contains(where: { game.stats[$0] <= 0 }) {
            return "……听天由命"
        }
        if game.day >= game.daysPerTerm {
            return "呈上本月 KPI 考卷"
        }
        return "继续理政"
    }
}
