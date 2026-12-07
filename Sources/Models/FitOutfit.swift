import Foundation
import SwiftData

@Model
final class FitOutfit {
    @Attribute(.unique) var id: String
    var name: String
    var character: String
    var style: String
    var top: String
    var bottom: String
    var shoes: String
    var accessory: String
    var hairstyle: String
    var notes: String
    var imageData: Data?
    var isPublic: Bool
    var isFavorite: Bool = false
    var createdAt: Date

    init(id: String = UUID().uuidString, name: String, character: String, style: String,
         top: String, bottom: String, shoes: String, accessory: String,
         hairstyle: String, notes: String = "", imageData: Data? = nil, isPublic: Bool = false, isFavorite: Bool = false, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.character = character
        self.style = style
        self.top = top
        self.bottom = bottom
        self.shoes = shoes
        self.accessory = accessory
        self.hairstyle = hairstyle
        self.notes = notes
        self.imageData = imageData
        self.isPublic = isPublic
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }
}
