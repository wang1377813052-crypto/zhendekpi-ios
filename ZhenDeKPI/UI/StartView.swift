import SwiftUI

/// 主菜单 / 开始页：仙侠天宫插画 + 毛笔题字 + 汉服人物列阵
struct StartView: View {
    @ObservedObject var game: GameState
    @State private var showRules = false

    var body: some View {
        ZStack {
            background

            VStack(spacing: 0) {
                Spacer(minLength: 18)
                titleBlock
                Spacer(minLength: 8)
                showcase
                Spacer(minLength: 8)
                featureRow
                Spacer(minLength: 12)

                VStack(spacing: 12) {
                    Button {
                        game.startNewGame()
                    } label: {
                        Text("开启早朝")
                    }
                    .buttonStyle(CrimsonButtonStyle())

                    Button {
                        showRules = true
                    } label: {
                        Text("新帝上岗指南")
                    }
                    .buttonStyle(PaperButtonStyle())
                }
                .frame(maxWidth: 360)

                Text("v3.0 国风重制 · 开源古风像素素材 · OFL 书法字体 · 六部奏折 / 巡游奇遇 / 征战 / 后宫 / 龙体")
                    .font(Fonts.sans(11))
                    .foregroundColor(Palette.paperLight.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 6)
                    .padding(.top, 12)
                    .padding(.bottom, 10)
            }
            .padding(.horizontal, 26)
            .frame(maxWidth: 480)

            if showRules {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                RulesCardView(buttonTitle: "朕记下了") {
                    showRules = false
                }
                .transition(.scale(scale: 0.94).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.2), value: showRules)
    }

    // MARK: - 背景

    private var background: some View {
        ZStack {
            bundleImage("bg_title")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            LinearGradient(
                colors: [
                    Color.black.opacity(0.42),
                    Color.black.opacity(0.06),
                    Color.black.opacity(0.10),
                    Color.black.opacity(0.72)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    // MARK: - 标题

    private var titleBlock: some View {
        VStack(spacing: 8) {
            Text("大内密档 · 帝王绩效实录")
                .font(Fonts.brush(20))
                .foregroundColor(Palette.goldBright.opacity(0.95))
                .shadow(color: Color.black.opacity(0.7), radius: 2, x: 0, y: 1)

            ZStack(alignment: .topTrailing) {
                (Text("朕的")
                    .font(Fonts.title(72))
                    .foregroundColor(Palette.paperLight) +
                Text("KPI")
                    .font(Fonts.title(76))
                    .foregroundColor(Palette.goldBright))
                    .shadow(color: Color.black.opacity(0.75), radius: 6, x: 0, y: 4)
                    .shadow(color: Palette.crimsonDark.opacity(0.7), radius: 14, x: 0, y: 2)

                SealTag(text: "御", size: 34)
                    .rotationEffect(.degrees(8))
                    .offset(x: 40, y: -10)
            }

            HStack(spacing: 8) {
                bundleImage("ui_divider_cloud")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 18)
                Text("江山要治 · 绩效也要看")
                    .font(Fonts.song(17))
                    .foregroundColor(Palette.paperLight)
                    .tracking(2)
                    .shadow(color: Color.black.opacity(0.75), radius: 2, x: 0, y: 1)
                bundleImage("ui_divider_cloud")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 18)
                    .rotationEffect(.degrees(180))
            }
        }
    }

    // MARK: - 汉服人物列阵

    private var showcase: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 3) {
                PixelImage(name: "taifu_down_0", height: 62)
                PixelImage(name: "wujiang_down_0", height: 62)
                PixelImage(name: "player_down_0", height: 86)
                    .shadow(color: Palette.goldBright.opacity(0.55), radius: 10, x: 0, y: 0)
                PixelImage(name: "gufei_down_0", height: 62)
                PixelImage(name: "gongzhu_down_0", height: 62)
            }
            .padding(.bottom, 2)
            LinearGradient(
                colors: [Palette.goldBright.opacity(0.0), Palette.goldBright.opacity(0.55), Palette.goldBright.opacity(0.0)],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: 280, height: 2)
            .padding(.top, 2)
        }
        .padding(.vertical, 4)
    }

    // MARK: - 玩法特色

    private var featureRow: some View {
        HStack(spacing: 6) {
            featureChip(icon: "figure.walk", text: "巡游遇奇事")
            featureChip(icon: "shield.lefthalf.filled", text: "征战四方")
            featureChip(icon: "heart.fill", text: "后宫子嗣")
            featureChip(icon: "star.fill", text: "月考 S~D")
        }
    }

    private func featureChip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(Palette.goldBright)
            Text(text)
                .font(Fonts.sans(12))
                .foregroundColor(Palette.paperLight)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Palette.navyDark.opacity(0.66))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Palette.gold.opacity(0.65), lineWidth: 1)
                )
        )
    }
}
