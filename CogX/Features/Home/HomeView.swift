import SwiftUI
import SwiftData

struct HomeView: View {
    @Binding var selectedTab: AppTab
    @Query private var records: [ActivityRecord]
    @AppStorage("lastKind") private var lastKind = ""
    @AppStorage("lastID") private var lastID = ""
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = Date()

    init(selectedTab: Binding<AppTab>) {
        self._selectedTab = selectedTab
    }

    private var engine: ProgressEngine {
        ProgressEngine(activities: records.map(\.snapshot), now: today)
    }

    var body: some View {
        Page(code: "COGX / INSTRUMENT 01", title: "Upgrade the way you think.") {
            readouts
            continueCard
            briefing
            missions
        }
        // Roll the daily content over when the app comes back on a new day.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = Date() }
        }
    }

    private var readouts: some View {
        let engine = self.engine
        let rate = engine.solveRate
        return ScreenPanel {
            VStack(spacing: 14) {
                HStack(alignment: .top, spacing: 8) {
                    Dial(value: Double(engine.streak) / 7, label: "Day streak", reading: "\(engine.streak)")
                    Dial(value: Double(engine.activeDaysThisWeek) / 7, label: "Week",
                         reading: "\(engine.activeDaysThisWeek)/7", color: Theme.mustard)
                    Dial(value: rate ?? 0, label: "Unaided solves",
                         reading: rate.map { "\(Int($0 * 100))%" } ?? "--", color: Theme.magenta)
                }
                HStack {
                    Text(engine.rank.name.uppercased())
                    Spacer()
                    Text("\(engine.totalXP) XP")
                        .foregroundStyle(Theme.acid)
                }
                .font(.mono(12, weight: .bold))
                Text("\(engine.completedLessonIDs.count)/\(LessonLibrary.all.count) LESSONS · \(engine.solvedPuzzleIDs.count)/\(PuzzleLibrary.all.count) PUZZLES")
                    .font(.mono(10))
                    .foregroundStyle(Color.white.opacity(0.7))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    @ViewBuilder
    private var continueCard: some View {
        if lastKind == ActivityKind.lesson.rawValue, let lesson = LessonLibrary.lesson(id: lastID) {
            NavigationLink {
                LessonView(lesson: lesson)
            } label: {
                linkCard(tag: "Continue lesson", title: lesson.title, accent: Theme.teal)
            }
            .buttonStyle(.plain)
        } else if lastKind == ActivityKind.puzzle.rawValue, let puzzle = PuzzleLibrary.puzzle(id: lastID) {
            NavigationLink {
                PuzzleDetailView(puzzle: puzzle)
            } label: {
                linkCard(tag: "Continue puzzle", title: puzzle.title, accent: Theme.teal)
            }
            .buttonStyle(.plain)
        }
    }

    private var briefing: some View {
        let challenge = PuzzleLibrary.daily(on: today)
        let completed = engine.completedLessonIDs
        let recommended = LessonLibrary.all.first { !completed.contains($0.id) }
        return VStack(alignment: .leading, spacing: 14) {
            Tag("Daily briefing")
            PaperCard(accent: Theme.blue) {
                Tag("Insight", color: Theme.blue)
                Text(DailyContent.insight(on: today))
                    .font(.system(.title3, design: .serif))
                Divider()
                Tag("Question to carry", color: Theme.magenta)
                Text(DailyContent.question(on: today))
                    .font(.system(.body, design: .serif))
                    .italic()
            }
            NavigationLink {
                PuzzleDetailView(puzzle: challenge)
            } label: {
                linkCard(tag: "Today's challenge · +\(ProgressEngine.dailyBonus) XP", title: challenge.title, accent: Theme.orange)
            }
            .buttonStyle(.plain)
            if let lesson = recommended {
                NavigationLink {
                    LessonView(lesson: lesson)
                } label: {
                    linkCard(tag: "Next lesson · \(lesson.minutes) min", title: lesson.title, accent: Theme.mustard)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var missions: some View {
        let engine = self.engine
        return VStack(alignment: .leading, spacing: 12) {
            Tag("Today's missions")
            mission("Work through a puzzle", done: engine.didToday(.puzzle), tab: .puzzles)
            mission("Learn one concept", done: engine.didToday(.lesson), tab: .learn)
            mission("Run a memory sequence", done: engine.didToday(.memory), tab: .puzzles)
        }
    }

    private func mission(_ title: String, done: Bool, tab: AppTab) -> some View {
        Button {
            Haptics.tap()
            selectedTab = tab
        } label: {
            HStack {
                Image(systemName: done ? "checkmark.square.fill" : "square")
                Text(title)
                    .font(.system(.callout))
                Spacer()
                Text(done ? "DONE" : "OPEN")
                    .font(.mono(10, weight: .bold))
            }
            .padding(12)
        }
        .buttonStyle(KeyButtonStyle(fill: done ? Theme.acid : Theme.key))
    }

    private func linkCard(tag: String, title: String, accent: Color) -> some View {
        PaperCard(accent: accent) {
            Tag(tag)
            HStack {
                Text(title)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "arrow.right")
            }
        }
    }
}
