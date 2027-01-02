import SwiftUI
import UIKit

/// 从 App 包内加载散装 PNG / JPG（SwiftUI 的 Image("name") 只查资源目录，取不到散装文件）。
func bundleImage(_ name: String) -> Image {
    if let ui = UIImage(named: name) {
        return Image(uiImage: ui)
    }
    return Image(systemName: "photo")
}

// MARK: - 宣纸 / 朱砂 / 墨色 / 靛蓝 / 赤金 配色

enum Palette {
    static let paper = Color(red: 0.965, green: 0.925, blue: 0.835)
    static let paperLight = Color(red: 0.988, green: 0.962, blue: 0.895)
    static let paperDark = Color(red: 0.882, green: 0.805, blue: 0.655)
    static let cardButton = Color(red: 0.929, green: 0.870, blue: 0.733)
    static let ink = Color(red: 0.165, green: 0.125, blue: 0.098)
    static let inkSoft = Color(red: 0.427, green: 0.333, blue: 0.251)
    static let crimson = Color(red: 0.651, green: 0.153, blue: 0.125)
    static let crimsonDark = Color(red: 0.478, green: 0.098, blue: 0.086)
    static let gold = Color(red: 0.812, green: 0.635, blue: 0.302)
    static let goldBright = Color(red: 0.953, green: 0.843, blue: 0.584)
    static let jade = Color(red: 0.235, green: 0.490, blue: 0.416)
    static let jadeDark = Color(red: 0.145, green: 0.333, blue: 0.286)
    static let navy = Color(red: 0.133, green: 0.180, blue: 0.337)
    static let navyDark = Color(red: 0.071, green: 0.094, blue: 0.196)
    static let night = Color(red: 0.075, green: 0.071, blue: 0.086)
}

// MARK: - 字体（OFL 开源古风字体：马善政毛笔楷书 / 站酷小薇 / 龙藏体）

enum Fonts {
    /// 大标题：马善政毛笔楷书
    static func title(_ size: CGFloat) -> Font {
        .custom("MaShanZheng-Regular", size: size)
    }

    /// 小标题 / 强调：站酷小薇（宋刻本风味）
    static func song(_ size: CGFloat) -> Font {
        .custom("ZCOOLXiaoWei-Regular", size: size)
    }

    /// 正文：站酷小薇
    static func body(_ size: CGFloat) -> Font {
        .custom("ZCOOLXiaoWei-Regular", size: size)
    }

    /// 题跋 / 批注：龙藏体手写行书
    static func brush(_ size: CGFloat) -> Font {
        .custom("LongCang-Regular", size: size)
    }

    /// 通用小字（徽章、标签、按钮）
    static func sans(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .custom("ZCOOLXiaoWei-Regular", size: size)
    }

    /// 数字 / 评级：马善政毛笔字
    static func rounded(_ size: CGFloat, weight: Font.Weight = .heavy) -> Font {
        .custom("MaShanZheng-Regular", size: size)
    }
}

// MARK: - 九宫格拉伸图（EA / 仙侠 UI 套件）

struct StretchImage: View {
    let name: String
    let insets: EdgeInsets

    var body: some View {
        bundleImage(name)
            .resizable(capInsets: insets, resizingMode: .stretch)
    }

    /// 青花描金宣纸面板（381x218，边距 86）
    static var paperPanel: StretchImage {
        StretchImage(name: "ui_panel_paper", insets: EdgeInsets(top: 86, leading: 86, bottom: 86, trailing: 86))
    }

    /// 靛蓝描金云纹匾额（370x104，左右边距 84）
    static var plaque: StretchImage {
        StretchImage(name: "ui_plaque", insets: EdgeInsets(top: 0, leading: 84, bottom: 0, trailing: 84))
    }
}

// MARK: - 宣纸面板（弹窗、规则卡）

struct PaperCardModifier: ViewModifier {
    var corner: CGFloat = 22
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                StretchImage.paperPanel
                    .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 10)
            )
    }
}

extension View {
    func paperCard(corner: CGFloat = 22, padding: CGFloat = 18) -> some View {
        modifier(PaperCardModifier(corner: corner, padding: padding))
    }
}

// MARK: - 卷内卡片（面板/弹窗内的米黄小卡）

struct InkCardModifier: ViewModifier {
    var padding: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Palette.paperLight.opacity(0.95))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Palette.gold.opacity(0.8), lineWidth: 1.5)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Palette.ink.opacity(0.10), lineWidth: 1)
                            .padding(4)
                    )
                    .shadow(color: Color.black.opacity(0.26), radius: 9, x: 0, y: 5)
            )
    }
}

extension View {
    func inkCard(padding: CGFloat = 12) -> some View {
        modifier(InkCardModifier(padding: padding))
    }
}

// MARK: - 小部件

/// 朱砂小印章样式的文字标签
struct SealTag: View {
    let text: String
    var size: CGFloat = 26

    var body: some View {
        Text(text)
            .font(Fonts.title(size * 0.66))
            .foregroundColor(Palette.paperLight)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Palette.crimson, Palette.crimsonDark],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .strokeBorder(Palette.goldBright.opacity(0.85), lineWidth: 1)
            )
    }
}

/// 像素风图片
struct PixelImage: View {
    let name: String
    var width: CGFloat?
    var height: CGFloat?

    var body: some View {
        bundleImage(name)
            .interpolation(.none)
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
    }
}

