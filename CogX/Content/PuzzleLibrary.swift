import Foundation

enum PuzzleLibrary {
    static let all: [Puzzle] = [logic, pattern, problem, observation, strategy, social].flatMap { $0 }

    static func puzzle(id: String) -> Puzzle? {
        all.first { $0.id == id }
    }

    /// The same puzzle for everyone on a given calendar day.
    static func daily(on date: Date = Date(), calendar: Calendar = .current) -> Puzzle {
        all[DailyContent.index(on: date, count: all.count, calendar: calendar)]
    }

    // MARK: Logic

    private static let logic: [Puzzle] = [
        Puzzle(
            id: "archivists", title: "The careful archivists", kind: .logic, skill: .logic, difficulty: 1,
            prompt: "All archivists are careful. Some careful people are painters. Which statement must be true?",
            stimulus: nil,
            answer: .choice(options: ["Some archivists are painters", "All careful people are archivists",
                                      "None of the other three must be true", "No archivist is a painter"], correct: 2),
            hints: ["Draw 'careful people' as a large circle.", "Where inside it must the painters sit?"],
            steps: ["Archivists sit entirely inside the careful group.",
                    "Painters overlap the careful group somewhere.",
                    "Nothing says whether that overlap touches the archivists."],
            visual: .table(header: ["POSSIBLE WORLD", "ARCHIVIST PAINTERS?"], rows: [["World A", "Yes"], ["World B", "No"]]),
            takeaway: "To disprove 'must', find one world where the premises hold and the claim fails."),
        Puzzle(
            id: "two-islanders", title: "Two islanders", kind: .logic, skill: .logic, difficulty: 2,
            prompt: "Truth-tellers always tell the truth and liars always lie. A says: 'B and I are different types.' B says: 'A is a liar.' What are they?",
            stimulus: nil,
            answer: .choice(options: ["Both truth-tellers", "A truth-teller, B liar", "A liar, B truth-teller", "Both liars"], correct: 1),
            hints: ["Suppose A is a liar. Then A's statement is false.", "If A lies, A and B are the same type. Can B then say what B said?"],
            steps: ["Suppose A lies. Then A and B are the same type, so B lies too.",
                    "But B's claim 'A is a liar' would then be true. A liar cannot say it.",
                    "So A tells the truth, B differs from A, and B is a liar."],
            visual: .table(header: ["A", "B", "CONSISTENT?"], rows: [
                ["Truth", "Truth", "No"], ["Truth", "Liar", "Yes"], ["Liar", "Truth", "No"], ["Liar", "Liar", "No"]
            ]),
            takeaway: "Assume one case and follow it until it holds or breaks."),
        Puzzle(
            id: "four-cards", title: "Four cards", kind: .logic, skill: .criticalThinking, difficulty: 2,
            prompt: "Each card has a letter on one side and a number on the other. Rule: if a card has a vowel, its other side is even. Which cards must you turn to test the rule?",
            stimulus: .sequence(["E", "K", "4", "7"]),
            answer: .choice(options: ["E only", "E and 4", "E and 7", "E, 4 and 7"], correct: 2),
            hints: ["Which hidden face could break the rule?", "The rule does not say even numbers need vowels."],
            steps: ["E could hide an odd number, which breaks the rule.",
                    "7 could hide a vowel, which breaks the rule.",
                    "4 cannot break it whatever it hides, and K is not covered."],
            visual: .table(header: ["CARD", "CAN BREAK RULE?"], rows: [["E", "Yes"], ["K", "No"], ["4", "No"], ["7", "Yes"]]),
            takeaway: "Look for what could prove the rule wrong, not what agrees with it."),
        Puzzle(
            id: "finish-line", title: "The finish line", kind: .logic, skill: .logic, difficulty: 3,
            prompt: "Ana, Ben, Cy and Dee finish a race with no ties. Cy finishes immediately after Ana. Dee finishes before Ana. Ben is neither first nor last. Who finishes third?",
            stimulus: nil,
            answer: .choice(options: ["Ana", "Ben", "Cy", "Dee"], correct: 0),
            hints: ["Treat Ana and Cy as one block.", "Place Dee before the block, then try each position for Ben."],
            steps: ["Ana and Cy form the block Ana-Cy.",
                    "Dee is somewhere before that block.",
                    "Ben cannot be at either end, so Ben goes between Dee and the block.",
                    "Order: Dee, Ben, Ana, Cy."],
            visual: .sequence(["Dee", "Ben", "Ana", "Cy"]),
            takeaway: "Merge linked items into one block to shrink the search.")
    ]

