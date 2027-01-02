import SwiftUI
import Foundation

// MARK: - 月度 KPI 考核报告

struct AssessmentView: View {
    @ObservedObject var game: GameState
    let assessment: Assessment

    var body: some View {
        ZStack {
            IllustrationBg(name: "bg_assess", dim: 0.42)

            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        header

                        bundleImage("ui_divider_cloud")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150, height: 20)
                            .frame(maxWidth: .infinity)

                        gradeSection
                        commentBox

                        VStack(spacing: 10) {
                            ForEach(KPIStat.allCases) { stat in
                                KPIBarRow(stat: stat, value: assessment.stats[stat])
                            }
                        }

                        Button("继续理政 · 第 \(assessment.month + 1) 月") {
                            game.proceedToNextMonth()
                        }
                        .buttonStyle(CrimsonButtonStyle())
                        .padding(.top, 2)

                        Button("退朝 · 主菜单") {
                            game.backToMenu()
                        }
                        .buttonStyle(PaperButtonStyle())
                    }
                    .paperCard(padding: 26)
                    .frame(width: min(proxy.size.width - 28, 560))
                    .padding(.vertical, 22)
                    .frame(width: proxy.size.width, alignment: .center)
                    .frame(minHeight: proxy.size.height, alignment: .center)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            SealTag(text: "考", size: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text("吏部 · 月度 KPI 考核")
                    .font(Fonts.sans(12))
                    .foregroundColor(Palette.crimson)
                    .tracking(2)
                Text("第 \(assessment.month) 月绩效报告")
                    .font(Fonts.title(27))
                    .foregroundColor(Palette.ink)
            }
            Spacer(minLength: 0)
        }
    }

    private var gradeSection: some View {
        HStack(spacing: 16) {
            gradeSeal
            VStack(alignment: .leading, spacing: 5) {
                Text(assessment.grade.title)
                    .font(Fonts.title(27))
                    .foregroundColor(assessment.grade.color)
                Text(String(format: "综合得分 %.1f 分", assessment.average))
                    .font(Fonts.rounded(20))
                    .monospacedDigit()
                    .foregroundColor(Palette.ink)
                Text("疆域 \(assessment.ownedStates) 州 · 子嗣 \(assessment.childrenCount) 人 · 兵力 \(assessment.stats.troops)")
                    .font(Fonts.sans(12))
                    .foregroundColor(Palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                Text("最佳：\(assessment.highlight.title) \(assessment.stats[assessment.highlight]) · 短板：\(assessment.weakness.title) \(assessment.stats[assessment.weakness])")
                    .font(Fonts.sans(12))
                    .foregroundColor(Palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    private var commentBox: some View {
        HStack(alignment: .top, spacing: 9) {
            SealTag(text: "评", size: 26)
            Text(assessment.grade.comment)
                .font(Fonts.body(16.5))
                .foregroundColor(Palette.ink)
                .lineSpacing(5)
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
                        .strokeBorder(Palette.crimson.opacity(0.32), lineWidth: 1)
                )
        )
    }

    private var gradeSeal: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [assessment.grade.color, assessment.grade.color.opacity(0.72)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 92, height: 92)
                .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 4)
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Palette.goldBright.opacity(0.92), lineWidth: 2)
                .frame(width: 78, height: 78)
            Text(assessment.grade.rawValue)
                .font(Fonts.title(58))
                .foregroundColor(Palette.paperLight)
                .shadow(color: Color.black.opacity(0.35), radius: 2, x: 0, y: 2)
        }
        .rotationEffect(.degrees(-6))
    }
}

// MARK: - 指标进度条

struct KPIBarRow: View {
    let stat: KPIStat
    let value: Int

    var body: some View {
        HStack(spacing: 9) {
            bundleImage(stat.iconAsset)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
            Text(stat.title)
                .font(Fonts.sans(14))
                .foregroundColor(Palette.ink)
                .frame(width: 36, alignment: .leading)
            InkBar(value: value, tint: stat.tint, height: 9)
            Text("\(value)")
                .font(Fonts.rounded(17))
                .monospacedDigit()
                .foregroundColor(Palette.ink)
                .frame(width: 32, alignment: .trailing)
        }
    }
}

// MARK: - 退位结局（某项 KPI 归零）

struct GameOverView: View {
    @ObservedObject var game: GameState
    let info: GameOverInfo

    var body: some View {
        ZStack {
            IllustrationBg(name: "bg_over", dim: 0.46)

            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top, spacing: 10) {
                            SealTag(text: "危", size: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("国祚终章")
                                    .font(Fonts.brush(19))
                                    .foregroundColor(Palette.crimson)
                                Text(info.title)
                                    .font(Fonts.title(27))
                                    .foregroundColor(Palette.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }

                        bundleImage("ui_divider_cloud")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150, height: 20)

                        HStack(alignment: .top, spacing: 9) {
                            SealTag(text: "官", size: 26)
                            Text(info.body)
                                .font(Fonts.body(16.5))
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
                                        .strokeBorder(Palette.crimson.opacity(0.32), lineWidth: 1)
                                )
                        )

                        VStack(spacing: 10) {
                            ForEach(KPIStat.allCases) { stat in
                                KPIBarRow(stat: stat, value: game.stats[stat])
                            }
                        }

                        Text("本次在位 \(game.month) 个月，共批阅奏折 \((game.month - 1) * game.daysPerTerm + game.day) 件。")
                            .font(Fonts.sans(13))
                            .foregroundColor(Palette.inkSoft)

                        Button("重整旗鼓（重新开始）") {
                            game.startNewGame()
                        }
                        .buttonStyle(CrimsonButtonStyle())

                        Button("退朝 · 主菜单") {
                            game.backToMenu()
                        }
                        .buttonStyle(PaperButtonStyle())
                    }
                    .paperCard(padding: 26)
                    .frame(width: min(proxy.size.width - 28, 560))
                    .padding(.vertical, 22)
                    .frame(width: proxy.size.width, alignment: .center)
                    .frame(minHeight: proxy.size.height, alignment: .center)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
    }
}
