import SwiftUI

/// 临时转盘页——接收字符串数组，不依赖 DataStore
struct QuickSpinView: View {
    let optionNames: [String]
    @Environment(\.dismiss) var dismiss

    // 固定在 init 里生成一次，UUID 稳定，alignAngle 才能正确匹配
    @State private var options: [SpinOption]

    init(optionNames: [String]) {
        self.optionNames = optionNames
        let sharedCategoryId = UUID()
        _options = State(initialValue: optionNames.map {
            SpinOption(name: $0, weight: 1, categoryId: sharedCategoryId)
        })
    }

    @State private var rotation: Double = 0
    @State private var isSpinning = false
    @State private var resultName: String? = nil
    @State private var showResult = false

    var body: some View {
        ZStack {
            WarmPalette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    WheelCanvas(options: options, rotation: rotation)
                        .padding(24)
                    WheelPointer()
                        .frame(height: 50)
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)

                Spacer()

                HandDrawnButton(
                    title: isSpinning ? "Spinning..." : "✦ Spin! ✦",
                    color: isSpinning ? WarmPalette.text.opacity(0.4) : WarmPalette.accent
                ) {
                    guard !isSpinning else { return }
                    spin()
                }
                .disabled(isSpinning)
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("⚡ Quick Spin")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showResult) {
            if let name = resultName {
                QuickResultView(name: name)
            }
        }
    }

    private func spin() {
        let picked = options.randomElement()!
        resultName = picked.name
        isSpinning = true

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        let extraSpins = Double(Int.random(in: 5...8)) * 360.0
        let alignAngle = alignAngle(for: picked)
        withAnimation(.timingCurve(0.2, 0.8, 0.3, 1.0, duration: 3.5)) {
            rotation += extraSpins + alignAngle
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
            isSpinning = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            showResult = true
        }
    }

    private func alignAngle(for target: SpinOption) -> Double {
        let total = Double(options.count) // 等权重，每个占 1/n
        guard let idx = options.firstIndex(where: { $0.id == target.id }) else { return 0 }
        let sectorDeg = (Double(idx) / total + 1.0 / (total * 2)) * 360.0
        let currentMod = (rotation.truncatingRemainder(dividingBy: 360) + 360)
            .truncatingRemainder(dividingBy: 360)
        return (360.0 - sectorDeg - currentMod + 3600.0)
            .truncatingRemainder(dividingBy: 360)
    }
}

struct QuickResultView: View {
    let name: String
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            WarmPalette.background.ignoresSafeArea()
            VStack(spacing: 28) {
                Text("🎉")
                    .font(.system(size: 64))
                Text("Result!")
                    .font(.custom("Chalkboard SE", size: 22))
                    .foregroundColor(WarmPalette.text.opacity(0.6))
                Text(name)
                    .font(.custom("Chalkboard SE", size: 38))
                    .foregroundColor(WarmPalette.accent)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 20)
                    .background(WarmPalette.card)
                    .cornerRadius(16)
                    .handDrawnBorder(color: WarmPalette.accent, lineWidth: 2.5, cornerRadius: 16)
                    .shadow(color: WarmPalette.accent.opacity(0.25), radius: 8, x: 3, y: 5)
                HandDrawnButton(title: "Got it!", color: WarmPalette.accent) { dismiss() }
                    .padding(.horizontal, 48)
            }
            .padding(32)
        }
        .presentationDetents([.medium])
    }
}
