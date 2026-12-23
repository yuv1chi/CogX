import SwiftUI
import SwiftData

struct PuzzleDetailView: View {
    let puzzle: Puzzle

    @Environment(\.modelContext) private var context
    @Query private var saved: [SavedItem]
    @Query(sort: \ActivityRecord.date, order: .reverse) private var records: [ActivityRecord]
    @AppStorage("lastKind") private var lastKind = ""
    @AppStorage("lastID") private var lastID = ""

    @State private var choice: Int?
    @State private var numberText = ""
    @State private var hintsShown = 0
    @State private var solved = false
    @State private var revealed = false
    @State private var wrong = false
    @State private var earnedXP = 0
    @State private var confirmReveal = false
    @FocusState private var numberFocused: Bool

    init(puzzle: Puzzle) {
        self.puzzle = puzzle
    }

    private var isFinished: Bool { solved || revealed }

    var body: some View {
        Page(code: "\(puzzle.kind.name) · \(puzzle.difficultyName)".uppercased(), title: puzzle.title) {
            PaperCard(accent: Theme.orange) {
                BodyText(puzzle.prompt)
                if let stimulus = puzzle.stimulus {
                    DiagramView(diagram: stimulus)
                }
            }
            answerArea
            hintArea
            if isFinished {
                explanation
            } else {
                ActionKey(title: "Check answer", fill: Theme.acid) { check() }
                    .disabled(!hasInput)
                    .opacity(hasInput ? 1 : 0.45)
                ActionKey(title: "Reveal solution", fill: Theme.key) { confirmReveal = true }
            }
            history
        }
        .toolbar {
            BookmarkButton(isSaved: saved.contains { $0.itemID == puzzle.id }) {
                ProgressStore(context: context).toggleSaved(itemID: puzzle.id, kind: .puzzle, in: saved)
            }
        }
        .confirmationDialog("Show the solution? This puzzle will no longer award XP.",
                            isPresented: $confirmReveal, titleVisibility: .visible) {
            Button("Reveal solution") { reveal() }
            Button("Keep thinking", role: .cancel) {}
        }
        .onAppear {
            lastKind = ActivityKind.puzzle.rawValue
            lastID = puzzle.id
        }
    }

    // MARK: Answering

    @ViewBuilder
    private var answerArea: some View {
        switch puzzle.answer {
        case .choice(let options, let correct):
            VStack(spacing: 8) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    OptionRow(index: index, text: option, isSelected: choice == index,
                              mark: isFinished && index == correct ? Theme.acid : nil) {
                        guard !isFinished else { return }
                        choice = index
                        wrong = false
                    }
                }
            }
        case .number(let correct):
            VStack(alignment: .leading, spacing: 6) {
                TextField("Your number", text: $numberText)
                    .keyboardType(.numberPad)
                    .focused($numberFocused)
                    .font(.mono(24, weight: .bold))
                    .padding(12)
                    .background(Theme.card)
                    .overlay(Rectangle().stroke(Theme.ink))
                    .disabled(isFinished)
                    .onChange(of: numberText) { _, _ in wrong = false }
                if isFinished {
                    Tag("Answer: \(String(correct))", color: Theme.teal)
                }
            }
        }
        if wrong {
            Tag("Not yet. Try again, or take a hint.", color: Theme.orange)
        }
    }

    private var hasInput: Bool {
        switch puzzle.answer {
        case .choice: return choice != nil
        case .number: return Int(numberText.trimmingCharacters(in: .whitespaces)) != nil
        }
    }

    private func check() {
        let isCorrect: Bool
        switch puzzle.answer {
        case .choice(_, let correct):
            isCorrect = choice == correct
        case .number(let correct):
            isCorrect = Int(numberText.trimmingCharacters(in: .whitespaces)) == correct
        }
        numberFocused = false
        earnedXP = ProgressStore(context: context)
            .recordPuzzle(puzzle, solved: isCorrect, revealed: false, hintsUsed: hintsShown)
        if isCorrect {
            Haptics.success()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) { solved = true }
        } else {
            Haptics.warning()
            wrong = true
        }
    }

    private func reveal() {
        numberFocused = false
        wrong = false
        ProgressStore(context: context)
            .recordPuzzle(puzzle, solved: false, revealed: true, hintsUsed: hintsShown)
        withAnimation { revealed = true }
    }

    // MARK: Hints and explanation

    private var hintArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<hintsShown, id: \.self) { index in
                PaperCard(accent: Theme.mustard) {
                    Tag("Hint \(index + 1)")
                    BodyText(puzzle.hints[index])
                }
            }
            if !isFinished && hintsShown < puzzle.hints.count {
                ActionKey(title: "Hint \(hintsShown + 1) of \(puzzle.hints.count)", fill: Theme.mustard) {
                    withAnimation { hintsShown += 1 }
                }
            }
        }
    }

    private var explanation: some View {
        VStack(alignment: .leading, spacing: 14) {
            if solved {
                stamp
            }
            Tag("How it works")
            DiagramView(diagram: puzzle.visual)
            PaperCard(accent: Theme.teal) {
                ForEach(Array(puzzle.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.mono(12, weight: .bold))
                            .foregroundStyle(Theme.orange)
                        BodyText(step)
                    }
                }
                Divider()
                Tag("Carry this forward", color: Theme.blue)
                Text(puzzle.takeaway)
                    .font(.system(.body, design: .serif))
                    .italic()
            }
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var stamp: some View {
        Text(earnedXP > 0 ? "SOLVED  +\(earnedXP) XP" : "SOLVED")
            .font(.mono(20, weight: .heavy))
            .foregroundStyle(Theme.orange)
            .padding(10)
            .overlay(Rectangle().stroke(Theme.orange, lineWidth: 3))
            .rotationEffect(.degrees(-6))
            .frame(maxWidth: .infinity)
            .transition(.scale(scale: 2.4).combined(with: .opacity))
    }

    @ViewBuilder
    private var history: some View {
        let attempts = records.filter { $0.itemID == puzzle.id && $0.kind == ActivityKind.puzzle.rawValue }
        if !attempts.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Tag("Previous attempts")
                ForEach(attempts.prefix(5)) { attempt in
                    HStack {
                        Text(attempt.date.formatted(date: .abbreviated, time: .shortened))
                        Spacer()
                        Text(attempt.solved ? "solved" : (attempt.revealed ? "revealed" : "missed"))
                        Text("· \(attempt.hintsUsed) hints")
                    }
                    .font(.mono(11))
                }
            }
        }
    }
}
