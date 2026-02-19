import Foundation
import Combine

class DataStore: ObservableObject {
    static let shared = DataStore()

    @Published var categories: [SpinCategory] = []
    @Published var records: [SpinRecord] = []

    private let categoriesKey = "spinpicker_categories"
    private let recordsKey = "spinpicker_records"

    init() {
        load()
        if categories.isEmpty {
            seedSampleData()
        }
    }

    // MARK: - Category CRUD

    func addCategory(name: String, icon: String) {
        let cat = SpinCategory(name: name, icon: icon, options: [])
        categories.append(cat)
        save()
    }

    func updateCategory(_ category: SpinCategory) {
        if let idx = categories.firstIndex(where: { $0.id == category.id }) {
            categories[idx] = category
            save()
        }
    }

    func deleteCategory(id: UUID) {
        categories.removeAll { $0.id == id }
        records.removeAll { $0.categoryId == id }
        save()
    }

    // MARK: - Option CRUD

    func addOption(to categoryId: UUID, name: String, weight: Int = 1) {
        guard let idx = categories.firstIndex(where: { $0.id == categoryId }) else { return }
        let option = SpinOption(name: name, weight: weight, categoryId: categoryId)
        categories[idx].options.append(option)
        save()
    }

    func updateOption(_ option: SpinOption, in categoryId: UUID) {
        guard let catIdx = categories.firstIndex(where: { $0.id == categoryId }),
              let optIdx = categories[catIdx].options.firstIndex(where: { $0.id == option.id }) else { return }
        categories[catIdx].options[optIdx] = option
        save()
    }

    func deleteOption(id: UUID, from categoryId: UUID) {
        guard let catIdx = categories.firstIndex(where: { $0.id == categoryId }) else { return }
        categories[catIdx].options.removeAll { $0.id == id }
        save()
    }

    // MARK: - Records

    func addRecord(categoryId: UUID, categoryName: String, optionName: String) {
        let record = SpinRecord(categoryId: categoryId, categoryName: categoryName, optionName: optionName)
        records.insert(record, at: 0)
        save()
    }

    func clearRecords() {
        records.removeAll()
        save()
    }

    // MARK: - Persistence

    private func save() {
        if let data = try? JSONEncoder().encode(categories) {
            UserDefaults.standard.set(data, forKey: categoriesKey)
        }
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: recordsKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: categoriesKey),
           let cats = try? JSONDecoder().decode([SpinCategory].self, from: data) {
            categories = cats
        }
        if let data = UserDefaults.standard.data(forKey: recordsKey),
           let recs = try? JSONDecoder().decode([SpinRecord].self, from: data) {
            records = recs
        }
    }

    private func seedSampleData() {
        let food = SpinCategory(
            name: "今天吃什么",
            icon: "🍜",
            options: [
                SpinOption(name: "火锅", weight: 3, categoryId: UUID()),
                SpinOption(name: "寿司", weight: 2, categoryId: UUID()),
                SpinOption(name: "披萨", weight: 1, categoryId: UUID()),
                SpinOption(name: "沙拉", weight: 1, categoryId: UUID()),
            ]
        )
        let weekend = SpinCategory(
            name: "周末干嘛",
            icon: "🎮",
            options: [
                SpinOption(name: "看电影", weight: 2, categoryId: UUID()),
                SpinOption(name: "打游戏", weight: 2, categoryId: UUID()),
                SpinOption(name: "读书", weight: 1, categoryId: UUID()),
                SpinOption(name: "出去逛逛", weight: 3, categoryId: UUID()),
            ]
        )
        categories = [food, weekend]
        save()
    }
}
