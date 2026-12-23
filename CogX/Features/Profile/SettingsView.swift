import SwiftUI
import SwiftData

struct SettingsView: View {
    let storageFailed: Bool

    @Environment(\.modelContext) private var context
    @AppStorage("hapticsOn") private var hapticsOn = true
    @AppStorage("goal") private var goal = ""
    @AppStorage("lastKind") private var lastKind = ""
    @AppStorage("lastID") private var lastID = ""
    @State private var confirmErase = false

    init(storageFailed: Bool) {
        self.storageFailed = storageFailed
    }

    var body: some View {
        Page(code: "COGX / SYSTEM", title: "Settings") {
            if storageFailed {
                Tag("Storage unavailable. Progress will not be kept after closing.", color: Theme.orange)
            }
            PaperCard {
                Toggle("Haptic feedback", isOn: $hapticsOn)
                    .tint(Theme.teal)
            }
            PaperCard(accent: Theme.blue) {
                Tag("About")
                BodyText("CogX helps you practise reasoning, knowledge and communication. It does not measure or promise to raise IQ. All data stays on this device.")
            }
            ActionKey(title: "Erase all progress", fill: Theme.key) { confirmErase = true }
        }
        .confirmationDialog("Erase progress, saved items, notes and your goal?",
                            isPresented: $confirmErase, titleVisibility: .visible) {
            Button("Erase everything", role: .destructive) {
                ProgressStore(context: context).eraseEverything()
                goal = ""
                lastKind = ""
                lastID = ""
            }
        }
    }
}