/// 人物头像（像素小像 + 宣纸底 + 描金边）
struct FaceFrame: View {
    let name: String
    var size: CGFloat = 48

    var body: some View {
        bundleImage(name)
            .interpolation(.none)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .fill(Palette.paper.opacity(0.95))
            )
            .clipShape(RoundedRectangle(cornerRadius: size * 0.2, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .strokeBorder(Palette.gold, lineWidth: 1.5)
            )
    }
}

/// 细长描金进度条
struct InkBar: View {
    let value: Int
    var tint: Color = Palette.gold
    var height: CGFloat = 7

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Palette.ink.opacity(0.16))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [tint.opacity(0.82), tint],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(4, geo.size.width * CGFloat(min(max(value, 0), 100)) / 100.0))
            }
        }
        .frame(height: height)
    }
}

/// 云纹分隔小标题
struct SectionTitle: View {
    let text: String
    var light: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            bundleImage("ui_divider_cloud")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 14)
            Text(text)
                .font(Fonts.title(21))
                .foregroundColor(light ? Palette.goldBright : Palette.crimsonDark)
                .shadow(color: light ? Color.black.opacity(0.65) : Color.clear, radius: 1, x: 0, y: 1)
            bundleImage("ui_divider_cloud")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 14)
                .rotationEffect(.degrees(180))
            Spacer(minLength: 0)
        }
    }
}

/// 面板抬头：靛蓝云纹匾额 + 印章 + 标题 + 龙藏体副题 + 圆形关闭钮
struct PanelHeader: View {
    let sealText: String
    let title: String
    let subtitle: String
    var onClose: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 5) {
                ZStack {
                    StretchImage.plaque
                        .frame(height: 64)
                        .shadow(color: Color.black.opacity(0.38), radius: 8, x: 0, y: 4)
                    HStack(spacing: 8) {
                        SealTag(text: sealText, size: 30)
                        Text(title)
                            .font(Fonts.title(25))
                            .foregroundColor(Palette.goldBright)
                            .shadow(color: Color.black.opacity(0.55), radius: 1, x: 0, y: 1)
                    }
                    .padding(.horizontal, 36)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 8)
                Text(subtitle)
                    .font(Fonts.brush(19))
                    .foregroundColor(Palette.paperLight)
                    .shadow(color: Color.black.opacity(0.7), radius: 2, x: 0, y: 1)
            }
            Button {
                onClose()
            } label: {
                bundleImage("ui_btn_close")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 36, height: 36)
                    .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 2)
            }
            .buttonStyle(.plain)
            .offset(x: 2, y: -4)
            .accessibilityLabel("关闭")
        }
    }
}

/// 面板小动作按钮（带成本说明）
struct PanelActionButton: View {
    let title: String
    let cost: String
    var tint: Color = Palette.crimson
    var action: () -> Void

    private var colors: [Color] {
        if tint == Palette.jade {
            return [Color(red: 0.34, green: 0.63, blue: 0.53), Palette.jadeDark]
        }
        if tint == Palette.gold {
            return [Color(red: 0.89, green: 0.67, blue: 0.32), Color(red: 0.60, green: 0.41, blue: 0.14)]
        }
        return [Color(red: 0.78, green: 0.23, blue: 0.19), Palette.crimsonDark]
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(title)
                    .font(Fonts.song(14))
                    .foregroundColor(Palette.paperLight)
                Text(cost)
                    .font(Fonts.sans(10))
                    .foregroundColor(Palette.paperLight.opacity(0.86))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                    .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Palette.goldBright.opacity(0.7), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// 主按钮：靛蓝描金匾式大按钮
struct CrimsonButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Fonts.title(23))
            .foregroundColor(Palette.goldBright)
            .shadow(color: Color.black.opacity(0.55), radius: 1, x: 0, y: 1)
            .padding(.horizontal, 26)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 58)
            .background(
                StretchImage(
                    name: configuration.isPressed ? "ui_btn_wide_pressed" : "ui_btn_wide_normal",
                    insets: EdgeInsets(top: 40, leading: 40, bottom: 40, trailing: 40)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 6, x: 0, y: 3)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// 次要按钮：青玉小按钮
struct PaperButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Fonts.song(17))
            .foregroundColor(Color(red: 0.09, green: 0.24, blue: 0.19))
            .padding(.horizontal, 20)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 54)
            .background(
                StretchImage(
                    name: configuration.isPressed ? "ui_btn_jade_pressed" : "ui_btn_jade",
                    insets: EdgeInsets(top: 20, leading: 24, bottom: 20, trailing: 24)
                )
                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// 全屏仙侠插画底图 + 暗角（GeometryReader + frame/clipped 保证不撑大上层布局）
struct IllustrationBg: View {
    let name: String
    var dim: Double = 0.28

    var body: some View {
        GeometryReader { geo in
            bundleImage(name)
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [
                            Color.black.opacity(dim + 0.10),
                            Color.black.opacity(dim),
                            Palette.night.opacity(dim + 0.22)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// 顶部横幅插画（同样约束在给定高度内，不撑大布局）
struct BannerIllustration: View {
    let name: String
    var height: CGFloat = 230

    var body: some View {
        GeometryReader { geo in
            bundleImage(name)
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [Color.black.opacity(0.38), Color.clear, Color.black.opacity(0.82)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
    }
}
