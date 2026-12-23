import SwiftUI

/// Draws a `Diagram` on an instrument screen. Parts appear one after another.
struct DiagramView: View {
    let diagram: Diagram
    @State private var visible = 0

    init(diagram: Diagram) {
        self.diagram = diagram
    }

    var body: some View {
        ScreenPanel {
            content
        }
        .task {
            for step in visible..<partCount {
                try? await Task.sleep(for: .milliseconds(180))
                if Task.isCancelled { return }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                    visible = step + 1
                }
            }
        }
    }

    private var partCount: Int {
        switch diagram {
        case .sequence(let items): return items.count
        case .flow(let steps): return steps.count
        case .table(_, let rows): return rows.count
        case .bars(let bars): return bars.count
        case .dots: return 1
        }
    }

    @ViewBuilder
    private var content: some View {
        switch diagram {
        case .sequence(let items):
            sequence(items)
        case .flow(let steps):
            flow(steps)
        case .table(let header, let rows):
            table(header: header, rows: rows)
        case .bars(let bars):
            barChart(bars)
        case .dots(let total, let marked, let highlighted, let caption):
            dots(total: total, marked: marked, highlighted: highlighted, caption: caption)
        }
    }

    private func sequence(_ items: [String]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)], spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Text(item)
                    .font(.mono(18, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(item == "?" ? Theme.orange : Theme.acid)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.35)))
                    .opacity(index < visible ? 1 : 0)
                    .rotation3DEffect(.degrees(index < visible ? 0 : 90), axis: (x: 1, y: 0, z: 0))
            }
        }
    }

    private func flow(_ steps: [String]) -> some View {
        VStack(spacing: 6) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                VStack(spacing: 6) {
                    if index > 0 {
                        Image(systemName: "arrow.down")
                            .foregroundStyle(Theme.orange)
                    }
                    Text(step)
                        .font(.mono(12))
                        .multilineTextAlignment(.center)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.acid))
                }
                .opacity(index < visible ? 1 : 0)
                .offset(y: index < visible ? 0 : -8)
            }
        }
    }

    private func table(header: [String], rows: [[String]]) -> some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            GridRow {
                ForEach(Array(header.enumerated()), id: \.offset) { _, cell in
                    Text(cell)
                        .font(.mono(10, weight: .bold))
                        .foregroundStyle(Theme.orange)
                }
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                GridRow {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                        Text(cell)
                            .font(.mono(12))
                            .multilineTextAlignment(.center)
                    }
                }
                .opacity(index < visible ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func barChart(_ bars: [Bar]) -> some View {
        let largest = max(bars.map(\.value).max() ?? 1, 1)
        return VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(bars.enumerated()), id: \.offset) { index, bar in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(bar.label)
                        Spacer()
                        Text(bar.display).foregroundStyle(Theme.acid)
                    }
                    .font(.mono(11))
                    GeometryReader { proxy in
                        Rectangle()
                            .fill(Theme.acid)
                            .frame(width: index < visible ? proxy.size.width * bar.value / largest : 0)
                    }
                    .frame(height: 8)
                }
            }
        }
    }

    private func dots(total: Int, marked: Int, highlighted: Int, caption: String) -> some View {
        VStack(spacing: 10) {
            Canvas { context, size in
                let columns = 20
                let rows = max(1, (total + columns - 1) / columns)
                let cell = CGSize(width: size.width / CGFloat(columns), height: size.height / CGFloat(rows))
                for index in 0..<total {
                    let rect = CGRect(x: CGFloat(index % columns) * cell.width + 2,
                                      y: CGFloat(index / columns) * cell.height + 2,
                                      width: min(cell.width, cell.height) - 4,
                                      height: min(cell.width, cell.height) - 4)
                    let color: Color
                    if index < highlighted {
                        color = Theme.orange
                    } else if index < marked {
                        color = Theme.acid
                    } else {
                        color = Color.white.opacity(0.2)
                    }
                    context.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
            .aspectRatio(2, contentMode: .fit)
            .opacity(visible > 0 ? 1 : 0)
            Text(caption)
                .font(.mono(11))
                .multilineTextAlignment(.center)
        }
    }
}
