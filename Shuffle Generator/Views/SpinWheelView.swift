import SwiftUI

struct SpinWheelView: View {
    let category: SpinCategory
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    @State private var rotation: Double = 0
    @State private var isSpinning = false
    @State private var resultOption: SpinOption? = nil
    @State private var showResult = false
    @State private var showManage = false

    // 当前分类（响应 store 更新）
    var currentCategory: SpinCategory {
        store.categories.first(where: { $0.id == category.id }) ?? category
    }

    var body: some View {
        ZStack {
            WarmPalette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // 转盘区域
                ZStack(alignment: .top) {
                    if currentCategory.options.isEmpty {
                        emptyOptions
                    } else {
                        WheelCanvas(options: currentCategory.options, rotation: rotation)
                            .padding(24)
                    }
                    WheelPointer()
                        .frame(height: 50)
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)

                Spacer()

                // 转！按钮
                HandDrawnButton(title: isSpinning ? "Spinning..." : "✦ Spin! ✦",
                                color: isSpinning ? WarmPalette.text.opacity(0.4) : WarmPalette.accent) {
                    guard !isSpinning, !currentCategory.options.isEmpty else { return }
                    spin()
                }
                .disabled(isSpinning)
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle(currentCategory.icon + " " + currentCategory.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showManage = true
                } label: {
                    Image(systemName: "gearshape")
                        .foregroundColor(WarmPalette.accent)
                }
            }
        }
        .sheet(isPresented: $showManage) {
            ManageView(category: currentCategory)
        }
        .sheet(isPresented: $showResult) {
            if let option = resultOption {
                ResultView(option: option, categoryName: currentCategory.name)
            }
        }
    }

    // MARK: - 旋转逻辑

    private func spin() {
        guard let picked = pickWeighted(from: currentCategory.options) else { return }
        resultOption = picked

        isSpinning = true
        let haptic = UIImpactFeedbackGenerator(style: .medium)
        haptic.impactOccurred()

        // extraSpins 必须是 360 整数倍，保证不影响最终对准角度
        let extraSpins = Double(Int.random(in: 5...8)) * 360.0
        let alignAngle = alignAngleForOption(picked, in: currentCategory.options)
        let finalRotation = rotation + extraSpins + alignAngle

        withAnimation(.timingCurve(0.2, 0.8, 0.3, 1.0, duration: 3.5)) {
            rotation = finalRotation
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
            isSpinning = false
            let notif = UINotificationFeedbackGenerator()
            notif.notificationOccurred(.success)
            showResult = true
            store.addRecord(categoryId: currentCategory.id,
                            categoryName: currentCategory.name,
                            optionName: picked.name)
        }
    }

    private func pickWeighted(from options: [SpinOption]) -> SpinOption? {
        let total = options.map(\.weight).reduce(0, +)
        guard total > 0 else { return options.randomElement() }
        var r = Int.random(in: 1...total)
        for opt in options {
            r -= opt.weight
            if r <= 0 { return opt }
        }
        return options.last
    }

    /// 计算还需旋转多少度，才能让 target 扇区中心对准顶部指针
    /// 扇区从顶部（0°）开始顺时针排列；顺时针旋转 R° 后，指针指向原来 (360-R)%360° 的位置
    private func alignAngleForOption(_ target: SpinOption, in options: [SpinOption]) -> Double {
        let total = Double(options.map(\.weight).reduce(0, +))
        var cumulative = 0.0
        for opt in options {
            let fraction = Double(opt.weight) / total
            if opt.id == target.id {
                // 扇区中点在顺时针方向上距顶部的度数
                let sectorDeg = (cumulative + fraction / 2) * 360.0
                // 当前轮盘有效旋转角（0~360）
                let currentMod = (rotation.truncatingRemainder(dividingBy: 360) + 360)
                    .truncatingRemainder(dividingBy: 360)
                // 需要再转多少让 sectorDeg 到顶部：(360 - sectorDeg - currentMod) mod 360
                return (360.0 - sectorDeg - currentMod + 3600.0)
                    .truncatingRemainder(dividingBy: 360)
            }
            cumulative += fraction
        }
        return 0
    }

    var emptyOptions: some View {
        VStack(spacing: 16) {
            Text("🎡")
                .font(.system(size: 80))
            Text("No options yet")
                .font(.custom("Chalkboard SE", size: 18))
                .foregroundColor(WarmPalette.text.opacity(0.5))
            Text("Tap ⚙ to add options")
                .font(.custom("Chalkboard SE", size: 14))
                .foregroundColor(WarmPalette.text.opacity(0.35))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 结果弹窗
struct ResultView: View {
    let option: SpinOption
    let categoryName: String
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

                Text(option.name)
                    .font(.custom("Chalkboard SE", size: 38))
                    .foregroundColor(WarmPalette.accent)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 20)
                    .background(WarmPalette.card)
                    .cornerRadius(16)
                    .handDrawnBorder(color: WarmPalette.accent, lineWidth: 2.5, cornerRadius: 16)
                    .shadow(color: WarmPalette.accent.opacity(0.25), radius: 8, x: 3, y: 5)

                HandDrawnButton(title: "Got it!", color: WarmPalette.accent) {
                    dismiss()
                }
                .padding(.horizontal, 48)
            }
            .padding(32)
        }
        .presentationDetents([.medium])
    }
}
