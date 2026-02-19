import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAddCategory = false
    @State private var newName = ""
    @State private var newIcon = "🎯"

    var body: some View {
        NavigationStack {
            ZStack {
                WarmPalette.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        // 临时转盘卡片（始终在顶部）
                        QuickSpinCard()

                        if store.categories.isEmpty {
                            emptyState
                        } else {
                            ForEach(store.categories) { category in
                                NavigationLink(destination: SpinWheelView(category: category)) {
                                    CategoryCard(category: category)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.deleteCategory(id: category.id)
                                    } label: {
                                        Label("Delete Category", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("My Wheels")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddCategory = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(WarmPalette.accent)
                    }
                }
            }
            .sheet(isPresented: $showAddCategory) {
                addCategorySheet
            }
        }
    }

    var emptyState: some View {
        VStack(spacing: 20) {
            Text("🎡")
                .font(.system(size: 72))
            Text("No wheels yet")
                .font(.custom("Chalkboard SE", size: 20))
                .foregroundColor(WarmPalette.text.opacity(0.6))
            Text("Tap + to create your first wheel!")
                .font(.custom("Chalkboard SE", size: 14))
                .foregroundColor(WarmPalette.text.opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 80)
    }

    var addCategorySheet: some View {
        NavigationStack {
            ZStack {
                WarmPalette.background.ignoresSafeArea()
                VStack(spacing: 24) {
                    Text(newIcon)
                        .font(.system(size: 64))

                    // Emoji 快选
                    let emojis = ["🍜","🎮","🎬","📚","✈️","🏃","🎵","🛒","💪","😴"]
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(emojis, id: \.self) { emoji in
                            Button(emoji) { newIcon = emoji }
                                .font(.system(size: 28))
                                .frame(width: 48, height: 48)
                                .background(newIcon == emoji ? WarmPalette.accent.opacity(0.2) : WarmPalette.card)
                                .cornerRadius(10)
                                .handDrawnBorder(color: newIcon == emoji ? WarmPalette.accent : WarmPalette.text.opacity(0.3), cornerRadius: 10)
                        }
                    }

                    TextField("Category name, e.g. Lunch Today", text: $newName)
                        .font(.custom("Chalkboard SE", size: 16))
                        .padding(12)
                        .background(WarmPalette.card)
                        .cornerRadius(10)
                        .handDrawnBorder(cornerRadius: 10)

                    HandDrawnButton(title: "Create", color: WarmPalette.accent) {
                        guard !newName.isEmpty else { return }
                        store.addCategory(name: newName, icon: newIcon)
                        newName = ""
                        newIcon = "🎯"
                        showAddCategory = false
                    }
                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("New Wheel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showAddCategory = false }
                        .foregroundColor(WarmPalette.accent)
                }
            }
        }
    }
}
