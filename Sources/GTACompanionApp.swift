import SwiftUI
import SwiftData

@main
struct GTACompanionApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [ChecklistEntry.self, FitOutfit.self, FieldRecord.self, MapBookmark.self])
    }
}
