import Foundation

enum DailyContent {
    static let insights = [
        "An explanation that fits every possible outcome explains very little.",
        "Feeling certain and being correct are separate measurements.",
        "A good question can be worth more than a quick answer.",
        "Write the prediction down first. Memory edits in your favour.",
        "Notice what is missing, not only what is there.",
        "Changing your mind on better evidence is a skill.",
        "Before disagreeing, state the other view so well its holder would agree."
    ]

    static let questions = [
        "What belief would you most like to test this week?",
        "When did you last change your mind, and what changed it?",
        "What did you assume today that you never checked?",
        "Which decision would look different in five years?",
        "Who sees your current problem differently, and why?"
    ]

    /// Stable index that advances once per calendar day.
    static func index(on date: Date = Date(), count: Int, calendar: Calendar = .current) -> Int {
        guard count > 0 else { return 0 }
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return day % count
    }

    static func insight(on date: Date = Date()) -> String {
        insights[index(on: date, count: insights.count)]
    }

    static func question(on date: Date = Date()) -> String {
        questions[index(on: date, count: questions.count)]
    }
}
