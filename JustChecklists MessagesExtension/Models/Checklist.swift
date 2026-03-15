import Foundation

struct Checklist: Equatable {
    var title: String
    var items: [ChecklistItem]

    var completedCount: Int { items.filter(\.isCompleted).count }
    var totalCount: Int { items.count }
    var summary: String { "\(title) \(completedCount)/\(totalCount)" }
}
