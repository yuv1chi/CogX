import SwiftUI
import SwiftData

struct LearnView: View {
    @Query private var records: [ActivityRecord]

    var body: some View {
        let completed = ProgressEngine(activities: records.map(\.snapshot)).completedLessonIDs
        Page(code: "COGX / LIBRARY 02", title: "Learn") {
            ForEach(LearningCategory.allCases) { category in
                VStack(alignment: .leading, spacing: 10) {
                    Tag(category.name)
                    ForEach(LessonLibrary.all.filter { $0.category == category }) { lesson in
                        NavigationLink {
                            LessonView(lesson: lesson)
                        } label: {
                            LessonRow(lesson: lesson, isDone: completed.contains(lesson.id))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct LessonRow: View {
    let lesson: Lesson
    let isDone: Bool

    var body: some View {
        PaperCard(accent: isDone ? Theme.teal : Theme.mustard) {
            Text(lesson.title)
                .font(.system(.headline, design: .serif))
                .multilineTextAlignment(.leading)
            Tag("\(lesson.minutes) min · \(isDone ? "completed" : lesson.skill.name)")
        }
    }
}
