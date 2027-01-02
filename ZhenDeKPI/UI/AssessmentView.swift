import SwiftUI
import Foundation

// MARK: - 月度 KPI 考核报告

struct AssessmentView: View {
    @ObservedObject var game: GameState
    let assessment: Assessment

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header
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

                        Button("退朝回主菜单") {
                            game.backToMenu()
                        }
                        .buttonStyle(PaperButtonStyle())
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

    private var header: some View {
        HStack(spacing: 9) {
            SealTag(text: "考", size: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text("吏部 · 月度 KPI 考核")
                    .font(Fonts.sans(11, weight: .bold))
                    .foregroundColor(Palette.inkSoft)
                    .tracking(1)
                Text("第 \(assessment.month) 月绩效报告")
                    .font(Fonts.title(22))
                    .foregroundColor(Palette.ink)
            }
            Spacer(minLength: 0)
        }
    }

    private var gradeSection: some View {
        HStack(spacing: 16) {
            gradeSeal
            VStack(alignment: .leading, spacing: 6) {
                Text(assessment.grade.title)
                    .font(Fonts.title(24))
                    .foregroundColor(assessment.grade.color)
                            Text(String(format: "综合得分 %.1f 分", assessment.average))
                                .font(Fonts.rounded(16))
                                .monospacedDigit()
                                .foregroundColor(Palette.ink)
                            Text("疆域 \(assessment.ownedStates) 州 · 子嗣 \(assessment.childrenCount) 人 · 兵力 \(assessment.stats.troops)")
                                .font(Fonts.sans(11, weight: .medium))
                                .foregroundColor(Palette.inkSoft)
                Text("最佳：\(assessment.highlight.title) \(assessment.stats[assessment.highlight]) · 短板：\(assessment.weakness.title) \(assessment.stats[assessment.weakness])")
                    .font(Fonts.sans(11, weight: .medium))
                    .foregroundColor(Palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    private var commentBox: some View {
        HStack(alignment: .top, spacing: 9) {
            SealTag(text: "评", size: 24)
            Text(assessment.grade.comment)
                .font(Fonts.body(15))
                .foregroundColor(Palette.ink)
                .lineSpacing(5)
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

    private var gradeSeal: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(assessment.grade.color)
                .frame(width: 88, height: 88)
                .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 4)
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Palette.paperLight.opacity(0.85), lineWidth: 2)
                .frame(width: 74, height: 74)
            Text(assessment.grade.rawValue)
                .font(.system(size: 48, weight: .black, design: .serif))
                .foregroundColor(Palette.paperLight)
        }
        .rotationEffect(.degrees(-6))
    }
}

// MARK: - 指标进度条

struct KPIBarRow: View {
    let stat: KPIStat
    let value: Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: stat.iconName)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(stat.tint)
                .frame(width: 18)
            Text(stat.title)
                .font(Fonts.sans(13, weight: .semibold))
                .foregroundColor(Palette.ink)
                .frame(width: 34, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Palette.ink.opacity(0.12))
                    Capsule()
                        .fill(stat.tint)
                        .frame(width: max(4, geo.size.width * CGFloat(min(max(value, 0), 100)) / 100.0))
                }
            }
            .frame(height: 8)
            Text("\(value)")
                .font(Fonts.rounded(14))
                .monospacedDigit()
                .foregroundColor(Palette.ink)
                .frame(width: 30, alignment: .trailing)
        }
    }
}

// MARK: - 退位结局（某项 KPI 归零）

struct GameOverView: View {
    @ObservedObject var game: GameState
    let info: GameOverInfo

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()

            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 10) {
                            SealTag(text: "危", size: 30)
                            Text(info.title)
                                .font(Fonts.title(23))
                                .foregroundColor(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        HStack(alignment: .top, spacing: 9) {
                            SealTag(text: "官", size: 24)
                            Text(info.body)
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

                        VStack(spacing: 10) {
                            ForEach(KPIStat.allCases) { stat in
                                KPIBarRow(stat: stat, value: game.stats[stat])
                            }
                        }

                        Text("本次在位 \(game.month) 个月，共批阅奏折 \((game.month - 1) * game.daysPerTerm + game.day) 件。")
                            .font(Fonts.sans(12, weight: .medium))
                            .foregroundColor(Palette.inkSoft)

                        Button("重整旗鼓（重新开始）") {
                            game.startNewGame()
                        }
                        .buttonStyle(CrimsonButtonStyle())

                        Button("退朝回主菜单") {
                            game.backToMenu()
                        }
                        .buttonStyle(PaperButtonStyle())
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
