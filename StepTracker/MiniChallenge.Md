# Mini-Challenge: Build PedometerView.swift

## Goal: Recreate the Step Tracker screen using SwiftUI so it matches the instructor’s version in layout, and behavior.

### What you’ll build

#### A SwiftUI screen that:

1. Shows a big live step count - DONE
2. Displays distance (km) and floors - DONE
3. Has Start / Stop / Reset Session controls - DONE
4. Includes a Mock toggle to switch between real and simulated data - DONE
5. Surfaces status and error messages - DONE

#### Constraints & design spec (aim to match)

**Layout**: Vertical stack with ~20pt spacing, padded edges - DONE
**Header row**: Title on the left, Mock toggle on the right
**Step count**: Large rounded font, monospaced digits, center aligned - DONE
**Secondary metrics**: HStack with figure.walk.motion + distance, divider, building.2 + floors (subheadline, secondary color) - DONE
**Controls**: Start (prominent), Stop (bordered), Reset Session (bordered) - DONE
**Status/Error**: Footnote; errors in red
#### ViewModel contract (assume this exists)

You can rely on these properties & methods from PedometerViewModel:
```
@Published var steps: Int
@Published var distanceMeters: Double? and helper var distanceKMText: String
@Published var floorsAscended: Int?
@Published var statusText: String
@Published var errorMessage: String?
@Published var isRunning: Bool
@Published var usingMock: Bool
func start(), func stop(), func resetSession(), func setMockMode(_ enabled: Bool)
```
**Concurrency gotcha**: PedometerViewModel is @MainActor. Initialize your @StateObject in init() to avoid the “call to main actor-isolated initializer in nonisolated context” error.

#### Functional requirements (must pass)
1. Start begins live step updates; Restart stops and starts again - DONE
2. Stop halts live updates; Reset Session zeros the session counters - DONE
3. Mock toggle seamlessly switches between real & simulated sources - DONE
4. Distance shows as X.XX km or — when unavailable - DONE
5. Floors shows an integer (use 0 if nil) - DONE
6. Status and any errors render clearly and don’t break layout - DONE
