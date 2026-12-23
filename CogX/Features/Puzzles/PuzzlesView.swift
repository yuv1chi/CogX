import SwiftUI
import SwiftData

struct PuzzlesView: View {
    @Query private var records: [ActivityRecord]

    var body: some View {
        let engine = ProgressEngine(activities: records.map(\.snapshot))
        Page(code: "COGX / LAB 03", title: "Training lab") {
            NavigationLink {
                MemoryExerciseView()
            } label: {
                PaperCard(accent: Theme.magenta) {
                    Tag("Memory · interactive", color: Theme.magenta)
                    Text("Digit span")
                        .font(.system(.headline, design: .serif))
                    Tag(engine.bestMemorySpan > 0 ? "Best: \(engine.bestMemorySpan) digits" : "Not run yet")
                }
            }
            .buttonStyle(.plain)

            ForEach(PuzzleKind.allCases) { kind in
                VStack(alignment: .leading, spacing: 10) {
                    Tag(kind.name)
                    ForEach(PuzzleLibrary.all.filter { $0.kind == kind }) { puzzle in
                        NavigationLink {
                            PuzzleDetailView(puzzle: puzzle)
                        } label: {
                            PuzzleRow(puzzle: puzzle, status: status(of: puzzle, engine: engine))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func status(of puzzle: Puzzle, engine: ProgressEngine) -> String {
        if engine.solvedPuzzleIDs.contains(puzzle.id) { return "Solved" }
        if engine.revealedPuzzleIDs.contains(puzzle.id) { return "Studied" }
        return "Open"
    }
}

struct PuzzleRow: View {
    let puzzle: Puzzle
    let status: String

    var body: some View {
        PaperCard(accent: status == "Solved" ? Theme.teal : Theme.orange) {
            Text(puzzle.title)
                .font(.system(.headline, design: .serif))
            HStack {
                Tag("\(puzzle.difficultyName) · \(status)")
                Spacer()
                HStack(spacing: 3) {
                    ForEach(1...3, id: \.self) { level in
                        Rectangle()
                            .fill(level <= puzzle.difficulty ? Theme.ink : Theme.chassis)
                            .frame(width: 7, height: 14)
                    }
                }
                .accessibilityHidden(true)
            }
        }
    }
}
