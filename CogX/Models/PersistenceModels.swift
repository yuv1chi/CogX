import Foundation
import SwiftData

enum ActivityKind: String {
    case lesson, puzzle, memory
}

/// One thing the user did. All statistics are derived from these records.
@Model
final class ActivityRecord {
    var kind: String = ""
    var itemID: String = ""
    var date: Date = Date()
    /// Correct answer, completed lesson, or finished memory run.
    var solved: Bool = false
    var revealed: Bool = false
    var hintsUsed: Int = 0
    var xp: Int = 0
    /// Longest sequence recalled, for memory runs only.
    var score: Int = 0

    init(kind: ActivityKind, itemID: String, date: Date = Date(), solved: Bool,
         revealed: Bool = false, hintsUsed: Int = 0, xp: Int = 0, score: Int = 0) {
        self.kind = kind.rawValue
        self.itemID = itemID
        self.date = date
        self.solved = solved
        self.revealed = revealed
        self.hintsUsed = hintsUsed
        self.xp = xp
        self.score = score
    }

    var snapshot: Activity {
        Activity(kind: ActivityKind(rawValue: kind) ?? .puzzle, itemID: itemID, date: date,
                 solved: solved, revealed: revealed, hintsUsed: hintsUsed, xp: xp, score: score)
    }
}

@Model
final class SavedItem {
    var itemID: String = ""
    var kind: String = ""
    var date: Date = Date()

    init(itemID: String, kind: ActivityKind, date: Date = Date()) {
        self.itemID = itemID
        self.kind = kind.rawValue
        self.date = date
    }
}

@Model
final class NoteEntry {
    var text: String = ""
    var date: Date = Date()

    init(text: String, date: Date = Date()) {
        self.text = text
        self.date = date
    }
}
