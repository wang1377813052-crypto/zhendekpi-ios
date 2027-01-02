import SwiftUI
import UIKit

/// 从 App 包内加载散装 PNG（SwiftUI 的 Image("name") 只查资源目录，取不到散装文件）。
func bundleImage(_ name: String) -> Image {
    if let ui = UIImage(named: name) {
        return Image(uiImage: ui)
    }
    return Image(systemName: "photo")
}

// MARK: - 宣纸 / 朱红 / 墨色 配色

enum Palette {
    static let paper = Color(red: 0.957, green: 0.910, blue: 0.810)
    static let paperLight = Color(red: 0.984, green: 0.957, blue: 0.890)
    static let paperDark = Color(red: 0.886, green: 0.800, blue: 0.640)
    static let cardButton = Color(red: 0.925, green: 0.855, blue: 0.705)
    static let ink = Color(red: 0.173, green: 0.137, blue: 0.118)
    static let inkSoft = Color(red: 0.431, green: 0.353, blue: 0.290)
    static let crimson = Color(red: 0.706, green: 0.235, blue: 0.173)
    static let crimsonDark = Color(red: 0.522, green: 0.149, blue: 0.106)
    static let gold = Color(red: 0.804, green: 0.624, blue: 0.239)
    static let jade = Color(red: 0.235, green: 0.522, blue: 0.333)
}

// MARK: - 字体（宋体标题 + 系统字体正文）

enum Fonts {
    static func title(_ size: CGFloat) -> Font {
        .custom("STSongti-SC-Black", size: size)
    }

    static func song(_ size: CGFloat) -> Font {
        .custom("STSongti-SC-Bold", size: size)
    }

    static func body(_ size: CGFloat) -> Font {
        .custom("STSongti-SC-Regular", size: size)
    }

    static func sans(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight)
    }

    static func rounded(_ size: CGFloat, weight: Font.Weight = .heavy) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - 宣纸卡片

struct PaperCardModifier: ViewModifier {
    var corner: CGFloat = 22
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(Palette.paper)
                    .overlay(
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .strokeBorder(Palette.ink.opacity(0.16), lineWidth: 1.5)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: max(corner - 6, 4), style: .continuous)
                            .strokeBorder(Palette.crimson.opacity(0.20), lineWidth: 1)
                            .padding(5)
                    )
                    .shadow(color: Color.black.opacity(0.30), radius: 16, x: 0, y: 10)
            )
    }
}

extension View {
    func paperCard(corner: CGFloat = 22, padding: CGFloat = 18) -> some View {
        modifier(PaperCardModifier(corner: corner, padding: padding))
    }
}

// MARK: - 小部件

/// 朱红小印章样式的文字标签
struct SealTag: View {
    let text: String
    var size: CGFloat = 26

    var body: some View {
        Text(text)
            .font(Fonts.song(size * 0.58))
            .foregroundColor(Palette.paperLight)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                    .fill(Palette.crimson)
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

/// 面板抬头：印章 + 标题 + 关闭按钮
struct PanelHeader: View {
    let sealText: String
    let title: String
    let subtitle: String
    var onClose: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            SealTag(text: sealText, size: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Fonts.title(20))
                    .foregroundColor(Palette.ink)
                Text(subtitle)
                    .font(Fonts.sans(11, weight: .medium))
                    .foregroundColor(Palette.inkSoft)
            }
            Spacer(minLength: 0)
            Button {
                onClose()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Palette.inkSoft.opacity(0.7))
            }
            .buttonStyle(.plain)
        }
    }
}

/// 面板小动作按钮（带成本说明）
struct PanelActionButton: View {
    let title: String
    let cost: String
    var tint: Color = Palette.crimson
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(title)
                    .font(Fonts.sans(12, weight: .bold))
                    .foregroundColor(tint == Palette.crimson ? Palette.paperLight : Palette.paperLight)
                Text(cost)
                    .font(Fonts.sans(9, weight: .medium))
                    .foregroundColor(Palette.paperLight.opacity(0.85))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(tint)
            )
        }
        .buttonStyle(.plain)
    }
}

/// 主按钮：朱红实心
struct CrimsonButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Fonts.song(19))
            .foregroundColor(Palette.paperLight)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(configuration.isPressed ? Palette.crimsonDark : Palette.crimson)
                    .shadow(color: Color.black.opacity(0.22), radius: 6, x: 0, y: 3)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// 次要按钮：纸色描边
struct PaperButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Fonts.song(16))
            .foregroundColor(Palette.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(configuration.isPressed ? Palette.paperDark : Palette.cardButton)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Palette.ink.opacity(0.20), lineWidth: 1)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