    // MARK: Pattern

    private static let pattern: [Puzzle] = [
        Puzzle(
            id: "growing-gaps", title: "Growing gaps", kind: .pattern, skill: .problemSolving, difficulty: 1,
            prompt: "What number comes next?",
            stimulus: .sequence(["2", "6", "12", "20", "30", "?"]),
            answer: .number(42),
            hints: ["Subtract each term from the next.", "The differences are 4, 6, 8, 10."],
            steps: ["The differences rise by 2 each time.", "The next difference is 12.", "30 + 12 = 42."],
            visual: .bars([Bar(label: "gap 1", value: 4, display: "+4"), Bar(label: "gap 2", value: 6, display: "+6"),
                           Bar(label: "gap 3", value: 8, display: "+8"), Bar(label: "gap 4", value: 10, display: "+10"),
                           Bar(label: "gap 5", value: 12, display: "+12")]),
            takeaway: "When terms look irregular, look at the differences."),
        Puzzle(
            id: "three-shapes", title: "Three shapes", kind: .pattern, skill: .problemSolving, difficulty: 2,
            prompt: "Which tile completes the grid?",
            stimulus: .table(header: ["", "", ""], rows: [["▲", "●●", "■■■"], ["●●●", "■", "▲▲"], ["■■", "▲▲▲", "?"]]),
            answer: .choice(options: ["▲", "●", "●●", "■"], correct: 1),
            hints: ["Look at shape and quantity separately.", "Each row holds every shape once and every count once."],
            steps: ["Row three already has squares and triangles, so the shape is a circle.",
                    "It already has counts 2 and 3, so the count is 1."],
            visual: .table(header: ["ROW 3", "SHAPE", "COUNT"], rows: [
                ["Tile 1", "Square", "2"], ["Tile 2", "Triangle", "3"], ["Missing", "Circle", "1"]
            ]),
            takeaway: "Split a complex pattern into independent features."),
        Puzzle(
            id: "say-it", title: "Read it aloud", kind: .pattern, skill: .problemSolving, difficulty: 3,
            prompt: "What comes next? Enter the digits.",
            stimulus: .sequence(["1", "11", "21", "1211", "111221", "?"]),
            answer: .number(312211),
            hints: ["This is not arithmetic.", "Describe the previous term out loud: 'one 1'..."],
            steps: ["Each term describes the one before it.",
                    "111221 reads as three 1s, two 2s, one 1.",
                    "That is written 31 22 11."],
            visual: .flow(["111221", "three 1s | two 2s | one 1", "312211"]),
            takeaway: "If calculation fails, question what the symbols are doing.")
    ]

    // MARK: Problem solving

