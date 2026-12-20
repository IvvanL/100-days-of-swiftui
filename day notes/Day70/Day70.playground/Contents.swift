// ** // ** DAY 70 - BUCKET LIST - PROJECT 14 - Part 3

// ** ADDING USER LOCATIONS TO A MAP **

/*
 **Goal:** A full-screen `Map` where users tap to drop places they want to visit.

 ## Steps

 1. **Set up the map.** Add `import MapKit` and a start position (centered on the UK here):
    ```swift
    let startPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 56, longitude: -3),
            span: MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 10)
        )
    )
    ```
    Then use `Map(initialPosition: startPosition)`. You can change the style with `.mapStyle(.hybrid)`.

 2. **Detect taps.** Use `.onTapGesture { position in ... }`. It doesn't interfere with pan or zoom.
    - Tap gestures are normally bad for screen-reader users, so prefer buttons. Here a tap gesture is the only way to get the tap location.

 3. **Convert screen coordinates to map coordinates.** `onTapGesture` gives screen coordinates, so wrap the map in a `MapReader` and use its proxy:
    ```swift
    MapReader { proxy in
        Map(initialPosition: startPosition)
            .onTapGesture { position in
                if let coordinate = proxy.convert(position, from: .local) {
                    print("Tapped at \(coordinate)")
                }
            }
    }
    ```

 4. **Create a `Location` model** in `Location.swift`:
    ```swift
    struct Location: Codable, Equatable, Identifiable {
        let id: UUID
        var name: String
        var description: String
        var latitude: Double
        var longitude: Double
    }
    ```
    - `Identifiable` lets `ForEach` create many markers.
    - `Codable` makes loading and saving easy. This is why latitude and longitude are stored separately.
    - `Equatable` lets you find one location in an array.

 5. **Store the locations** in `ContentView` with `@State private var locations = [Location]()`.

 6. **Add a location on each tap:**
    ```swift
    if let coordinate = proxy.convert(position, from: .local) {
        let newLocation = Location(id: UUID(), name: "New location", description: "", latitude: coordinate.latitude, longitude: coordinate.longitude)
        locations.append(newLocation)
    }
    ```

 7. **Show markers** by using the map's content closure:
    ```swift
    Map(initialPosition: startPosition) {
        ForEach(locations) { location in
            Marker(location.name, coordinate: CLLocationCoordinate2D(latitude: location.latitude, longitude: location.longitude))
        }
    }
    ```

 ## Key takeaways
 - `MapReader` + `proxy.convert(_:from:)` turns a screen tap into a real map coordinate.
 - `Map { ForEach(...) { Marker(...) } }` builds markers from an array.
 - Keep latitude and longitude as plain `Double`s so the model stays `Codable`.
 - The code here is a starting point. Hudson says it will be expanded later (for example, to make `Location` more useful).
*/
