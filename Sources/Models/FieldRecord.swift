import Foundation
import SwiftData

@Model
final class FieldRecord {
    @Attribute(.unique) var id: String
    var kind: String
    var title: String
    var subtitle: String
    var notes: String
    var isCompleted: Bool
    var createdAt: Date

    init(id: String = UUID().uuidString, kind: String, title: String, subtitle: String = "", notes: String = "", isCompleted: Bool = false, createdAt: Date = .now) {
        self.id = id
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.notes = notes
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}
