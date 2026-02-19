import SwiftUI

struct CategoryCard: View {
    let category: SpinCategory

    var body: some View {
        HStack(spacing: 16) {
            Text(category.icon)
                .font(.system(size: 40))
                .frame(width: 56, height: 56)
                .background(WarmPalette.background)
                .cornerRadius(10)
                .handDrawnBorder(cornerRadius: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(category.name)
                    .font(.custom("Chalkboard SE", size: 18))
                    .foregroundColor(WarmPalette.text)

                Text("\(category.options.count) 个选项")
                    .font(.custom("Chalkboard SE", size: 13))
                    .foregroundColor(WarmPalette.text.opacity(0.6))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(WarmPalette.text.opacity(0.4))
                .font(.system(size: 14, weight: .semibold))
        }
        .padding(16)
        .background(WarmPalette.card)
        .cornerRadius(14)
        .handDrawnBorder()
        .shadow(color: WarmPalette.text.opacity(0.08), radius: 4, x: 2, y: 3)
    }
}
