import SwiftUI
import UIKit

/// CogX palette: warm paper, charcoal, and a few signal colours.
enum Theme {
    static let paper = Color(red: 0.945, green: 0.925, blue: 0.878)
    static let card = Color(red: 0.975, green: 0.962, blue: 0.925)
    static let chassis = Color(red: 0.855, green: 0.835, blue: 0.790)
    static let key = Color(red: 0.920, green: 0.905, blue: 0.865)
    static let ink = Color(red: 0.102, green: 0.102, blue: 0.110)
    static let screen = Color(red: 0.055, green: 0.060, blue: 0.070)
    static let grey = Color(red: 0.420, green: 0.405, blue: 0.375)
    static let blue = Color(red: 0.110, green: 0.290, blue: 0.900)
    static let acid = Color(red: 0.720, green: 0.940, blue: 0.180)
    static let orange = Color(red: 0.940, green: 0.360, blue: 0.090)
    static let magenta = Color(red: 0.830, green: 0.130, blue: 0.520)
    static let teal = Color(red: 0.040, green: 0.480, blue: 0.360)
    static let mustard = Color(red: 0.830, green: 0.650, blue: 0.080)
}

extension Font {
    /// Instrument readouts and labels.
    static func mono(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

@MainActor
enum Haptics {
    private static var isEnabled: Bool {
        UserDefaults.standard.object(forKey: "hapticsOn") as? Bool ?? true
    }

    static func tap() {
        guard isEnabled else { return }
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 0.7)
    }

    static func success() {
        guard isEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard isEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
