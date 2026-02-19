import SwiftUI

struct ManageView: View {
    let category: SpinCategory
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    @State private var categoryName: String
    @State private var categoryIcon: String
    @State private var showAddOption = false
    @State private var newOptionName = ""
    @State private var newOptionWeight: Double = 1
    @State private var showDeleteConfirm = false

    init(category: SpinCategory) {
        self.category = category
        _categoryName = State(initialValue: category.name)
        _categoryIcon = State(initialValue: category.icon)
    }

    var currentCategory: SpinCategory {
        store.categories.first(where: { $0.id == category.id }) ?? category
    }

    var body: some View {
        NavigationStack {
            ZStack {
                WarmPalette.background.ignoresSafeArea()
                List {
                    // 分类信息
                    Section {
                        HStack {
                            Text(categoryIcon)
                                .font(.system(size: 32))
                            TextField("Category name", text: $categoryName)
                                .font(.custom("Chalkboard SE", size: 16))
                                .foregroundColor(WarmPalette.text)
                        }
                        .listRowBackground(WarmPalette.card)
                    } header: {
                        Text("Category").font(.custom("Chalkboard SE", size: 13))
                    }

                    // 选项列表
                    Section {
                        ForEach(currentCategory.options) { option in
                            OptionRow(option: option, categoryId: currentCategory.id)
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { i in
                                store.deleteOption(id: currentCategory.options[i].id, from: currentCategory.id)
                            }
                        }

                        Button {
                            showAddOption = true
                        } label: {
                            Label("Add Option", systemImage: "plus.circle")
                                .font(.custom("Chalkboard SE", size: 15))
                                .foregroundColor(WarmPalette.accent)
                        }
                        .listRowBackground(WarmPalette.card)
                    } header: {
                        Text("Options (swipe to delete)").font(.custom("Chalkboard SE", size: 13))
                    }

                    // 危险操作
                    Section {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            HStack {
                                Spacer()
                                Text("Delete Category")
                                    .font(.custom("Chalkboard SE", size: 15))
                                Spacer()
                            }
                        }
                        .listRowBackground(Color.red.opacity(0.1))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit \(currentCategory.icon)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var updated = currentCategory
                        updated.name = categoryName
                        updated.icon = categoryIcon
                        store.updateCategory(updated)
                        dismiss()
                    }
                    .foregroundColor(WarmPalette.accent)
                    .font(.custom("Chalkboard SE", size: 16))
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(WarmPalette.text.opacity(0.5))
                }
            }
            .sheet(isPresented: $showAddOption) {
                addOptionSheet
            }
            .alert("Delete Category?", isPresented: $showDeleteConfirm) {
                Button("Delete", role: .destructive) {
                    store.deleteCategory(id: currentCategory.id)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone. All options and history for this category will be deleted.")
            }
        }
    }

    var addOptionSheet: some View {
        NavigationStack {
            ZStack {
                WarmPalette.background.ignoresSafeArea()
                VStack(spacing: 24) {
                    TextField("Option name, e.g. Hot Pot", text: $newOptionName)
                        .font(.custom("Chalkboard SE", size: 16))
                            .padding(12)
                            .background(WarmPalette.card)
                        .cornerRadius(10)
                        .handDrawnBorder(cornerRadius: 10)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Weight")
                                .font(.custom("Chalkboard SE", size: 15))
                                .foregroundColor(WarmPalette.text)
                            Spacer()
                            Text("\(Int(newOptionWeight))")
                                .font(.custom("Chalkboard SE", size: 18))
                                .foregroundColor(WarmPalette.accent)
                        }
                        Slider(value: $newOptionWeight, in: 1...10, step: 1)
                            .tint(WarmPalette.accent)
                        Text("Higher weight = higher chance")
                            .font(.custom("Chalkboard SE", size: 12))
                            .foregroundColor(WarmPalette.text.opacity(0.5))
                    }
                    .padding(16)
                    .background(WarmPalette.card)
                    .cornerRadius(12)
                    .handDrawnBorder(cornerRadius: 12)

                    HandDrawnButton(title: "Add", color: WarmPalette.accent) {
                        guard !newOptionName.isEmpty else { return }
                        store.addOption(to: currentCategory.id, name: newOptionName, weight: Int(newOptionWeight))
                        newOptionName = ""
                        newOptionWeight = 1
                        showAddOption = false
                    }
                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("Add Option")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showAddOption = false }
                        .foregroundColor(WarmPalette.accent)
                }
            }
        }
    }
}

// MARK: - 单行选项
struct OptionRow: View {
    let option: SpinOption
    let categoryId: UUID
    @EnvironmentObject var store: DataStore

    @State private var name: String
    @State private var weight: Double

    init(option: SpinOption, categoryId: UUID) {
        self.option = option
        self.categoryId = categoryId
        _name = State(initialValue: option.name)
        _weight = State(initialValue: Double(option.weight))
    }

    var body: some View {
        VStack(spacing: 6) {
            TextField("Option name", text: $name)
                .font(.custom("Chalkboard SE", size: 15))
                .foregroundColor(WarmPalette.text)
                .onSubmit { saveChanges() }
                .onChange(of: name) { _ in saveChanges() }

            HStack {
                Text("Weight \(Int(weight))")
                    .font(.custom("Chalkboard SE", size: 12))
                    .foregroundColor(WarmPalette.accent)
                Slider(value: $weight, in: 1...10, step: 1)
                    .tint(WarmPalette.accent)
                    .onChange(of: weight) { _ in saveChanges() }
            }
        }
        .padding(.vertical, 4)
        .listRowBackground(WarmPalette.card)
    }

    private func saveChanges() {
        var updated = option
        updated.name = name
        updated.weight = Int(weight)
        store.updateOption(updated, in: categoryId)
    }
}
