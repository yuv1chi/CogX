import Foundation

enum LessonLibrary {
    static let all: [Lesson] = [logic, psychology, philosophy, performance, social, strategy].flatMap { $0 }

    static func lesson(id: String) -> Lesson? {
        all.first { $0.id == id }
    }

    // MARK: Logic

    private static let logic: [Lesson] = [
        Lesson(
            id: "inference-types", category: .logic, skill: .logic,
            title: "Three ways to reach a conclusion", minutes: 4,
            introduction: "Fictional detectives are said to deduce. Much of the time they are doing something else.",
            concept: "Deduction draws a conclusion that must be true if the premises are true. Induction generalises from observed cases to a probable rule. Abduction proposes the best available explanation for what you see. Only deduction, done validly, guarantees its result.",
            demonstration: .table(header: ["TYPE", "MOVES FROM", "GIVES"], rows: [
                ["Deduction", "Rule + case", "Certainty"],
                ["Induction", "Many cases", "Probability"],
                ["Abduction", "Clue", "Best guess"]
            ]),
            example: "The pavement is wet, so it probably rained. That is abduction. A sprinkler or a street cleaner would also explain it.",
            exercise: Question(
                prompt: "Every swan you have seen is white, so you conclude all swans are white. What kind of reasoning is this?",
                options: ["Deduction", "Induction", "Abduction"], answer: 1,
                explanation: "You generalised from observed cases. Black swans exist in Australia, which shows how induction can fail."),
            application: "When you catch yourself saying 'obviously', ask which of the three you used. If it was abduction, name one rival explanation.",
            check: Question(
                prompt: "Which conclusion is guaranteed by its premises?",
                options: ["He has a tan, so he has been abroad.",
                          "All keys here open a door. This is a key from here. So it opens a door.",
                          "The last five buses were late, so the next will be."], answer: 1,
                explanation: "The second is a valid deduction. If both premises are true, the conclusion cannot be false."),
            takeaway: "Know how strong your conclusion is before you act on it."),
        Lesson(
            id: "base-rates", category: .logic, skill: .criticalThinking,
            title: "The base rate", minutes: 5,
            introduction: "A test can be right most of the time while most of its alarms are false.",
            concept: "The base rate is how common something is before you see any evidence. New evidence should update that starting point, not replace it. This is the core idea of Bayesian reasoning.",
            demonstration: .dots(total: 200, marked: 20, highlighted: 2,
                                 caption: "Of 200 people, 2 have the condition (orange). About 18 healthy people also test positive (green)."),
            example: "A condition affects 1 in 100. A test detects 90% of cases and wrongly flags 9% of healthy people. In 1,000 people it finds 9 true cases and about 89 false alarms. A positive result means roughly a 9% chance of having the condition.",
            exercise: Question(
                prompt: "Using the example above, what mainly causes so many false alarms?",
                options: ["The test misses 10% of cases",
                          "Healthy people vastly outnumber affected people",
                          "The sample is too small"], answer: 1,
                explanation: "A small error rate applied to a very large healthy group produces more positives than the small affected group does."),
            application: "Before judging a striking clue, ask: how common was this to begin with?",
            check: Question(
                prompt: "If the condition became far more common, what would a positive result mean?",
                options: ["It would be more likely to be correct", "Nothing would change", "It would be less likely to be correct"], answer: 0,
                explanation: "With more true cases and fewer healthy people, a larger share of positives are real."),
            takeaway: "Evidence moves you from a starting point. Find the starting point first.")
    ]

    // MARK: Psychology

