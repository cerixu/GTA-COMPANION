import Foundation
import SwiftData

@Model
final class ChecklistEntry {
    @Attribute(.unique) var id: String
    var title: String
    var category: String
    var isCompleted: Bool
    var isVerified: Bool
    var chapter: Int?
    var notes: String

    init(
        id: String = UUID().uuidString,
        title: String,
        category: String,
        isCompleted: Bool = false,
        isVerified: Bool = false,
        chapter: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.isCompleted = isCompleted
        self.isVerified = isVerified
        self.chapter = chapter
        self.notes = notes
    }
}
