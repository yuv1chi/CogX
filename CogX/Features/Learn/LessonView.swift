import SwiftUI
import SwiftData

/// The eight-part lesson, unfolded one sheet at a time.
struct LessonView: View {
    let lesson: Lesson

    @Environment(\.modelContext) private var context
    @Query private var saved: [SavedItem]
    @AppStorage("lastKind") private var lastKind = ""
    @AppStorage("lastID") private var lastID = ""
    @State private var sheet = 0
    @State private var exerciseChoice: Int?
    @State private var checkChoice: Int?
    @State private var finished = false

    private let titles = ["Introduction", "The concept", "Demonstration", "In the world",
                          "Exercise", "Apply it", "Knowledge check", "Takeaway"]

    init(lesson: Lesson) {
        self.lesson = lesson
    }

    var body: some View {
        Page(code: lesson.category.name.uppercased(), title: lesson.title) {
            progressStrip
            PaperCard(accent: Theme.blue) {
                Tag("\(sheet + 1) of \(titles.count) · \(titles[sheet])", color: Theme.blue)
                sheetContent
            }
            .id(sheet)
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .opacity))
            controls
        }
        .toolbar {
            BookmarkButton(isSaved: saved.contains { $0.itemID == lesson.id }) {
                ProgressStore(context: context).toggleSaved(itemID: lesson.id, kind: .lesson, in: saved)
            }
        }
        .onAppear {
            lastKind = ActivityKind.lesson.rawValue
            lastID = lesson.id
        }
    }

    private var progressStrip: some View {
        HStack(spacing: 4) {
            ForEach(titles.indices, id: \.self) { index in
                Rectangle()
                    .fill(index <= sheet ? Theme.orange : Theme.chassis)
                    .frame(height: 6)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var sheetContent: some View {
        switch sheet {
        case 0: BodyText(lesson.introduction)
        case 1: BodyText(lesson.concept)
        case 2: DiagramView(diagram: lesson.demonstration)
        case 3: BodyText(lesson.example)
        case 4: QuestionView(question: lesson.exercise, choice: $exerciseChoice)
        case 5: BodyText(lesson.application)
        case 6: QuestionView(question: lesson.check, choice: $checkChoice)
        default:
            Text(lesson.takeaway)
                .font(.system(.title2, design: .serif, weight: .semibold))
        }
    }

    private var controls: some View {
        VStack(spacing: 8) {
            if sheet < titles.count - 1 {
                ActionKey(title: "Unfold next") { move(by: 1) }
            } else if finished {
                Tag("Filed. Lesson complete.", color: Theme.teal)
                    .frame(maxWidth: .infinity)
            } else {
                ActionKey(title: "Complete lesson", fill: Theme.acid) {
                    ProgressStore(context: context).completeLesson(lesson)
                    Haptics.success()
                    finished = true
                }
            }
            if sheet > 0 {
                ActionKey(title: "Back", fill: Theme.key) { move(by: -1) }
            }
        }
    }

    private func move(by step: Int) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            sheet = min(max(sheet + step, 0), titles.count - 1)
        }
    }
}

struct QuestionView: View {
    let question: Question
    @Binding var choice: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            BodyText(question.prompt)
            ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                OptionRow(index: index, text: option, isSelected: choice == index, mark: mark(for: index)) {
                    choice = index
                }
            }
            if let picked = choice {
                Tag(picked == question.answer ? "Correct" : "Not quite. The answer is marked.",
                    color: picked == question.answer ? Theme.teal : Theme.orange)
                BodyText(question.explanation)
            }
        }
    }

    private func mark(for index: Int) -> Color? {
        guard let picked = choice else { return nil }
        if index == question.answer { return Theme.acid }
        return index == picked ? Theme.orange : nil
    }
}
