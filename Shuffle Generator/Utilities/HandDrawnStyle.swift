import SwiftUI

// MARK: - 配色
struct WarmPalette {
    static let background = Color(red: 0.918, green: 0.875, blue: 0.796) // #eadfcb
    static let card       = Color(red: 0.961, green: 0.918, blue: 0.839) // #f5ead6 (eadfcb 稍亮)
    static let accent     = Color(red: 0.95,  green: 0.55,  blue: 0.30)  // 橙红（保留）
    static let text       = Color(red: 0.027, green: 0.424, blue: 0.267) // #076C44 深绿（保留）

    // 10个转盘配色
    static let wheelColors: [Color] = [
        Color(red: 0.047, green: 0.173, blue: 0.278), // #0c2c47 深海蓝
        Color(red: 0.855, green: 0.608, blue: 0.169), // #da9b2b 琥珀金
        Color(red: 0.180, green: 0.341, blue: 0.286), // #2e5749 森林绿
        Color(red: 0.671, green: 0.796, blue: 0.792), // #abcbca 浅青
        Color(red: 0.749, green: 0.318, blue: 0.173), // #bf512c 砖红
        Color(red: 0.592, green: 0.827, blue: 0.804), // #97d3cd 青绿
        Color(red: 0.290, green: 0.729, blue: 0.580), // #4aba94 薄荷绿
        Color(red: 0.408, green: 0.357, blue: 0.325), // #685b53 暖棕
        Color(red: 0.353, green: 0.208, blue: 0.596), // #5a3598 深紫
        Color(red: 0.847, green: 0.812, blue: 0.000), // #d8cf00 亮黄
    ]
}

// MARK: - 手绘边框修饰器
struct HandDrawnBorder: ViewModifier {
    var color: Color = WarmPalette.text
    var lineWidth: CGFloat = 2
    var cornerRadius: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(color, lineWidth: lineWidth)
                    .shadow(color: color.opacity(0.2), radius: 1, x: 2, y: 2)
            )
    }
}

extension View {
    func handDrawnBorder(color: Color = WarmPalette.text, lineWidth: CGFloat = 2, cornerRadius: CGFloat = 12) -> some View {
        modifier(HandDrawnBorder(color: color, lineWidth: lineWidth, cornerRadius: cornerRadius))
    }
}

// MARK: - 手绘风格大按钮
struct HandDrawnButton: View {
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Chalkboard SE", size: 22))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(color)
                .cornerRadius(14)
                .handDrawnBorder(color: color.opacity(0.8), lineWidth: 2.5, cornerRadius: 14)
                .shadow(color: color.opacity(0.4), radius: 4, x: 3, y: 4)
        }
    }
}