    private static let psychology: [Lesson] = [
        Lesson(
            id: "anchoring", category: .psychology, skill: .criticalThinking,
            title: "Anchoring", minutes: 4,
            introduction: "A number you know to be random can still pull your estimate.",
            concept: "Anchoring is the tendency for an initial value to influence later judgements. People adjust away from it, but often not far enough.",
            demonstration: .bars([
                Bar(label: "Wheel showed 10", value: 25, display: "median 25%"),
                Bar(label: "Wheel showed 65", value: 45, display: "median 45%")
            ]),
            example: "Tversky and Kahneman (1974) spun a wheel, then asked what percentage of African countries were in the United Nations. The group that saw the higher number gave higher estimates.",
            exercise: Question(
                prompt: "You are about to negotiate a price. What best protects you from the other side's opening number?",
                options: ["Decide your own estimate and limit beforehand",
                          "Remind yourself that you cannot be influenced",
                          "Start from their number and adjust"], answer: 0,
                explanation: "An independent estimate gives you a second reference point. Simply believing you are immune does not."),
            application: "Write down your estimate before you see a price tag, a salary offer or someone else's guess.",
            check: Question(
                prompt: "What made the wheel study striking?",
                options: ["Experts set the anchor", "The anchor was visibly irrelevant", "Nobody adjusted at all"], answer: 1,
                explanation: "Participants watched a wheel produce the number, yet it still shifted their answers."),
            takeaway: "Form your own number first."),
        Lesson(
            id: "confirmation", category: .psychology, skill: .criticalThinking,
            title: "Confirmation bias", minutes: 4,
            introduction: "Looking for proof is easy. Looking for your own mistake takes intent.",
            concept: "Confirmation bias is the tendency to seek, read and remember evidence in ways that favour what we already believe.",
            demonstration: .flow(["You form a theory", "You test cases that fit it", "Each one says 'yes'", "Confidence rises, the theory is never at risk"]),
            example: "In Wason's 2-4-6 task, people had to discover a rule behind three numbers. Many tried only sequences that fitted their guess, such as even numbers rising by two. The rule was simply any increasing sequence.",
            exercise: Question(
                prompt: "You think the rule is 'even numbers rising by two'. Which test teaches you the most?",
                options: ["8, 10, 12", "20, 22, 24", "1, 2, 3"], answer: 2,
                explanation: "Your theory predicts 'no' for 1, 2, 3. If the answer is 'yes', the theory is wrong and you learn something."),
            application: "Ask what you would expect to see if you were mistaken, then go and look for it.",
            check: Question(
                prompt: "A useful test of a belief is one that...",
                options: ["could show the belief is false", "is certain to agree with it", "is quick to run"], answer: 0,
                explanation: "A test that cannot fail cannot tell you much."),
            takeaway: "Try to break your theory before someone else does.")
    ]

    // MARK: Philosophy

    private static let philosophy: [Lesson] = [
        Lesson(
            id: "control", category: .philosophy, skill: .knowledge,
            title: "The Stoic division of control", minutes: 4,
            introduction: "Epictetus, born into slavery, opened his handbook with a sorting task.",
            concept: "Some things are up to us, such as our judgements and choices. Others are not, such as reputation and outcomes. Stoics held that distress grows when we treat the second group as if it were the first.",
            demonstration: .table(header: ["UP TO YOU", "NOT UP TO YOU"], rows: [
                ["Preparation", "The verdict"],
                ["Your reply", "Their reaction"],
                ["Effort", "Luck"]
            ]),
            example: "Before an interview you control what you rehearse and how you listen. You do not control who else applied.",
            exercise: Question(
                prompt: "Your presentation is tomorrow. Which aim is framed in the Stoic way?",
                options: ["Make everyone like it", "Explain the idea clearly and answer honestly", "Get no difficult questions"], answer: 1,
                explanation: "It sets a goal inside your own conduct. The other two depend on other people."),
            application: "Take one current worry. List what you can act on today, then act on one item.",
            check: Question(
                prompt: "Does the division tell you to stop caring about outcomes?",
                options: ["Yes, outcomes are meaningless", "No, it directs effort to what you can influence"], answer: 1,
                explanation: "Stoics still acted in the world. The point is where you place your judgement of success."),
            takeaway: "Put your effort where your choices are."),
        Lesson(
            id: "theseus", category: .philosophy, skill: .knowledge,
            title: "The ship of Theseus", minutes: 4,
            introduction: "Replace every plank of a ship, one at a time. Is it still the same ship?",
            concept: "This thought experiment asks what makes something persist through change: its material, its form, or its continuous history. These usually agree. The puzzle pulls them apart.",
            demonstration: .flow(["Original ship", "Planks replaced one by one", "Old planks rebuilt into a second ship", "Which one is the ship of Theseus?"]),
            example: "A band replaces all its founding members over thirty years. Fans disagree about whether it is the same band.",
            exercise: Question(
                prompt: "You say the rebuilt ship is the original because it has the original parts. Which criterion are you using?",
                options: ["Continuity of history", "Sameness of material", "Sameness of name"], answer: 1,
                explanation: "You tied identity to matter. A defender of continuity would pick the repaired ship."),
            application: "When people argue about whether something is 'still the same', check whether they are using different criteria.",
            check: Question(
                prompt: "Is there a settled answer accepted by all philosophers?",
                options: ["Yes", "No"], answer: 1,
                explanation: "The question remains disputed. Its value is in exposing the criteria we rely on."),
            takeaway: "Many disagreements are about the criterion, not the facts.")
    ]

