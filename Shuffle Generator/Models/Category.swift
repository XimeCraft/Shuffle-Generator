import Foundation

struct SpinCategory: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var icon: String
    var createdAt: Date = Date()
    var options: [SpinOption]
}
