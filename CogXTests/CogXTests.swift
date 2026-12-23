import XCTest
@testable import CogX

final class ContentTests: XCTestCase {
    func testIdentifiersAreUnique() {
        let ids = LessonLibrary.all.map(\.id) + PuzzleLibrary.all.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count)
    }

    func testAnswersAreInRange() {
        for lesson in LessonLibrary.all {
            for question in [lesson.exercise, lesson.check] {
                XCTAssertTrue(question.options.indices.contains(question.answer), lesson.id)
            }
        }
        for puzzle in PuzzleLibrary.all {
            XCTAssertTrue((1...3).contains(puzzle.difficulty), puzzle.id)
            XCTAssertFalse(puzzle.hints.isEmpty, puzzle.id)
            if case .choice(let options, let correct) = puzzle.answer {
                XCTAssertTrue(options.indices.contains(correct), puzzle.id)
            }
        }
    }

    func testEveryCategoryHasContent() {
        for category in LearningCategory.allCases {
            XCTAssertTrue(LessonLibrary.all.contains { $0.category == category }, category.name)
        }
        for kind in PuzzleKind.allCases {
            XCTAssertTrue(PuzzleLibrary.all.contains { $0.kind == kind }, kind.name)
        }
    }
}

final class ProgressEngineTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func activity(daysAgo: Int, solved: Bool = true, xp: Int = 0) -> Activity {
        Activity(kind: .puzzle, itemID: "p\(daysAgo)",
                 date: now.addingTimeInterval(Double(-daysAgo) * 86_400), solved: solved, xp: xp)
    }

    private func engine(_ activities: [Activity]) -> ProgressEngine {
        ProgressEngine(activities: activities, calendar: calendar, now: now)
    }

    func testStreakCountsConsecutiveDays() {
        XCTAssertEqual(engine([activity(daysAgo: 0), activity(daysAgo: 1), activity(daysAgo: 3)]).streak, 2)
    }

    func testStreakSurvivesUntilTodayEnds() {
        XCTAssertEqual(engine([activity(daysAgo: 1), activity(daysAgo: 2)]).streak, 2)
    }

    func testWrongGuessDoesNotCount() {
        XCTAssertEqual(engine([activity(daysAgo: 0, solved: false)]).streak, 0)
    }

    func testRankThresholds() {
        XCTAssertEqual(engine([]).rank.name, "Observer")
        XCTAssertEqual(engine([activity(daysAgo: 0, xp: 100)]).rank.name, "Analyst")
    }

    func testHintsReduceXPWithAFloor() {
        XCTAssertEqual(ProgressEngine.puzzleXP(difficulty: 3, hintsUsed: 2), 35)
        XCTAssertEqual(ProgressEngine.puzzleXP(difficulty: 1, hintsUsed: 5), 5)
    }
}
