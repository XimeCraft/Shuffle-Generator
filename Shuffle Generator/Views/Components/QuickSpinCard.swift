import SwiftUI

struct QuickSpinCard: View {
    @State private var isExpanded = false
    @State private var inputText = ""
    @State private var options: [String] = []
    @State private var navigateToSpin = false
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // 标题行（始终可见）
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
                if !isExpanded { inputFocused = false }
            } label: {
                HStack(spacing: 10) {
                    Text("⚡")
                        .font(.system(size: 18))
                    Text("Quick Spin")
                        .font(.custom("Chalkboard SE", size: 16))
                        .foregroundColor(WarmPalette.text)
                    Spacer()
                    if !options.isEmpty && !isExpanded {
                        Text("\(options.count) options")
                            .font(.custom("Chalkboard SE", size: 12))
                            .foregroundColor(WarmPalette.text.opacity(0.5))
                    }
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(WarmPalette.text.opacity(0.4))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            // 展开内容
            if isExpanded {
                VStack(spacing: 12) {
                    Divider()
                        .background(WarmPalette.text.opacity(0.1))
                        .padding(.horizontal, 16)

                    // 输入框
                    HStack(spacing: 8) {
                        TextField("Add option, press Enter", text: $inputText)
                            .font(.custom("Chalkboard SE", size: 15))
                            .foregroundColor(WarmPalette.text)
                            .focused($inputFocused)
                            .onSubmit { addOption() }

                        Button {
                            addOption()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(inputText.isEmpty
                                    ? WarmPalette.text.opacity(0.2)
                                    : WarmPalette.accent)
                        }
                        .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding(.horizontal, 16)

                    // 选项 Chips
                    if !options.isEmpty {
                        FlowLayout(spacing: 8) {
                            ForEach(options, id: \.self) { opt in
                                OptionChip(text: opt) {
                                    options.removeAll { $0 == opt }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    } else {
                        Text("No options yet — type and press Enter")
                            .font(.custom("Chalkboard SE", size: 13))
                            .foregroundColor(WarmPalette.text.opacity(0.35))
                            .padding(.horizontal, 16)
                    }

                    // 操作按钮
                    HStack(spacing: 12) {
                        if !options.isEmpty {
                            Button {
                                withAnimation { options.removeAll() }
                            } label: {
                                Text("Clear")
                                    .font(.custom("Chalkboard SE", size: 14))
                                    .foregroundColor(WarmPalette.text.opacity(0.5))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(WarmPalette.background)
                                    .cornerRadius(8)
                                    .handDrawnBorder(color: WarmPalette.text.opacity(0.2),
                                                     lineWidth: 1.5, cornerRadius: 8)
                            }
                        }
                        Spacer()
                        NavigationLink(destination: QuickSpinView(optionNames: options)) {
                            HStack(spacing: 6) {
                                Text("✦ 转！✦")
                                    .font(.custom("Chalkboard SE", size: 16))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                            .background(options.count >= 2
                                ? WarmPalette.accent
                                : WarmPalette.text.opacity(0.2))
                            .cornerRadius(10)
                            .handDrawnBorder(color: options.count >= 2
                                ? WarmPalette.accent.opacity(0.8)
                                : Color.clear,
                                             lineWidth: 2, cornerRadius: 10)
                        }
                        .disabled(options.count < 2)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(WarmPalette.card)
        .cornerRadius(14)
        .handDrawnBorder(color: isExpanded ? WarmPalette.accent.opacity(0.5) : WarmPalette.text.opacity(0.4))
        .shadow(color: WarmPalette.text.opacity(0.06), radius: 4, x: 2, y: 3)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isExpanded)
    }

    private func addOption() {
        let trimmed = inputText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !options.contains(trimmed) else {
            inputText = ""
            return
        }
        withAnimation { options.append(trimmed) }
        inputText = ""
    }
}

// MARK: - 选项 Chip
struct OptionChip: View {
    let text: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .font(.custom("Chalkboard SE", size: 14))
                .foregroundColor(WarmPalette.text)
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 13))
                    .foregroundColor(WarmPalette.text.opacity(0.4))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(WarmPalette.background)
        .cornerRadius(20)
        .handDrawnBorder(color: WarmPalette.text.opacity(0.3), lineWidth: 1.5, cornerRadius: 20)
    }
}

// MARK: - 流式布局（chips 自动换行）
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: ProposedViewSize(bounds.size), subviews: subviews)
        for (idx, frame) in result.frames.enumerated() {
            subviews[idx].place(at: CGPoint(x: bounds.minX + frame.minX,
                                            y: bounds.minY + frame.minY),
                                proposal: ProposedViewSize(frame.size))
        }
    }

    private func arrangeSubviews(proposal: ProposedViewSize,
                                  subviews: Subviews) -> (frames: [CGRect], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }

        return (frames, CGSize(width: maxWidth, height: y + rowHeight))
    }
}
