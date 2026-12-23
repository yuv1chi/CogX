import SwiftUI

/// A key with a solid edge that travels down when pressed.
struct KeyButtonStyle: ButtonStyle {
    var fill: Color = Theme.key
    var text: Color = Theme.ink

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .foregroundStyle(text)
            .background(RoundedRectangle(cornerRadius: 5).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Theme.ink, lineWidth: 1))
            .offset(y: pressed ? 3 : 0)
            .background(RoundedRectangle(cornerRadius: 5).fill(Theme.ink).offset(y: 3))
            .padding(.bottom, 3)
            .animation(.easeOut(duration: 0.08), value: pressed)
    }
}

/// Full-width action key.
struct ActionKey: View {
    let title: String
    var fill: Color = Theme.orange
    var text: Color = Theme.ink
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Text(title.uppercased())
                .font(.mono(13, weight: .bold))
                .frame(maxWidth: .infinity, minHeight: 46)
        }
        .buttonStyle(KeyButtonStyle(fill: fill, text: text))
    }
}

/// A sheet of paper with a folded corner.
struct PaperCard<Content: View>: View {
    var accent: Color = Theme.ink
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FoldedShape(fold: 20).fill(Theme.card))
        .overlay(FoldedShape(fold: 20).stroke(Theme.ink, lineWidth: 1))
        .overlay(alignment: .topTrailing) {
            FoldFlap().fill(accent).frame(width: 20, height: 20)
        }
    }
}

struct FoldedShape: Shape {
    let fold: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - fold, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + fold))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct FoldFlap: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Small monospaced section label.
struct Tag: View {
    let text: String
    var color: Color = Theme.grey

    init(_ text: String, color: Color = Theme.grey) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(.mono(10, weight: .bold))
            .tracking(1.5)
            .foregroundStyle(color)
    }
}

/// Standard scrolling page with the CogX header.
struct Page<Content: View>: View {
    let code: String
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Tag(code, color: Theme.orange)
                    Text(title)
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                }
                content
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(Theme.ink)
        .background(Theme.paper.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct BodyText: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(.body))
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Selectable answer row used by lessons and puzzles.
struct OptionRow: View {
    let index: Int
    let text: String
    let isSelected: Bool
    let mark: Color?
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 12) {
                Text(String(format: "%02d", index + 1))
                    .font(.mono(12, weight: .bold))
                Text(text)
                    .font(.system(.callout))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Circle()
                    .fill(isSelected ? Theme.ink : Color.clear)
                    .overlay(Circle().stroke(Theme.ink, lineWidth: 1))
                    .frame(width: 11, height: 11)
            }
            .padding(12)
        }
        .buttonStyle(KeyButtonStyle(fill: mark ?? (isSelected ? Theme.acid : Theme.key)))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct BookmarkButton: View {
    let isSaved: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
        }
        .accessibilityLabel(isSaved ? "Remove from archive" : "Save to archive")
    }
}
