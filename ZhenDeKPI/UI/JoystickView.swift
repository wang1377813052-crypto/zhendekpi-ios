import SwiftUI

/// 左下角虚拟摇杆：输出单位向量（x 向右为正，y 向上为正）。
struct JoystickView: View {
    var onChange: (CGVector) -> Void

    @State private var knobOffset: CGSize = .zero

    private let baseSize: CGFloat = 124
    private let knobSize: CGFloat = 52
    private let maxDistance: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Palette.navy.opacity(0.55), Palette.navyDark.opacity(0.72)],
                        center: .center,
                        startRadius: 8,
                        endRadius: baseSize * 0.5
                    )
                )
            Circle()
                .strokeBorder(Palette.goldBright.opacity(0.85), lineWidth: 2)
            Circle()
                .strokeBorder(Palette.gold.opacity(0.45), lineWidth: 1)
                .padding(7)
            // 四向云纹小箭头
            Image(systemName: "arrowtriangle.up.fill")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(Palette.goldBright.opacity(0.8))
                .offset(y: -baseSize * 0.5 + 15)
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(Palette.goldBright.opacity(0.8))
                .offset(y: baseSize * 0.5 - 15)
            Image(systemName: "arrowtriangle.left.fill")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(Palette.goldBright.opacity(0.8))
                .offset(x: -baseSize * 0.5 + 15)
            Image(systemName: "arrowtriangle.right.fill")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(Palette.goldBright.opacity(0.8))
                .offset(x: baseSize * 0.5 - 15)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Palette.paperLight, Palette.paper, Palette.gold],
                        center: UnitPoint(x: 0.38, y: 0.32),
                        startRadius: 2,
                        endRadius: knobSize * 0.62
                    )
                )
                .overlay(
                    Circle().strokeBorder(Palette.crimson.opacity(0.85), lineWidth: 2)
                )
                .overlay(
                    Circle()
                        .fill(Palette.crimson)
                        .frame(width: 12, height: 12)
                )
                .frame(width: knobSize, height: knobSize)
                .offset(knobOffset)
                .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 2)
        }
        .frame(width: baseSize, height: baseSize)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let dx = value.location.x - baseSize / 2
                    let dy = value.location.y - baseSize / 2
                    let dist = sqrt(dx * dx + dy * dy)
                    let clamped = min(dist, maxDistance)
                    let angle = atan2(dy, dx)
                    let kx = cos(angle) * clamped
                    let ky = sin(angle) * clamped
                    knobOffset = CGSize(width: kx, height: ky)
                    onChange(CGVector(dx: kx / maxDistance, dy: -ky / maxDistance))
                }
                .onEnded { _ in
                    knobOffset = .zero
                    onChange(.zero)
                }
        )
        .accessibilityLabel("移动摇杆")
    }
}
