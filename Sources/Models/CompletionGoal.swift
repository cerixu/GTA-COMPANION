import Foundation
import SwiftData

@Model
final class CompletionGoal {
    @Attribute(.unique) var id: String
    var title: String
    var category: String
    var currentValue: Int
    var targetValue: Int
    var unit: String
    var details: String
    var createdAt: Date

    init(
        id: String,
        title: String,
        category: String,
        currentValue: Int = 0,
        targetValue: Int,
        unit: String = "szt.",
        details: String = "",
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.currentValue = currentValue
        self.targetValue = targetValue
        self.unit = unit
        self.details = details
        self.createdAt = createdAt
    }

    var progress: Double {
        guard targetValue > 0 else { return 0 }
        return min(1, max(0, Double(currentValue) / Double(targetValue)))
    }

    var isComplete: Bool { currentValue >= targetValue }
}
