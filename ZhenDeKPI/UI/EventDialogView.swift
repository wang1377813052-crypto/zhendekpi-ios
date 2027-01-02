import SwiftUI

/// 奏折弹窗：先展示事件与选项，选择后展示批阅结果与 KPI 变化。
struct EventDialogView: View {
    @ObservedObject var game: GameState

    private let choiceTags = ["甲", "乙", "丙", "丁"]

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()

            if let event = game.activeEvent {
                GeometryReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            if let npc = game.activeNPC {
                                header(npc: npc, event: event)
                            } else {
                                travelHeader(event)
                            }

                            Rectangle()
                                .fill(Palette.ink.opacity(0.12))
                                .frame(height: 1)

                            Text(event.body)
                                .font(Fonts.body(16))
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
                        .paperCard()
                        .frame(maxWidth: 560)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                        .frame(minHeight: proxy.size.height, alignment: .center)
                    }
                }
            }
        }
    }

    // MARK: - 抬头

    private func header(npc: NPCDefinition, event: CourtEvent) -> some View {
        HStack(alignment: .top, spacing: 12) {
            bundleImage(npc.faceName)
                .interpolation(.none)
                .resizable()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Palette.crimson.opacity(0.7), lineWidth: 2)
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(npc.name)
                        .font(Fonts.song(15))
                        .foregroundColor(Palette.crimson)
                    Text("· \(npc.role) · \(npc.locationName)")
                        .font(Fonts.sans(11, weight: .medium))
                        .foregroundColor(Palette.inkSoft)
                }
                Text(event.title)
                    .font(Fonts.title(21))
                    .foregroundColor(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    /// 巡游奇遇抬头（无 NPC 头像）
    private func travelHeader(_ event: CourtEvent) -> some View {
        HStack(spacing: 10) {
            SealTag(text: "奇", size: 34)
            VStack(alignment: .leading, spacing: 3) {
                Text("巡游途中 · 天高皇帝远")
                    .font(Fonts.sans(11, weight: .medium))
                    .foregroundColor(Palette.inkSoft)
                Text(event.title)
                    .font(Fonts.title(21))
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
                        Text(index < choiceTags.count ? choiceTags[index] : "·")
                            .font(Fonts.song(14))
                            .foregroundColor(Palette.paperLight)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(Palette.crimson))

                        Text(choice.text)
                            .font(Fonts.body(16))
                            .foregroundColor(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Palette.cardButton)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(Palette.ink.opacity(0.16), lineWidth: 1)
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
                    SealTag(text: "批", size: 24)
                    Text(result)
                        .font(Fonts.body(16))
                        .foregroundColor(Palette.ink)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Palette.paperLight.opacity(0.92))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Palette.crimson.opacity(0.25), lineWidth: 1)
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
            Image(systemName: delta.stat.iconName)
                .font(.system(size: 11, weight: .bold))
            Text("\(delta.stat.title) \(positive ? "+" : "")\(delta.delta)")
                .font(Fonts.sans(13, weight: .bold))
                .monospacedDigit()
        }
        .foregroundColor(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(positive ? Palette.jade : Palette.crimson))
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
