import SwiftUI
import SwiftData

/// Forward digit span: watch the digits, then type them back. One more digit each round.
struct MemoryExerciseView: View {
    private enum Phase {
        case ready, showing, answering, over
    }

    @Environment(\.modelContext) private var context
    @State private var phase: Phase = .ready
    @State private var digits: [Int] = []
    @State private var shown = ""
    @State private var entry: [Int] = []
    @State private var best = 0
    @State private var playback: Task<Void, Never>?

    private let startLength = 3

    var body: some View {
        Page(code: "MEMORY / SEQUENCE", title: "Digit span") {
            BodyText("Watch each digit, then enter them in the same order. This measures performance on this exercise today, nothing more.")
            ScreenPanel {
                VStack(spacing: 8) {
                    Text(display)
                        .font(.mono(44, weight: .light))
                        .foregroundStyle(Theme.acid)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .frame(height: 70)
                    Text("BEST THIS SESSION: \(best)")
                        .font(.mono(10))
                }
            }
            switch phase {
            case .ready:
                ActionKey(title: "Start") { start(length: startLength) }
            case .showing:
                Tag("Watch")
            case .answering:
                keypad
            case .over:
                Tag("Sequence was \(digits.map(String.init).joined(separator: " "))", color: Theme.orange)
                ActionKey(title: "Run again") { start(length: startLength) }
            }
        }
        .onDisappear {
            playback?.cancel()
            if phase == .showing || phase == .answering {
                finish()
                phase = .ready
            }
        }
    }

    private var display: String {
        switch phase {
        case .ready: return "---"
        case .showing: return shown
        case .answering:
            return entry.map(String.init).joined() + String(repeating: "·", count: max(digits.count - entry.count, 0))
        case .over: return "END"
        }
    }

    private var keypad: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
            ForEach([1, 2, 3, 4, 5, 6, 7, 8, 9, 0], id: \.self) { number in
                Button {
                    press(number)
                } label: {
                    Text("\(number)")
                        .font(.mono(22, weight: .bold))
                        .frame(maxWidth: .infinity, minHeight: 50)
                }
                .buttonStyle(KeyButtonStyle())
            }
        }
    }

    private func start(length: Int) {
        playback?.cancel()
        digits = (0..<length).map { _ in Int.random(in: 0...9) }
        entry = []
        shown = ""
        phase = .showing
        playback = Task { @MainActor in
            for digit in digits {
                try? await Task.sleep(for: .milliseconds(300))
                if Task.isCancelled { return }
                shown = String(digit)
                try? await Task.sleep(for: .milliseconds(700))
                if Task.isCancelled { return }
                shown = ""
            }
            phase = .answering
        }
    }

    private func press(_ number: Int) {
        guard phase == .answering else { return }
        Haptics.tap()
        entry.append(number)
        guard entry.count == digits.count else { return }
        if entry == digits {
            Haptics.success()
            best = max(best, digits.count)
            start(length: digits.count + 1)
        } else {
            Haptics.warning()
            finish()
        }
    }

    private func finish() {
        phase = .over
        ProgressStore(context: context).recordMemory(span: best)
    }
}
