import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case home, learn, puzzles, archive, profile

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "HOME"
        case .learn: return "LEARN"
        case .puzzles: return "LAB"
        case .archive: return "ARCHIVE"
        case .profile: return "PROFILE"
        }
    }
}

/// Five screens that stay alive behind a hardware-style key row, so each keeps its navigation state.
struct RootView: View {
    let storageFailed: Bool
    @State private var tab: AppTab = .home

    init(storageFailed: Bool) {
        self.storageFailed = storageFailed
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                ForEach(AppTab.allCases) { item in
                    NavigationStack {
                        screen(for: item)
                    }
                    .opacity(tab == item ? 1 : 0)
                    .allowsHitTesting(tab == item)
                    .accessibilityHidden(tab != item)
                }
            }
            HardwareBar(selection: $tab)
        }
        .background(Theme.paper.ignoresSafeArea())
    }

    @ViewBuilder
    private func screen(for item: AppTab) -> some View {
        switch item {
        case .home: HomeView(selectedTab: $tab)
        case .learn: LearnView()
        case .puzzles: PuzzlesView()
        case .archive: ArchiveView()
        case .profile: ProfileView(storageFailed: storageFailed)
        }
    }
}

struct HardwareBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 6) {
            ForEach(AppTab.allCases) { item in
                Button {
                    Haptics.tap()
                    selection = item
                } label: {
                    VStack(spacing: 3) {
                        Text("\(item.rawValue + 1)")
                            .font(.mono(15, weight: .bold))
                        Text(item.title)
                            .font(.mono(8))
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(KeyButtonStyle(fill: selection == item ? Theme.ink : Theme.key,
                                            text: selection == item ? Theme.paper : Theme.ink))
                .accessibilityLabel(item.title.capitalized)
                .accessibilityAddTraits(selection == item ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(Theme.chassis.ignoresSafeArea(edges: .bottom))
    }
}
