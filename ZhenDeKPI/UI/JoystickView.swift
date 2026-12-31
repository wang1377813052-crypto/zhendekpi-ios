import SwiftUI

/// 左下角虚拟摇杆：输出单位向量（x 向右为正，y 向上为正）。
struct JoystickView: View {
    var onChange: (CGVector) -> Void

    @State private var knobOffset: CGSize = .zero

    private let baseSize: CGFloat = 128
    private let knobSize: CGFloat = 54
    private let maxDistance: CGFloat = 42

    var body: some View {
        ZStack {
            Circle()
                .fill(Palette.ink.opacity(0.30))
            Circle()
                .strokeBorder(Palette.paper.opacity(0.75), lineWidth: 2)
            Circle()
                .fill(Palette.paper.opacity(0.45))
                .frame(width: 8, height: 8)
            Circle()
                .fill(Palette.paper.opacity(0.94))
                .overlay(
                    Circle().strokeBorder(Palette.crimson.opacity(0.75), lineWidth: 2)
                )
                .frame(width: knobSize, height: knobSize)
                .offset(knobOffset)
                .shadow(color: Color.black.opacity(0.28), radius: 4, x: 0, y: 2)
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
