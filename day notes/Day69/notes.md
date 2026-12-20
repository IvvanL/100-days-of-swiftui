# Day 69 - Bucket List - project 14 part 2

1. Integrating MapKit with SwiftUI
2. Using Touch ID and Face ID with SwiftUI

---

## 1. Integrating MapKit with SwiftUI

### Setup
- `import MapKit`, then `Map()` shows a map.
- Simulator shortcuts:
  - **Option + drag**: two-finger pinch.
  - **Option + Shift + drag**: two-finger pan. Dragging up/down tilts the map.
  - **Tap, then tap and drag**: single-finger zoom.

### Basic customization
- **Map style:** `.mapStyle(.imagery)` (satellite), `.hybrid` (satellite plus streets), `.hybrid(elevation: .realistic)` (3D).
- **Interaction modes:** `Map(interactionModes: [.rotate, .zoom])` limits what users can do. `[]` fixes the map completely.

### Camera position
Initial position only:

```swift
let position = MapCameraPosition.region(
    MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 51.507222, longitude: -0.1275),
        span: MKCoordinateSpan(latitudeDelta: 1, longitudeDelta: 1)
    )
)

Map(initialPosition: position)
```

- To change the position over time, mark it `@State` and pass a binding: `Map(position: $position)`. Buttons can then set `position` to jump to other places.
- The binding doesn't update as the user moves the map. Use `.onMapCameraChange` to read the position:

```swift
Map(position: $position)
    .onMapCameraChange { context in
        print(context.region)
    }
```

- Default: fires when movement ends. `frequency: .continuous` fires during movement.
- Prefer the default for things like searches, so they run only once the user stops moving.

### Annotations
1. Define an `Identifiable` type:

```swift
struct Location: Identifiable {
    let id = UUID()
    var name: String
    var coordinate: CLLocationCoordinate2D
}
```

2. Create an array of locations.
3. Add them as map content:

```swift
Map {
    ForEach(locations) { location in
        Marker(location.name, coordinate: location.coordinate)
    }
}
```

- `Marker` is the standard red balloon. The map auto-adjusts to show all markers.
- For a custom view, use `Annotation`, and hide the default title with `.annotationTitles(.hidden)`:

```swift
Annotation(location.name, coordinate: location.coordinate) {
    Text(location.name)
        .font(.headline)
        .padding()
        .background(.blue)
        .foregroundStyle(.white)
        .clipShape(.capsule)
}
.annotationTitles(.hidden)
```

### Handling taps
- `onTapGesture` only gives screen coordinates.
- Wrap the map in `MapReader` to get a `MapProxy`, which converts screen positions to map coordinates:

```swift
MapReader { proxy in
    Map()
        .onTapGesture { position in
            if let coordinate = proxy.convert(position, from: .local) {
                print(coordinate)
            }
        }
}
```

- `.local` means the tap position is relative to the map's top-left corner, not the whole screen.

---

## 2. Using Touch ID and Face ID with SwiftUI

### Setup
- Add **"Privacy - Face ID Usage Description"** in the target's Info tab (e.g. "We need to unlock your data.").
- Touch ID's reason is passed in code instead.
- `import LocalAuthentication`

### Why it's a bit awkward
- This is an Objective-C API. Errors come back as `NSError`, which is passed in and modified inside the function rather than returned.
- In Swift you mark that with `&` (`&error`).

### The four steps in `authenticate()`
1. Create an `LAContext`.
2. Ask whether biometrics are possible with `canEvaluatePolicy`. Some devices, like the iPod touch, have neither Touch ID nor Face ID.
3. If so, call `evaluatePolicy` with a reason and a completion closure.
4. The closure reports success or failure, plus the error if it failed.

```swift
func authenticate() {
    let context = LAContext()
    var error: NSError?

    if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
        let reason = "We need to unlock your data."

        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
            if success {
                isUnlocked = true
            } else {
                // there was a problem
            }
        }
    } else {
        // no biometrics
    }
}
```

### Connecting it to SwiftUI

```swift
@State private var isUnlocked = false

VStack {
    if isUnlocked {
        Text("Unlocked")
    } else {
        Text("Locked")
    }
}
.onAppear(perform: authenticate)
```

### Testing in the simulator
- The simulator isn't opted in to biometrics by default, so you'll just see "Locked" and it fails silently.
- Enable it under **Features > Face ID > Enrolled**, then relaunch the app.
- Trigger results with **Features > Face ID > Matching Face / Non-matching Face**.

### Important
- Always provide a fallback for users who can't use biometrics, such as a passcode screen. You have to build this yourself.
