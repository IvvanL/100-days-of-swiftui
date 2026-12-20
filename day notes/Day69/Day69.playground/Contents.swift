// ** DAY 69 - BUCKET LIST - PROJECT 14 - Part 2

// ** INTEGRATING MAPKIT WITH SWIFT UI **

/*
 **Setup**
 - `import MapKit`, then `Map()` shows a map.
 - Simulator shortcuts:
   - **Option + drag** pinches.
   - **Option + Shift + drag** pans two fingers; dragging up or down tilts the map.
   - **Tap, then tap and drag** gives a single-finger zoom.

 **Basic customization**
 - **Map style:** `.mapStyle(.imagery)` (satellite), `.hybrid` (satellite plus streets), or `.hybrid(elevation: .realistic)` (3D).
 - **Interaction modes:** `Map(interactionModes: [.rotate, .zoom])` limits what users can do. `[]` fixes the map completely.

 **Camera position**
 - **Initial position only:**
   ```swift
   let position = MapCameraPosition.region(
       MKCoordinateRegion(
           center: CLLocationCoordinate2D(latitude: 51.507222, longitude: -0.1275),
           span: MKCoordinateSpan(latitudeDelta: 1, longitudeDelta: 1)))
   Map(initialPosition: position)
   ```
 - **Changeable position:** mark it `@State` and pass a binding with `Map(position: $position)`. Buttons can then set `position` to jump to other places.
 - **Reading the position:** the binding doesn't update as the user moves the map. Use `.onMapCameraChange { context in print(context.region) }` instead.
   - The default fires when movement ends.
   - `frequency: .continuous` fires while the map moves.
   - Prefer the default for things like searches, so they run only after the user stops.

 **Annotations**
 1. Define an `Identifiable` type:
    ```swift
    struct Location: Identifiable {
        let id = UUID()
        var name: String
        var coordinate: CLLocationCoordinate2D
    }
    ```
 2. Make an array of locations.
 3. Add them as map content:
    ```swift
    Map {
        ForEach(locations) { location in
            Marker(location.name, coordinate: location.coordinate)
        }
    }
    ```
 - `Marker` is the standard red balloon. The map auto-adjusts to show all markers.
 - Use `Annotation(name, coordinate:) { customView }` for a fully custom view. Add `.annotationTitles(.hidden)` to hide the default title.

 **Handling taps**
 - `onTapGesture` gives screen coordinates only.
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
*/

// ** USING TOUCH ID AND FACE ID WITH SWIFTUI **

/*
 **Setup**
 - Face ID needs a usage description in project options: Target > Info tab > add **"Privacy - Face ID Usage Description"** (e.g. "We need to unlock your data.").
 - Touch ID's reason is passed in code instead.
 - `import LocalAuthentication`

 **Why it's a bit awkward**
 - This is an Objective-C API. Errors come back as `NSError`, which is passed in and modified inside the function rather than returned.
 - In Swift you mark that with `&` (`&error`).

 **The four steps in `authenticate()`**
 1. Create an `LAContext`.
 2. Ask whether biometrics are possible with `canEvaluatePolicy`. This matters because some devices, like the iPod touch, have neither Touch ID nor Face ID.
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

 **Connecting it to SwiftUI**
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

 **Testing in the simulator**
 - The simulator isn't opted in to biometrics by default, so you'll just see "Locked" and it fails silently. The example code gives no error messages.
 - Enable it under **Features > Face ID > Enrolled**, then relaunch the app.
 - Trigger results with **Features > Face ID > Matching Face / Non-matching Face**.

 **Important**
 - Always provide a fallback for users who can't use biometrics, such as a passcode screen. You have to build this yourself.
*/
