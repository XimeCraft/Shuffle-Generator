import Foundation

struct SpinRecord: Identifiable, Codable {
    var id: UUID = UUID()
    var categoryId: UUID
    var categoryName: String
    var optionName: String
    var date: Date = Date()
}
