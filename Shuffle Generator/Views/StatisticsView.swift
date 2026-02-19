import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var store: DataStore
    @State private var selectedCategoryId: UUID? = nil
    @State private var showClearConfirm = false

    var filteredRecords: [SpinRecord] {
        guard let id = selectedCategoryId else { return store.records }
        return store.records.filter { $0.categoryId == id }
    }

    var optionCounts: [(name: String, count: Int)] {
        var counts: [String: Int] = [:]
        filteredRecords.forEach { counts[$0.optionName, default: 0] += 1 }
        return counts.map { ($0.key, $0.value) }.sorted { $0.count > $1.count }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                WarmPalette.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // 分类筛选
                        categoryFilter

                        // 总次数卡片
                        totalCard

                        // 排行榜
                        if !optionCounts.isEmpty {
                            rankingSection
                        }

                        // 历史记录
                        if !filteredRecords.isEmpty {
                            historySection
                        }

                        if store.records.isEmpty {
                            emptyState
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Stats")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !store.records.isEmpty {
                        Button {
                            showClearConfirm = true
                        } label: {
                            Text("Clear")
                                .font(.custom("Chalkboard SE", size: 15))
                                .foregroundColor(.red.opacity(0.7))
                        }
                    }
                }
            }
            .alert("Clear all history?", isPresented: $showClearConfirm) {
                Button("Clear", role: .destructive) { store.clearRecords() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                filterChip(label: "All", id: nil)
                ForEach(store.categories) { cat in
                    filterChip(label: cat.icon + " " + cat.name, id: cat.id)
                }
            }
            .padding(.horizontal, 4)
        }
    }

    func filterChip(label: String, id: UUID?) -> some View {
        let selected = selectedCategoryId == id
        return Button {
            selectedCategoryId = id
        } label: {
            Text(label)
                .font(.custom("Chalkboard SE", size: 14))
                .foregroundColor(selected ? .white : WarmPalette.text)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(selected ? WarmPalette.accent : WarmPalette.card)
                .cornerRadius(20)
                .handDrawnBorder(color: selected ? WarmPalette.accent : WarmPalette.text.opacity(0.3), lineWidth: 1.5, cornerRadius: 20)
        }
    }

    var totalCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Spins")
                    .font(.custom("Chalkboard SE", size: 14))
                    .foregroundColor(WarmPalette.text.opacity(0.6))
                Text("\(filteredRecords.count)")
                    .font(.custom("Chalkboard SE", size: 40))
                    .foregroundColor(WarmPalette.accent)
            }
            Spacer()
            Text("🎡")
                .font(.system(size: 48))
        }
        .padding(20)
        .background(WarmPalette.card)
        .cornerRadius(14)
        .handDrawnBorder()
    }

    var rankingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📊 Rankings")
                .font(.custom("Chalkboard SE", size: 17))
                .foregroundColor(WarmPalette.text)

            let maxCount = optionCounts.first?.count ?? 1
            ForEach(Array(optionCounts.prefix(8).enumerated()), id: \.offset) { idx, item in
                HStack(spacing: 10) {
                    Text("\(idx + 1)")
                        .font(.custom("Chalkboard SE", size: 13))
                        .foregroundColor(WarmPalette.text.opacity(0.5))
                        .frame(width: 20)

                    Text(item.name)
                        .font(.custom("Chalkboard SE", size: 15))
                        .foregroundColor(WarmPalette.text)
                        .lineLimit(1)
                        .frame(width: 70, alignment: .leading)

                    GeometryReader { geo in
                        let barW = geo.size.width * CGFloat(item.count) / CGFloat(max(maxCount, 1))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(WarmPalette.wheelColors[idx % WarmPalette.wheelColors.count])
                            .frame(width: max(barW, 8))
                    }
                    .frame(height: 20)

                    Text("\(item.count)")
                        .font(.custom("Chalkboard SE", size: 13))
                        .foregroundColor(WarmPalette.accent)
                        .frame(width: 28, alignment: .trailing)
                }
            }
        }
        .padding(20)
        .background(WarmPalette.card)
        .cornerRadius(14)
        .handDrawnBorder()
    }

    var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🕐 History")
                .font(.custom("Chalkboard SE", size: 17))
                .foregroundColor(WarmPalette.text)

            ForEach(filteredRecords.prefix(20)) { record in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(record.optionName)
                            .font(.custom("Chalkboard SE", size: 15))
                            .foregroundColor(WarmPalette.text)
                        Text(record.categoryName)
                            .font(.custom("Chalkboard SE", size: 12))
                            .foregroundColor(WarmPalette.text.opacity(0.5))
                    }
                    Spacer()
                    Text(record.date.formatted(date: .omitted, time: .shortened))
                        .font(.custom("Chalkboard SE", size: 12))
                        .foregroundColor(WarmPalette.text.opacity(0.4))
                }
                .padding(.vertical, 4)

                if record.id != filteredRecords.prefix(20).last?.id {
                    Divider().background(WarmPalette.text.opacity(0.1))
                }
            }
        }
        .padding(20)
        .background(WarmPalette.card)
        .cornerRadius(14)
        .handDrawnBorder()
    }

    var emptyState: some View {
        VStack(spacing: 16) {
            Text("📭")
                .font(.system(size: 60))
            Text("No records yet")
                .font(.custom("Chalkboard SE", size: 18))
                .foregroundColor(WarmPalette.text.opacity(0.5))
            Text("Spin the wheel to start tracking")
                .font(.custom("Chalkboard SE", size: 14))
                .foregroundColor(WarmPalette.text.opacity(0.35))
        }
        .padding(.top, 60)
    }
}
