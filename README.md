# CogX

Upgrade the way you think. A native iOS app (SwiftUI + SwiftData), fully offline, no third-party packages.

## Requirements
- A Mac with **Xcode 16 or newer** (older versions cannot open this project)
- iOS 17 or newer (simulator or iPhone)

## Run it
1. `git clone <repository-url>`
2. Open `CogX.xcodeproj`.
3. At the top of Xcode, choose the **CogX** scheme and an iPhone simulator.
4. Press **⌘R**.

If there are no simulators in the list, install the iOS platform in Xcode > Settings > Components.

**Tests:** press ⌘U.

**On a real iPhone:** select the CogX target > Signing & Capabilities, choose your team, and change the bundle identifier from `com.example.cogx` to something unique.

## Layout
| Folder | Contents |
|---|---|
| `CogX/App` | Entry point and navigation |
| `CogX/DesignSystem` | Colours, type, keys, dials, diagrams |
| `CogX/Models` | Content and SwiftData models |
| `CogX/Content` | Lessons, puzzles, daily text |
| `CogX/Engine` | XP, streaks, ranks, achievements |
| `CogX/Services` | Database writes |
| `CogX/Features` | Screens |
| `CogXTests` | Unit tests |

Screens read the database with SwiftData's `@Query` and pass the records to `ProgressEngine`, which holds the rules. Writes go through `ProgressStore`. This keeps the app small without a view model per screen.

New `.swift` files placed inside `CogX/` are picked up by Xcode automatically.

To add a puzzle or lesson, append to the matching array in `CogX/Content`. Keep each `id` unique and never rename one after release, since progress is stored against it.

See `docs/PRODUCT.md` for product direction and roadmap.
