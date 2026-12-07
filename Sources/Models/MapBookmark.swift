import Foundation
import SwiftData

@Model
final class MapBookmark {
    @Attribute(.unique) var id: String
    var landmarkID: String
    var title: String
    var category: String
    var x: Double
    var y: Double
    var isVisited: Bool
    var notes: String
    var createdAt: Date

    init(
        id: String,
        landmarkID: String,
        title: String,
        category: String,
        x: Double,
        y: Double,
        isVisited: Bool = false,
        notes: String = "",
        createdAt: Date = .now
    ) {
        self.id = id
        self.landmarkID = landmarkID
        self.title = title
        self.category = category
        self.x = x
        self.y = y
        self.isVisited = isVisited
        self.notes = notes
        self.createdAt = createdAt
    }
}