    // MARK: Cognitive performance

    private static let performance: [Lesson] = [
        Lesson(
            id: "retrieval", category: .performance, skill: .memory,
            title: "Retrieval practice", minutes: 3,
            introduction: "Rereading feels productive. Closing the book often works better.",
            concept: "Pulling information out of memory strengthens later recall. Testing yourself is a way to learn, not only a way to measure.",
            demonstration: .flow(["Read once", "Close the source", "Recall what you can", "Check the gaps", "Repeat after a delay"]),
            example: "In a 2006 study by Roediger and Karpicke, students who practised recalling a passage remembered more a week later than students who only restudied it.",
            exercise: Question(
                prompt: "You have 20 minutes to learn a page. Which plan is likely to last longer?",
                options: ["Read it four times", "Read it, then recall it from memory and check, several times", "Highlight every line"], answer: 1,
                explanation: "Recall plus feedback makes you practise the thing you will need to do later."),
            application: "After any lesson in CogX, say the key takeaway aloud before you scroll to it again.",
            check: Question(
                prompt: "Why can rereading mislead you?",
                options: ["Familiarity feels like knowing", "It erases memories", "It takes no time"], answer: 0,
                explanation: "Recognising text is easier than producing it, so confidence can outrun recall."),
            takeaway: "Recall first, then check."),
        Lesson(
            id: "loci", category: .performance, skill: .memory,
            title: "The memory palace", minutes: 4,
            introduction: "An old orator's trick: store ideas in rooms you already know.",
            concept: "In the method of loci you place vivid images of items at points along a familiar route. To recall them, you walk the route in your mind. It suits ordered lists. It is a learned technique, not a general upgrade to memory.",
            demonstration: .flow(["Front door: a giant lemon", "Hallway: milk flooding the floor", "Sofa: a loaf of bread asleep", "Window: eggs juggling"]),
            example: "For a shopping list of lemon, milk, bread and eggs, the stranger the scene, the easier it tends to be to bring back.",
            exercise: Question(
                prompt: "Which image is likely to be easiest to recall?",
                options: ["A lemon on a table", "A lemon the size of a car jamming your front door", "The word 'lemon'"], answer: 1,
                explanation: "Distinctive, spatial, concrete images give you more to retrieve."),
            application: "Pick a route of five places at home and use it for your next short list.",
            check: Question(
                prompt: "What provides the order in this method?",
                options: ["The alphabet", "The route", "The size of the items"], answer: 1,
                explanation: "You meet the images in the sequence you walk."),
            takeaway: "Attach new things to places you never forget.")
    ]

    // MARK: Social intelligence

