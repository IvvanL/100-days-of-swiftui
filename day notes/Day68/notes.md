# Day 68 - Bucket List - project 14 part 1

## Contents

1. [Adding conformance to Comparable for custom types](#adding-conformance-to-comparable-for-custom-types)
2. [Writing data to the documents directory](#writing-data-to-the-documents-directory)
3. [Switching view states with enums](#switching-view-states-with-enums)

---

## Adding conformance to Comparable for custom types

### Problem

- `[1, 5, 3].sorted()` works because `Int` already conforms to `Comparable`.
- A custom struct like `User` can't use `sorted()` with no arguments, because Swift doesn't know whether to sort by first name, last name or something else.

### Closure approach (works, but not ideal)

```swift
users.sorted { $0.lastName < $1.lastName }
```

- It puts model logic in the SwiftUI view code.
- Copy-pasting the closure means every copy has to change if the sorting rules change.

### Better approach: conform to `Comparable`

1. Add `Comparable` to the type's declaration.
2. Add a `static func <` that takes two users and returns a `Bool`.

```swift
struct User: Identifiable, Comparable {
    let id = UUID()
    var firstName: String
    var lastName: String

    static func <(lhs: User, rhs: User) -> Bool {
        lhs.lastName < rhs.lastName
    }
}
```

After that, `users.sorted()` works anywhere.

### Key points

- `<` is the "less than" operator. Defining it for your own type is **operator overloading**.
- `lhs` and `rhs` stand for left-hand side and right-hand side, the two operands of `<`.
- The method must return a `Bool`. There is no "equal" result, because equality is handled by `Equatable`.
- It must be `static`, because it's called on the type itself rather than on an instance.
- You can compare as many properties as you like inside it, as long as it ends in `true` or `false`.
- Conforming to `Comparable` also gives you `>` for free. Swift flips the result of `<`.

### Why it's better

- The sorting logic lives in the model, not the view.
- There's one place to change it, and every `sorted()` call picks up the change.

---

## Writing data to the documents directory

### Context

This is a middle ground between `UserDefaults` (small settings or JSON) and SwiftData (relationships, sorting, filtering). You write data straight to a file. It's a common approach in real apps.

**Why not `UserDefaults` here:** There's no limit to how much data users can create, and `UserDefaults` is meant for simple settings.

### Key points

- Every app gets a documents directory for any files it wants. It's included in iCloud backups, so the data is restored on a new device.
- iOS apps are sandboxed in a container with a hard-to-guess path. Don't guess the path. Use `URL.documentsDirectory`.
- The directory is deleted when the app is deleted. Storage is effectively unlimited, but users can see your app's size in Settings, so be considerate.

### Writing data

`write(to:options:)` takes a URL and a list of options. Reading uses `String(contentsOf:)` and `Data(contentsOf:)`.

The two recommended options:

- **`.atomic`** writes to a temporary file, then renames it. Either the whole file is there or nothing is, so another part of the app can't read a half-written file.
- **`.completeFileProtection`** encrypts the file and only lets the app read it while the device is unlocked.

### Example code

```swift
Button("Read and Write") {
    let data = Data("Test Message".utf8)
    let url = URL.documentsDirectory.appending(path: "message.txt")

    do {
        try data.write(to: url, options: [.atomic, .completeFileProtection])
        let input = try String(contentsOf: url)
        print(input)
    } catch {
        print(error.localizedDescription)
    }
}
```

Tapping the button writes the string to `message.txt`, reads it back, and prints it in Xcode's debug area.

---

## Switching view states with enums

### Core idea

Use an enum to represent the possible states of a screen. Then show a different child view for each state. This keeps view code small and easy to maintain, and it's a good way to start thinking about SwiftUI architecture.

### Conditional views basics

```swift
if Bool.random() {
    Rectangle()
} else {
    Circle()
}
```

> **Tip:** Returning different view types only works inside `body`, or with `@ViewBuilder` or `Group`.

### Two-part approach

**1. Define an enum for the states** (it can be nested):

```swift
enum LoadingState {
    case loading, success, failed
}
```

**2. Create a separate view for each state.** Here they're simple `Text` views, but they could hold anything. They can be nested or standalone, depending on whether you'll reuse them and how big the app is.

```swift
struct LoadingView: View {
    var body: some View { Text("Loading...") }
}

struct SuccessView: View {
    var body: some View { Text("Success!") }
}

struct FailedView: View {
    var body: some View { Text("Failed.") }
}
```

### Wire it up in `ContentView`

Store the current state:

```swift
@State private var loadingState = LoadingState.loading
```

Then show the matching view with `if` / `else if`:

```swift
if loadingState == .loading {
    LoadingView()
} else if loadingState == .success {
    SuccessView()
} else if loadingState == .failed {
    FailedView()
}
```

Or, preferably, with `switch`:

```swift
switch loadingState {
case .loading: LoadingView()
case .success: SuccessView()
case .failed:  FailedView()
}
```

### Why `switch` is better

Swift checks that every case is handled. If you add a new case to the enum later, the compiler tells you to handle it.

### Takeaway

`ContentView` becomes a thin wrapper that tracks the current state and picks the right child view. It doesn't need to know what loading, success, or failure look like, so it doesn't grow out of control as the app grows.
