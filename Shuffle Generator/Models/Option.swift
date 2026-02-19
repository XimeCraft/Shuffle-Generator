import Foundation

struct SpinOption: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var weight: Int = 1
    var categoryId: UUID
}
