import SwiftUI

/// 太医院面板：龙体状态、诊治、静养、进补。
struct HealthView: View {
    @ObservedObject var game: GameState

    var body: some View {
        ZStack {
            panelBackground
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PanelHeader(
                        sealText: "医",
                        title: "太医院 · 请脉",
                        subtitle: "龙体 · 精力 · 病症",
                        onClose: { game.closePanel() }
                    )

                    statusCard
                    actionCard
                    tipsCard
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 16)
            }
        }
    }

    // MARK: - 底材

    private var panelBackground: some View {
        bundleImage("ui_paper")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    private var cardBG: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Palette.paperLight.opacity(0.92))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Palette.ink.opacity(0.14), lineWidth: 1)
            )
    }

    // MARK: - 状态

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                bundleImage("face_taiyi")
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Palette.crimson.opacity(0.6), lineWidth: 1.5)
                    )
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("太医令")
                            .font(Fonts.song(14))
                            .foregroundColor(Palette.crimson)
                        Text(game.ailment.title)
                            .font(Fonts.sans(11, weight: .bold))
                            .foregroundColor(Palette.paperLight)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                Capsule().fill(game.ailment == .healthy ? Palette.jade : Palette.crimson)
                            )
                    }
                    Text(game.ailment.detail)
                        .font(Fonts.body(13))
                        .foregroundColor(Palette.ink)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Spacer(minLength: 0)
            }

            gaugeRow("龙体", value: game.stats.health, tint: Palette.crimson)
            gaugeRow("精力", value: game.stamina, tint: Palette.gold)
        }
        .padding(12)
        .background(cardBG)
    }

    private func gaugeRow(_ name: String, value: Int, tint: Color) -> some View {
        HStack(spacing: 8) {
            Text(name)
                .font(Fonts.sans(11, weight: .semibold))
                .foregroundColor(Palette.inkSoft)
                .frame(width: 30, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.ink.opacity(0.12))
                    Capsule()
                        .fill(tint)
                        .frame(width: max(4, geo.size.width * CGFloat(min(max(value, 0), 100)) / 100.0))
                }
            }
            .frame(height: 7)
            Text("\(value)")
                .font(Fonts.rounded(12))
                .monospacedDigit()
                .foregroundColor(Palette.ink)
                .frame(width: 30, alignment: .trailing)
        }
    }

    // MARK: - 医嘱

    private var actionCard: some View {
        VStack(spacing: 10) {
            PanelActionButton(title: "太医诊治", cost: "银 3 · 精力 +25 · 祛病", tint: Palette.jade) {
                game.treatByPhysician()
            }
            PanelActionButton(title: "静养半日", cost: "耗 1 日 · 精力 +35", tint: Palette.gold) {
                game.restHalfDay()
            }
            PanelActionButton(title: "参汤进补", cost: "银 2 · 精力 +15 · 龙体 +2", tint: Palette.crimson) {
                game.nourishingMeal()
            }
        }
        .padding(12)
        .background(cardBG)
    }

    private var tipsCard: some View {
        HStack(alignment: .top, spacing: 9) {
            SealTag(text: "嘱", size: 24)
            Text("批折、侍寝、征战、巡游都会消耗精力；精力见底会积劳成乏，奏折效果打七折。每月休整可回复精力，风寒需诊治或静养痊愈。")
                .font(Fonts.body(13))
                .foregroundColor(Palette.ink)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(cardBG)
    }
}
