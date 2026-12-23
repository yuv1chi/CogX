import Foundation
import SwiftData

/// All writes to the database go through here.
@MainActor
struct ProgressStore {
    let context: ModelContext

    func completeLesson(_ lesson: Lesson) {
        let first = !activities().contains { $0.kind == .lesson && $0.itemID == lesson.id && $0.solved }
        context.insert(ActivityRecord(kind: .lesson, itemID: lesson.id, solved: true,
                                      xp: first ? ProgressEngine.lessonXP : 0))
        save()
    }

    /// Logs a puzzle check or reveal and returns the XP earned.
    @discardableResult
    func recordPuzzle(_ puzzle: Puzzle, solved: Bool, revealed: Bool, hintsUsed: Int) -> Int {
        let history = activities().filter { $0.kind == .puzzle && $0.itemID == puzzle.id }
        // XP is awarded once, and not after the answer has been seen.
        let alreadyFinished = history.contains { $0.isMeaningful }
        var xp = 0
        if solved && !alreadyFinished {
            xp = ProgressEngine.puzzleXP(difficulty: puzzle.difficulty, hintsUsed: hintsUsed)
            if PuzzleLibrary.daily().id == puzzle.id {
                xp += ProgressEngine.dailyBonus
            }
        }
        context.insert(ActivityRecord(kind: .puzzle, itemID: puzzle.id, solved: solved,
                                      revealed: revealed, hintsUsed: hintsUsed, xp: xp))
        save()
        return xp
    }

    func recordMemory(span: Int) {
        let earnedToday = activities().contains {
            $0.kind == .memory && $0.xp > 0 && Calendar.current.isDateInToday($0.date)
        }
        context.insert(ActivityRecord(kind: .memory, itemID: "digit-span", solved: true,
                                      xp: (!earnedToday && span >= 4) ? ProgressEngine.memoryXP : 0,
                                      score: span))
        save()
    }

    func toggleSaved(itemID: String, kind: ActivityKind, in saved: [SavedItem]) {
        let matches = saved.filter { $0.itemID == itemID && $0.kind == kind.rawValue }
        if matches.isEmpty {
            context.insert(SavedItem(itemID: itemID, kind: kind))
        } else {
            matches.forEach { context.delete($0) }
        }
        save()
    }

    func addNote(_ text: String) {
        context.insert(NoteEntry(text: text))
        save()
    }

    func delete(_ note: NoteEntry) {
        context.delete(note)
        save()
    }

    func eraseEverything() {
        fetch(ActivityRecord.self).forEach { context.delete($0) }
        fetch(SavedItem.self).forEach { context.delete($0) }
        fetch(NoteEntry.self).forEach { context.delete($0) }
        save()
    }

    private func activities() -> [Activity] {
        fetch(ActivityRecord.self).map(\.snapshot)
    }

    private func fetch<T: PersistentModel>(_ type: T.Type) -> [T] {
        do {
            return try context.fetch(FetchDescriptor<T>())
        } catch {
            print("CogX fetch failed: \(error)")
            return []
        }
    }

    private func save() {
        do {
            try context.save()
        } catch {
            print("CogX save failed: \(error)")
        }
    }
}