    private static let problem: [Puzzle] = [
        Puzzle(
            id: "pen-price", title: "Pen and notebook", kind: .problem, skill: .criticalThinking, difficulty: 1,
            prompt: "A notebook and a pen cost 34 together. The notebook costs 30 more than the pen. What does the pen cost?",
            stimulus: nil,
            answer: .number(2),
            hints: ["Check your first instinct against both conditions.", "Pen + (pen + 30) = 34."],
            steps: ["The quick answer, 4, gives a notebook of 34 and a total of 38.",
                    "Two pens plus 30 equals 34, so the pen is 2."],
            visual: .bars([Bar(label: "Pen", value: 2, display: "2"), Bar(label: "Notebook", value: 32, display: "32")]),
            takeaway: "Verify an answer that arrived too easily."),
        Puzzle(
            id: "lily-pads", title: "The lily pond", kind: .problem, skill: .problemSolving, difficulty: 2,
            prompt: "A patch of lilies doubles in area every day. It covers the whole pond on day 48. On which day does it cover half?",
            stimulus: nil,
            answer: .number(47),
            hints: ["Work backwards from day 48."],
            steps: ["Doubling forwards means halving backwards.", "One day before full, the pond is half covered: day 47."],
            visual: .bars([Bar(label: "Day 45", value: 12.5, display: "1/8"), Bar(label: "Day 46", value: 25, display: "1/4"),
                           Bar(label: "Day 47", value: 50, display: "1/2"), Bar(label: "Day 48", value: 100, display: "full")]),
            takeaway: "Start from the end when the end is what you know."),
        Puzzle(
            id: "jugs", title: "Two jugs", kind: .problem, skill: .problemSolving, difficulty: 3,
            prompt: "You have an empty 3-litre jug, an empty 5-litre jug and a tap. Filling, emptying or pouring one into the other each count as one move. What is the fewest moves to get exactly 4 litres?",
            stimulus: nil,
            answer: .number(6),
            hints: ["Start by filling the larger jug.", "Keep the 2 litres left over after pouring 5 into 3."],
            steps: ["Fill 5, pour into 3, leaving 2 in the large jug.",
                    "Empty the 3 and move the 2 litres into it.",
                    "Fill the 5, then top up the 3 with 1 litre. 4 remain."],
            visual: .table(header: ["MOVE", "3 L", "5 L"], rows: [
                ["1", "0", "5"], ["2", "3", "2"], ["3", "0", "2"], ["4", "2", "0"], ["5", "2", "5"], ["6", "3", "4"]
            ]),
            takeaway: "Track the state after every move so useful leftovers stand out."),
        Puzzle(
            id: "lockers", title: "A hundred lockers", kind: .problem, skill: .problemSolving, difficulty: 3,
            prompt: "100 lockers start closed. Person 1 toggles every locker, person 2 every second, person 3 every third, up to person 100. How many end up open?",
            stimulus: nil,
            answer: .number(10),
            hints: ["Who touches locker 12?", "Which numbers have an odd number of divisors?"],
            steps: ["Locker n is toggled once for each divisor of n.",
                    "Divisors come in pairs, except when n is a square.",
                    "The squares up to 100 are 1, 4, 9 ... 100: ten lockers."],
            visual: .sequence(["1", "4", "9", "16", "25", "36", "49", "64", "81", "100"]),
            takeaway: "Try small cases, then ask what makes the survivors special.")
    ]

    // MARK: Observation

    private static let observation: [Puzzle] = [
        Puzzle(
            id: "broken-row", title: "The broken row", kind: .observation, skill: .criticalThinking, difficulty: 1,
            prompt: "One row breaks the pattern the others share. Which one?",
            stimulus: .table(header: ["ROW", "SIGNAL"], rows: [
                ["A", "◆◇◆◇◆◇◆◇"], ["B", "◆◇◆◇◆◇◆◇"], ["C", "◆◇◆◇◇◆◆◇"], ["D", "◆◇◆◇◆◇◆◇"]
            ]),
            answer: .choice(options: ["Row A", "Row B", "Row C", "Row D"], correct: 2),
            hints: ["Compare in pairs rather than symbol by symbol."],
            steps: ["Every good row repeats the pair ◆◇ four times.", "Row C's third pair is ◇◆."],
            visual: .table(header: ["", "1", "2", "3", "4"], rows: [
                ["A", "◆◇", "◆◇", "◆◇", "◆◇"], ["C", "◆◇", "◆◇", "◇◆", "◆◇"]
            ]),
            takeaway: "Group details into chunks and the odd one stands out."),
        Puzzle(
            id: "library-log", title: "The library log", kind: .observation, skill: .criticalThinking, difficulty: 2,
            prompt: "Sam says: 'I was in the library from 2:00 to 3:00 and never left.' Which log entry is hardest to square with that?",
            stimulus: .table(header: ["TIME", "ENTRY"], rows: [
                ["2:05", "Library lamp on"], ["2:20", "Sam's badge opens garden door"],
                ["2:35", "Library printer used"], ["2:50", "Rain begins"]
            ]),
            answer: .choice(options: ["2:05", "2:20", "2:35", "2:50"], correct: 1),
            hints: ["Which entry places something of Sam's somewhere else?"],
            steps: ["Only the 2:20 entry concerns Sam and another location.",
                    "It is a conflict to explain, not proof of lying: someone else may have had the badge."],
            visual: .flow(["Claim: never left", "Badge used at garden door", "Explanations: Sam left, or the badge was borrowed", "Gather more evidence"]),
            takeaway: "Separate what was recorded from what you infer from it.")
    ]

    // MARK: Strategy

