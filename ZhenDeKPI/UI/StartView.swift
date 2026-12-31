import SwiftUI

/// 主菜单 / 开始页
struct StartView: View {
    @ObservedObject var game: GameState
    @State private var showRules = false

    var body: some View {
        ZStack {
            background

            VStack(spacing: 0) {
                Spacer(minLength: 24)
                titleBlock
                Spacer(minLength: 10)
                collage
                Spacer(minLength: 10)
                featureRow
                Spacer(minLength: 14)

                VStack(spacing: 12) {
                    Button {
                        game.startNewGame()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "crown.fill")
                            Text("开始理政")
                        }
                    }
                    .buttonStyle(CrimsonButtonStyle())

                    Button {
                        showRules = true
                    } label: {
                        Text("玩法说明")
                    }
                    .buttonStyle(PaperButtonStyle())
                }
                .frame(maxWidth: 380)
                .padding(.horizontal, 28)

                Text("六位大人 · 十八桩麻烦事 · 美术素材来自 Ninja Adventure（CC0）")
                    .font(Fonts.sans(10, weight: .medium))
                    .foregroundColor(Palette.inkSoft.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
                    .padding(.bottom, 10)
            }

            if showRules {
                Color.black.opacity(0.45)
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
            LinearGradient(
                colors: [Palette.paperLight, Palette.paper, Palette.paperDark],
                startPoint: .top,
                endPoint: .bottom
            )
            Circle()
                .fill(Palette.crimson.opacity(0.10))
                .frame(width: 260, height: 260)
                .offset(x: 120, y: -230)
            Circle()
                .fill(Palette.gold.opacity(0.14))
                .frame(width: 190, height: 190)
                .offset(x: -140, y: 270)
        }
        .ignoresSafeArea()
    }

    // MARK: - 标题

    private var titleBlock: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .topTrailing) {
                (Text("朕的")
                    .font(Fonts.title(54))
                    .foregroundColor(Palette.ink) +
                Text("KPI")
                    .font(.system(size: 58, weight: .black, design: .rounded))
                    .foregroundColor(Palette.crimson))

                Text("朕")
                    .font(Fonts.song(17))
                    .foregroundColor(Palette.paperLight)
                    .frame(width: 34, height: 34)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Palette.crimson)
                    )
                    .rotationEffect(.degrees(8))
                    .offset(x: 46, y: -18)
            }

            Text("江山要治 · 绩效也要看")
                .font(Fonts.song(17))
                .foregroundColor(Palette.inkSoft)
                .tracking(2)
        }
    }

    // MARK: - 像素场景拼贴

    private var collage: some View {
        HStack(alignment: .bottom, spacing: -4) {
            PixelImage(name: "blossom_pink", height: 86)
            PixelImage(name: "player_down_0", height: 62)
                .padding(.bottom, 4)
            PixelImage(name: "struct_hall", height: 150)
            PixelImage(name: "prop_torii", height: 52)
                .padding(.bottom, 2)
            PixelImage(name: "blossom_white", height: 86)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
    }

    // MARK: - 玩法特色

    private var featureRow: some View {
        HStack(spacing: 8) {
            featureChip(icon: "figure.walk", text: "逛街触发事件")
            featureChip(icon: "doc.text.fill", text: "批折改变 KPI")
            featureChip(icon: "chart.bar.fill", text: "月考评定 S~D")
        }
        .padding(.horizontal, 16)
    }

    private func featureChip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(Palette.crimson)
            Text(text)
                .font(Fonts.sans(12, weight: .semibold))
                .foregroundColor(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Palette.paperLight.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Palette.ink.opacity(0.12), lineWidth: 1)
                )
        )
    }
}