    private static let social: [Lesson] = [
        Lesson(
            id: "listening", category: .social, skill: .social,
            title: "Listening before replying", minutes: 3,
            introduction: "Many people wait for their turn and call it listening.",
            concept: "Active listening means attending to the speaker, reflecting what you understood in your own words, and letting them correct you.",
            demonstration: .flow(["Hear them out", "Reflect: 'So the deadline moved and nobody told you?'", "Let them correct you", "Then respond"]),
            example: "A friend says their project fell apart. 'That sounds frustrating. What happened first?' keeps the story theirs.",
            exercise: Question(
                prompt: "'I studied all month and still failed.' Which reply reflects rather than redirects?",
                options: ["I failed one once too.", "You put a lot in, and the result hurts. Is that it?", "Just retake it."], answer: 1,
                explanation: "It checks your understanding and leaves room for correction."),
            application: "In your next conversation, summarise the other person's point once before giving yours.",
            check: Question(
                prompt: "Why put a reflection as something they can correct?",
                options: ["To sound clever", "Because your reading may be wrong", "To end the talk faster"], answer: 1,
                explanation: "You cannot read minds. A tentative summary lets them tell you."),
            takeaway: "Understand, confirm, then answer."),
        Lesson(
            id: "questions", category: .social, skill: .communication,
            title: "Better questions", minutes: 3,
            introduction: "The shape of a question decides how much room the answer has.",
            concept: "Closed questions invite a short fact or yes or no. Open questions invite explanation. Follow-up questions show that you heard the last answer.",
            demonstration: .table(header: ["CLOSED", "OPEN"], rows: [
                ["Good trip?", "What surprised you there?"],
                ["Like your job?", "What takes most of your day?"],
                ["Was it hard?", "How did you work it out?"]
            ]),
            example: "After 'I moved here for work', asking 'What has been the biggest change?' goes further than 'Do you like it?'",
            exercise: Question(
                prompt: "Which is the most open question?",
                options: ["Did you enjoy the film?", "What stayed with you after the film?", "Was it long?"], answer: 1,
                explanation: "It cannot be answered fully with one word."),
            application: "Ask one follow-up before changing the subject.",
            check: Question(
                prompt: "When is a closed question the right tool?",
                options: ["Never", "When you need to confirm a specific fact"], answer: 1,
                explanation: "'Is the meeting at three?' should be closed."),
            takeaway: "Open to explore, close to confirm.")
    ]

    // MARK: Strategy

    private static let strategy: [Lesson] = [
        Lesson(
            id: "second-order", category: .strategy, skill: .strategy,
            title: "And then what?", minutes: 4,
            introduction: "The first effect of a decision is the one everyone sees.",
            concept: "Second-order thinking follows consequences one or more steps further, including how other people will adapt to what you do.",
            demonstration: .flow(["Widen a congested road", "Driving becomes quicker", "More people choose to drive", "Congestion can return"]),
            example: "A team rewards the number of bugs closed. People start splitting one bug into five.",
            exercise: Question(
                prompt: "A shop offers a large discount every month. What is a likely second-order effect?",
                options: ["Sales rise in the discount week", "Customers learn to wait for the discount", "Prices are lower that week"], answer: 1,
                explanation: "The other two are immediate. Waiting is how customers adapt."),
            application: "Before a decision, write 'and then what?' twice.",
            check: Question(
                prompt: "Second-order thinking pays special attention to...",
                options: ["how people respond to the change", "the first result only", "how fast you can decide"], answer: 0,
                explanation: "Other people's adaptation often drives the later effects."),
            takeaway: "Follow the consequence past its first step."),
        Lesson(
            id: "batna", category: .strategy, skill: .strategy,
            title: "Your walk-away option", minutes: 4,
            introduction: "Strength at the table often comes from what happens if you leave it.",
            concept: "Fisher and Ury called it the BATNA: the best alternative to a negotiated agreement. A deal is worth taking only if it beats that alternative.",
            demonstration: .bars([
                Bar(label: "Offer on the table", value: 70, display: "70"),
                Bar(label: "Your best alternative", value: 80, display: "80")
            ]),
            example: "If another landlord has offered you a similar flat for less, you can judge this landlord's terms calmly.",
            exercise: Question(
                prompt: "You are offered 70. Your best alternative is worth 80 to you, all things considered. What follows?",
                options: ["Accept to avoid conflict", "Do not accept these terms", "Accept if they seem nice"], answer: 1,
                explanation: "The offer is worse than what you can get elsewhere."),
            application: "Before negotiating, write your alternative and try to improve it.",
            check: Question(
                prompt: "What does BATNA measure the offer against?",
                options: ["Your opening demand", "What you will do with no deal", "The other side's profit"], answer: 1,
                explanation: "It is your real fallback, not your wish."),
            takeaway: "Know what 'no' is worth before you sit down.")
    ]
}