    private static let strategy: [Puzzle] = [
        Puzzle(
            id: "expected-value", title: "Sure thing or coin toss", kind: .strategy, skill: .strategy, difficulty: 1,
            prompt: "Option A pays 40 for certain. Option B pays 100 on heads and nothing on tails. Which has the higher expected value?",
            stimulus: nil,
            answer: .choice(options: ["Option A", "Option B", "They are equal"], correct: 1),
            hints: ["Multiply each payoff by its probability."],
            steps: ["A is worth 40.", "B is 0.5 × 100 + 0.5 × 0 = 50.",
                    "Choosing A can still be sensible if you cannot afford to get nothing."],
            visual: .bars([Bar(label: "A", value: 40, display: "40"), Bar(label: "B (average)", value: 50, display: "50")]),
            takeaway: "Expected value is one input. Risk you can bear is another."),
        Puzzle(
            id: "dilemma", title: "The one-shot dilemma", kind: .strategy, skill: .strategy, difficulty: 2,
            prompt: "You play once and cannot talk. Scores are your points. Which move scores more for you, whatever the other player does?",
            stimulus: .table(header: ["", "THEY COOPERATE", "THEY DEFECT"], rows: [
                ["You cooperate", "3", "0"], ["You defect", "5", "1"]
            ]),
            answer: .choice(options: ["Cooperate", "Defect", "Neither, it depends on them"], correct: 1),
            hints: ["Fix their move, then compare your two scores. Then fix the other move."],
            steps: ["If they cooperate, 5 beats 3.", "If they defect, 1 beats 0.",
                    "Yet if both reason this way they get 1 each rather than 3. That is the dilemma."],
            visual: .flow(["Defect is better for each", "Both defect: 1 and 1", "Both cooperate would give 3 and 3"]),
            takeaway: "Individually sound moves can produce a jointly poor result. Repeated play changes the picture."),
        Puzzle(
            id: "last-token", title: "The last token", kind: .strategy, skill: .strategy, difficulty: 3,
            prompt: "21 tokens. Players alternate, taking 1, 2 or 3. Whoever takes the last one wins. You move first. How many should you take?",
            stimulus: nil,
            answer: .number(1),
            hints: ["If 4 tokens remain on your opponent's turn, what happens?", "Aim to leave multiples of 4."],
            steps: ["Facing 4, any move lets the other player take the rest.",
                    "The same is true of 8, 12, 16 and 20.",
                    "Take 1 to leave 20, then always make each round total 4."],
            visual: .sequence(["21", "20", "16", "12", "8", "4", "0"]),
            takeaway: "Solve the endgame first and work back to the opening.")
    ]

    // MARK: Social

    private static let social: [Puzzle] = [
        Puzzle(
            id: "rough-week", title: "A rough week", kind: .social, skill: .communication, difficulty: 1,
            prompt: "A friend says: 'I've had an awful week at work.' Your aim is to understand. Which reply serves that aim best?",
            stimulus: nil,
            answer: .choice(options: ["You should quit.", "Mine was worse.", "What was the worst part?", "It will be fine."], correct: 2),
            hints: ["Which reply gives them room to say more?"],
            steps: ["Advice and reassurance come before you know the problem.",
                    "Comparing moves attention to you.",
                    "An open question lets them choose what matters."],
            visual: .flow(["Ask", "Listen", "Reflect", "Offer help if wanted"]),
            takeaway: "Context matters, but understanding usually comes before advice."),
        Puzzle(
            id: "no-reply", title: "No reply", kind: .social, skill: .social, difficulty: 2,
            prompt: "A colleague has not answered your message for two days. Which statement is an observation rather than an assumption?",
            stimulus: nil,
            answer: .choice(options: ["They are annoyed with me", "They do not care about the project",
                                      "I have not received a reply in two days", "They are avoiding the question"], correct: 2),
            hints: ["Which one could a camera or a message log confirm?"],
            steps: ["Three options describe a motive or feeling you cannot see.",
                    "Only the missing reply is observed.",
                    "They may be ill, away, or may not have seen it."],
            visual: .table(header: ["OBSERVED", "POSSIBLE REASONS"], rows: [
                ["No reply", "Busy"], ["", "Away"], ["", "Missed it"], ["", "Upset"]
            ]),
            takeaway: "Describe what happened before you explain why.")
    ]
}
