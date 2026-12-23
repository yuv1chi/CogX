import SwiftUI
import SwiftData

@main
struct CogXApp: App {
    private let container: ModelContainer
    private let storageFailed: Bool

    init() {
        let schema = Schema([ActivityRecord.self, SavedItem.self, NoteEntry.self])
        do {
            container = try ModelContainer(for: schema)
            storageFailed = false
        } catch {
            // Keep the app usable if the store cannot be opened. Settings shows a warning.
            let memoryOnly = ModelConfiguration(isStoredInMemoryOnly: true)
            do {
                container = try ModelContainer(for: schema, configurations: [memoryOnly])
                storageFailed = true
            } catch {
                fatalError("Could not create any data store: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView(storageFailed: storageFailed)
                .preferredColorScheme(.light)
                .tint(Theme.blue)
        }
        .modelContainer(container)
    }
}
