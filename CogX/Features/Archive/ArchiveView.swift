import SwiftUI
import SwiftData

struct ArchiveView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedItem.date, order: .reverse) private var saved: [SavedItem]
    @Query(sort: \NoteEntry.date, order: .reverse) private var notes: [NoteEntry]
    @State private var draft = ""
    @FocusState private var writing: Bool

    var body: some View {
        Page(code: "COGX / ARCHIVE 04", title: "Your archive") {
            composer
            savedSection
            notesSection
        }
    }

    private var trimmed: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var composer: some View {
        PaperCard(accent: Theme.blue) {
            Tag("New reflection", color: Theme.blue)
            TextField("An idea, a question, something you noticed", text: $draft, axis: .vertical)
                .lineLimit(3...8)
                .focused($writing)
            ActionKey(title: "File it", fill: Theme.acid) {
                ProgressStore(context: context).addNote(trimmed)
                draft = ""
                writing = false
            }
            .disabled(trimmed.isEmpty)
            .opacity(trimmed.isEmpty ? 0.45 : 1)
        }
    }

    private var savedSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Tag("Saved concepts and puzzles")
            if saved.isEmpty {
                BodyText("Tap the bookmark on any lesson or puzzle to keep it here.")
                    .foregroundStyle(Theme.grey)
            }
            ForEach(saved) { item in
                savedRow(item)
            }
        }
    }

    @ViewBuilder
    private func savedRow(_ item: SavedItem) -> some View {
        if let lesson = LessonLibrary.lesson(id: item.itemID), item.kind == ActivityKind.lesson.rawValue {
            NavigationLink {
                LessonView(lesson: lesson)
            } label: {
                entry(tag: "Lesson", title: lesson.title, detail: lesson.takeaway)
            }
            .buttonStyle(.plain)
        } else if let puzzle = PuzzleLibrary.puzzle(id: item.itemID), item.kind == ActivityKind.puzzle.rawValue {
            NavigationLink {
                PuzzleDetailView(puzzle: puzzle)
            } label: {
                entry(tag: "Puzzle", title: puzzle.title, detail: puzzle.difficultyName)
            }
            .buttonStyle(.plain)
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Tag("Reflections")
            ForEach(notes) { note in
                PaperCard(accent: Theme.magenta) {
                    Tag(note.date.formatted(date: .abbreviated, time: .shortened))
                    BodyText(note.text)
                    Button("Delete", role: .destructive) {
                        ProgressStore(context: context).delete(note)
                    }
                    .font(.mono(11))
                }
            }
        }
    }

    private func entry(tag: String, title: String, detail: String) -> some View {
        PaperCard(accent: Theme.teal) {
            Tag(tag)
            Text(title)
                .font(.system(.headline, design: .serif))
            Text(detail)
                .font(.system(.footnote))
                .foregroundStyle(Theme.grey)
                .multilineTextAlignment(.leading)
        }
    }
}
