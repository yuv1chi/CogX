import SwiftUI

/// Analog needle dial for a value from 0 to 1.
struct Dial: View {
    let value: Double
    let label: String
    let reading: String
    var color: Color = Theme.acid

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                DialArc(fraction: 1)
                    .stroke(Color.white.opacity(0.2), style: StrokeStyle(lineWidth: 6, dash: [2, 4]))
                DialArc(fraction: clamped)
                    .stroke(color, lineWidth: 2)
                Needle(fraction: clamped)
                    .stroke(Theme.orange, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            .aspectRatio(1.7, contentMode: .fit)
            .animation(.spring(response: 0.7, dampingFraction: 0.6), value: clamped)
            Text(reading)
                .font(.mono(20, weight: .light))
                .foregroundStyle(color)
            Text(label.uppercased())
                .font(.mono(8, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(reading)")
    }

    private var clamped: Double {
        min(max(value, 0), 1)
    }
}

struct DialArc: Shape {
    var fraction: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(rect.width / 2, rect.height) - 4
        path.addArc(center: CGPoint(x: rect.midX, y: rect.maxY - 2),
                    radius: radius,
                    startAngle: .degrees(180),
                    endAngle: .degrees(180 + 180 * fraction),
                    clockwise: false)
        return path
    }
}

struct Needle: Shape {
    var fraction: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.maxY - 2)
        let length = min(rect.width / 2, rect.height) - 10
        let angle = Double.pi * (1 + fraction)
        var path = Path()
        path.move(to: center)
        path.addLine(to: CGPoint(x: center.x + length * CGFloat(cos(angle)),
                                 y: center.y + length * CGFloat(sin(angle))))
        return path
    }
}

/// Dark instrument screen that holds readouts.
struct ScreenPanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity)
            .foregroundStyle(Color.white)
            .background(RoundedRectangle(cornerRadius: 8).fill(Theme.screen))
    }
}

/// Radar plot of practice coverage, one axis per skill.
struct SkillRadar: View {
    let values: [(label: String, value: Double)]

    var body: some View {
        Canvas { context, size in
            guard values.count > 2 else { return }
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 24

            for ring in 1...4 {
                let path = polygon(center: center) { _ in radius * CGFloat(ring) / 4 }
                context.stroke(path, with: .color(Color.white.opacity(0.18)), lineWidth: 1)
            }
            let shape = polygon(center: center) { index in
                radius * CGFloat(max(values[index].value, 0.03))
            }
            context.fill(shape, with: .color(Theme.acid.opacity(0.25)))
            context.stroke(shape, with: .color(Theme.acid), lineWidth: 2)

            for index in values.indices {
                let position = point(index: index, distance: radius + 14, center: center)
                let label = Text(values[index].label)
                    .font(.mono(9, weight: .bold))
                    .foregroundColor(.white)
                context.draw(label, at: position)
            }
        }
        .frame(height: 260)
        .accessibilityLabel(values.map { "\($0.label) \(Int($0.value * 100)) percent" }.joined(separator: ", "))
    }

    private func point(index: Int, distance: CGFloat, center: CGPoint) -> CGPoint {
        let angle = 2 * Double.pi * Double(index) / Double(values.count) - Double.pi / 2
        return CGPoint(x: center.x + distance * CGFloat(cos(angle)),
                       y: center.y + distance * CGFloat(sin(angle)))
    }

    private func polygon(center: CGPoint, distance: (Int) -> CGFloat) -> Path {
        var path = Path()
        for index in values.indices {
            let next = point(index: index, distance: distance(index), center: center)
            if index == 0 {
                path.move(to: next)
            } else {
                path.addLine(to: next)
            }
        }
        path.closeSubpath()
        return path
    }
}
