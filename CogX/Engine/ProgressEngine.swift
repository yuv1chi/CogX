import Foundation

/// Plain value copy of an activity, so the rules can be tested without a database.
struct Activity {
    let kind: ActivityKind
    let itemID: String
    let date: Date
    let solved: Bool
    var revealed: Bool = false
    var hintsUsed: Int = 0
    var xp: Int = 0
    var score: Int = 0

    /// A wrong guess is logged but does not count towards streaks or missions.
    var isMeaningful: Bool { solved || revealed }
}

struct Rank {
    let name: String
    let threshold: Int

    static let all: [Rank] = [
        Rank(name: "Observer", threshold: 0),
        Rank(name: "Analyst", threshold: 100),
        Rank(name: "Strategist", threshold: 250),
        Rank(name: "Scholar", threshold: 450),
        Rank(name: "Architect", threshold: 650),
        Rank(name: "Polymath", threshold: 850)
    ]
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let unlocked: Bool
}

struct ProgressEngine {
    let activities: [Activity]
    var calendar: Calendar = .current
    var now: Date = Date()

    // MARK: XP and rank

    var totalXP: Int { activities.reduce(0) { $0 + $1.xp } }

    var rank: Rank { Rank.all.last { totalXP >= $0.threshold } ?? Rank.all[0] }

    var nextRank: Rank? { Rank.all.first { $0.threshold > totalXP } }

    var rankProgress: Double {
        guard let next = nextRank else { return 1 }
        return Double(totalXP - rank.threshold) / Double(next.threshold - rank.threshold)
    }

    static func puzzleXP(difficulty: Int, hintsUsed: Int) -> Int {
        max(5, difficulty * 15 - hintsUsed * 5)
    }

    static let lessonXP = 20
    static let memoryXP = 10
    static let dailyBonus = 10

    // MARK: Completion

    var solvedPuzzleIDs: Set<String> {
        Set(activities.filter { $0.kind == .puzzle && $0.solved }.map(\.itemID))
    }

    var revealedPuzzleIDs: Set<String> {
        Set(activities.filter { $0.kind == .puzzle && $0.revealed }.map(\.itemID))
    }

    var completedLessonIDs: Set<String> {
        Set(activities.filter { $0.kind == .lesson && $0.solved }.map(\.itemID))
    }

    var bestMemorySpan: Int {
        activities.filter { $0.kind == .memory }.map(\.score).max() ?? 0
    }

    /// Share of puzzles finished without seeing the answer, among those finished either way.
    var solveRate: Double? {
        let finished = solvedPuzzleIDs.union(revealedPuzzleIDs)
        guard !finished.isEmpty else { return nil }
        return Double(solvedPuzzleIDs.count) / Double(finished.count)
    }

    // MARK: Days

    private var activeDays: Set<Date> {
        Set(activities.filter(\.isMeaningful).map { calendar.startOfDay(for: $0.date) })
    }

    /// Consecutive active days ending today, or yesterday if today has no activity yet.
    var streak: Int {
        let days = activeDays
        var day = calendar.startOfDay(for: now)
        if !days.contains(day) {
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    var longestStreak: Int {
        var best = 0
        var current = 0
        var previous: Date?
        for day in activeDays.sorted() {
            if let last = previous, calendar.date(byAdding: .day, value: 1, to: last) == day {
                current += 1
            } else {
                current = 1
            }
            best = max(best, current)
            previous = day
        }
        return best
    }

    /// Activity counts for the last seven days, oldest first.
    var week: [(day: Date, count: Int)] {
        let today = calendar.startOfDay(for: now)
        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let count = activities.filter { $0.isMeaningful && calendar.isDate($0.date, inSameDayAs: day) }.count
            return (day, count)
        }
    }

    var activeDaysThisWeek: Int { week.filter { $0.count > 0 }.count }

    func didToday(_ kind: ActivityKind) -> Bool {
        activities.contains { $0.kind == kind && $0.isMeaningful && calendar.isDate($0.date, inSameDayAs: now) }
    }

    // MARK: Skills

    /// Fraction of the library practised for a skill. This is coverage, not a measure of ability.
    func coverage(of skill: CognitiveSkill, lessons: [Lesson], puzzles: [Puzzle]) -> Double {
        let lessonIDs = lessons.filter { $0.skill == skill }.map(\.id)
        let puzzleIDs = puzzles.filter { $0.skill == skill }.map(\.id)
        var total = lessonIDs.count + puzzleIDs.count
        var done = lessonIDs.filter { completedLessonIDs.contains($0) }.count
        done += puzzleIDs.filter { solvedPuzzleIDs.contains($0) }.count
        if skill == .memory {
            total += 1
            done += bestMemorySpan > 0 ? 1 : 0
        }
        return total == 0 ? 0 : Double(done) / Double(total)
    }

    // MARK: Achievements

    func achievements(puzzles: [Puzzle], lessonCount: Int, noteCount: Int) -> [Achievement] {
        let solved = solvedPuzzleIDs
        let hardSolved = puzzles.contains { $0.difficulty == 3 && solved.contains($0.id) }
        return [
            Achievement(id: "first", title: "First proof", detail: "Solve a puzzle",
                        unlocked: !solved.isEmpty),
            Achievement(id: "ten", title: "Ten cases closed", detail: "Solve 10 puzzles",
                        unlocked: solved.count >= 10),
            Achievement(id: "hard", title: "Deep water", detail: "Solve a demanding puzzle",
                        unlocked: hardSolved),
            Achievement(id: "reader", title: "Well read", detail: "Complete 5 lessons",
                        unlocked: completedLessonIDs.count >= 5),
            Achievement(id: "library", title: "The whole shelf", detail: "Complete every lesson",
                        unlocked: completedLessonIDs.count >= lessonCount),
            Achievement(id: "week", title: "Seven days", detail: "Reach a 7-day streak",
                        unlocked: longestStreak >= 7),
            Achievement(id: "span", title: "Seven held", detail: "Recall 7 digits",
                        unlocked: bestMemorySpan >= 7),
            Achievement(id: "note", title: "In your own words", detail: "Write an archive note",
                        unlocked: noteCount > 0)
        ]
    }
}
