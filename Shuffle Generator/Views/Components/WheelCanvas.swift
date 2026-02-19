import SwiftUI

struct WheelCanvas: View {
    let options: [SpinOption]
    let rotation: Double  // degrees

    private var totalWeight: Int {
        options.map(\.weight).reduce(0, +)
    }

    var body: some View {
        ZStack {
            // 转盘扇区
            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2 - 4
                var startAngle = -Double.pi / 2

                for (i, option) in options.enumerated() {
                    let fraction = Double(option.weight) / Double(max(totalWeight, 1))
                    let sweep = fraction * 2 * Double.pi
                    let endAngle = startAngle + sweep

                    var path = Path()
                    path.move(to: center)
                    path.addArc(center: center, radius: radius,
                                startAngle: .radians(startAngle),
                                endAngle: .radians(endAngle), clockwise: false)
                    path.closeSubpath()

                    // 扇形边线（橙色手绘感）
                    ctx.stroke(path, with: .color(WarmPalette.accent.opacity(0.7)), lineWidth: 1.5)

                    // 文字标签
                    let midAngle = startAngle + sweep / 2
                    let labelRadius = radius * 0.62
                    let labelX = center.x + CGFloat(cos(midAngle)) * labelRadius
                    let labelY = center.y + CGFloat(sin(midAngle)) * labelRadius

                    // 自适应字号：根据扇区弦宽和字符数计算
                    let chordWidth = 2 * labelRadius * CGFloat(sin(sweep / 2))
                    let charCount = max(CGFloat(option.name.count), 1)
                    let fontFromWidth = chordWidth / (charCount * 0.92)
                    let fontFromHeight = radius * 0.24
                    let fontSize = clamp(min(fontFromWidth, fontFromHeight), 8, 20)

                    let text = Text(option.name)
                        .font(.custom("Chalkboard SE", size: fontSize))
                        .foregroundColor(WarmPalette.accent)

                    ctx.draw(text, at: CGPoint(x: labelX, y: labelY))

                    startAngle = endAngle
                }

                // 外圆边框（橙色）
                let outerPath = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius,
                                                       width: radius * 2, height: radius * 2))
                ctx.stroke(outerPath, with: .color(WarmPalette.accent.opacity(0.8)), lineWidth: 3)
            }
            .rotationEffect(.degrees(rotation))

            // 中心圆点
            Circle()
                .fill(WarmPalette.card)
                .frame(width: 20, height: 20)
                .overlay(Circle().stroke(WarmPalette.accent, lineWidth: 2))
        }
    }

    private func clamp(_ value: CGFloat, _ lo: CGFloat, _ hi: CGFloat) -> CGFloat {
        min(hi, max(lo, value))
    }
}

// MARK: - 指针
struct WheelPointer: View {
    var body: some View {
        VStack(spacing: 0) {
            // 箭头
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 32))
                .foregroundColor(WarmPalette.accent)
                .shadow(color: WarmPalette.accent.opacity(0.5), radius: 3, x: 1, y: 2)
            Spacer()
        }
    }
}
