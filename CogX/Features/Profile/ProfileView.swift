import SwiftUI
import SwiftData
import Charts

struct ProfileView: View {
    let storageFailed: Bool

    @Query private var records: [ActivityRecord]
    @Query private var notes: [NoteEntry]
    @AppStorage("goal") private var goal = ""

    init(storageFailed: Bool) {
        self.storageFailed = storageFailed
    }

    private var engine: ProgressEngine {
        ProgressEngine(activities: records.map(\.snapshot))
    }

    var body: some View {
        Page(code: "COGX / PROFILE 05", title: "Your practice") {
            rankCard
            radarPanel
            weekCard
            goalCard
            achievementList
        }
        .toolbar {
            NavigationLink {
                SettingsView(storageFailed: storageFailed)
            } label: {
                Image(systemName: "gearshape")
            }
            .accessibilityLabel("Settings")
        }
    }

    private var rankCard: some View {
        let engine = self.engine
        return PaperCard(accent: Theme.orange) {
            Tag("Rank")
            Text(engine.rank.name)
                .font(.system(.title, design: .serif, weight: .bold))
            ProgressView(value: engine.rankProgress)
                .tint(Theme.orange)
            if let next = engine.nextRank {
                Tag("\(next.threshold - engine.totalXP) XP to \(next.name)")
            } else {
                Tag("Highest rank reached")
            }
        }
    }

    private var radarPanel: some View {
        let engine = self.engine
        let values = CognitiveSkill.allCases.map { skill in
            (label: skill.short,
             value: engine.coverage(of: skill, lessons: LessonLibrary.all, puzzles: PuzzleLibrary.all))
        }
        return VStack(alignment: .leading, spacing: 8) {
            Tag("Practice map")
            ScreenPanel {
                SkillRadar(values: values)
            }
            ForEach(CognitiveSkill.allCases) { skill in
                Text("\(skill.short)  \(skill.name)")
                    .font(.mono(10))
                    .foregroundStyle(Theme.grey)
            }
            Text("Shows how much of the CogX library you have practised in each area. It is not a measure of ability or intelligence.")
                .font(.system(.footnote))
        }
    }

    private var weekCard: some View {
        let week = engine.week
        return PaperCard(accent: Theme.blue) {
            Tag("Last seven days")
            Chart(week, id: \.day) { item in
                BarMark(x: .value("Day", item.day, unit: .day),
                        y: .value("Activities", item.count))
                    .foregroundStyle(Theme.blue)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                }
            }
            .frame(height: 140)
            Tag("Longest streak: \(engine.longestStreak) days")
        }
    }

    private var goalCard: some View {
        PaperCard(accent: Theme.magenta) {
            Tag("Personal goal", color: Theme.magenta)
            TextField("What do you want to get better at?", text: $goal, axis: .vertical)
                .lineLimit(1...4)
        }
    }

    private var achievementList: some View {
        let items = engine.achievements(puzzles: PuzzleLibrary.all,
                                        lessonCount: LessonLibrary.all.count,
                                        noteCount: notes.count)
        return VStack(alignment: .leading, spacing: 8) {
            Tag("Milestones")
            ForEach(items) { item in
                HStack(spacing: 12) {
                    Image(systemName: item.unlocked ? "seal.fill" : "seal")
                        .foregroundStyle(item.unlocked ? Theme.orange : Theme.grey)
                    VStack(alignment: .leading) {
                        Text(item.title).font(.system(.headline, design: .serif))
                        Text(item.detail).font(.system(.footnote)).foregroundStyle(Theme.grey)
                    }
                    Spacer()
                    Tag(item.unlocked ? "Earned" : "Locked")
                }
                .padding(.vertical, 4)
            }
        }
    }
}
