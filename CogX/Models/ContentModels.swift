import Foundation

enum CognitiveSkill: String, CaseIterable, Identifiable {
    case logic, problemSolving, memory, criticalThinking, knowledge, social, communication, strategy

    var id: String { rawValue }

    var name: String {
        switch self {
        case .logic: return "Logical reasoning"
        case .problemSolving: return "Problem solving"
        case .memory: return "Memory"
        case .criticalThinking: return "Critical thinking"
        case .knowledge: return "Knowledge"
        case .social: return "Social intelligence"
        case .communication: return "Communication"
        case .strategy: return "Strategic thinking"
        }
    }

    var short: String {
        switch self {
        case .logic: return "LOG"
        case .problemSolving: return "PRB"
        case .memory: return "MEM"
        case .criticalThinking: return "CRT"
        case .knowledge: return "KNW"
        case .social: return "SOC"
        case .communication: return "COM"
        case .strategy: return "STR"
        }
    }
}

enum LearningCategory: String, CaseIterable, Identifiable {
    case logic, psychology, philosophy, performance, social, strategy

    var id: String { rawValue }

    var name: String {
        switch self {
        case .logic: return "Logic and reasoning"
        case .psychology: return "Psychology"
        case .philosophy: return "Philosophy"
        case .performance: return "Cognitive performance"
        case .social: return "Social intelligence"
        case .strategy: return "Strategic thinking"
        }
    }
}

enum PuzzleKind: String, CaseIterable, Identifiable {
    case logic, pattern, problem, observation, strategy, social

    var id: String { rawValue }

    var name: String {
        switch self {
        case .logic: return "Logical reasoning"
        case .pattern: return "Pattern recognition"
        case .problem: return "Problem solving"
        case .observation: return "Observation"
        case .strategy: return "Strategy"
        case .social: return "Social intelligence"
        }
    }
}

struct Bar {
    let label: String
    let value: Double
    let display: String
}

enum Diagram {
    case sequence([String])
    case flow([String])
    case table(header: [String], rows: [[String]])
    case bars([Bar])
    case dots(total: Int, marked: Int, highlighted: Int, caption: String)
}

struct Question {
    let prompt: String
    let options: [String]
    let answer: Int
    let explanation: String
}

struct Lesson: Identifiable {
    let id: String
    let category: LearningCategory
    let skill: CognitiveSkill
    let title: String
    let minutes: Int
    let introduction: String
    let concept: String
    let demonstration: Diagram
    let example: String
    let exercise: Question
    let application: String
    let check: Question
    let takeaway: String
}

enum PuzzleAnswer {
    case choice(options: [String], correct: Int)
    case number(Int)
}

struct Puzzle: Identifiable {
    let id: String
    let title: String
    let kind: PuzzleKind
    let skill: CognitiveSkill
    /// 1 introductory, 2 intermediate, 3 demanding.
    let difficulty: Int
    let prompt: String
    let stimulus: Diagram?
    let answer: PuzzleAnswer
    let hints: [String]
    let steps: [String]
    let visual: Diagram
    let takeaway: String

    var difficultyName: String {
        switch difficulty {
        case 1: return "Introductory"
        case 2: return "Intermediate"
        default: return "Demanding"
        }
    }
}
