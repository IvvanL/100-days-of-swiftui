// ** DAY 68 - BUCKET LIST - PROJECT 14 - Part 1

// ** ADDING CONFORMANCE TO COMPARABLE FOR CUSTOM TYPES**

/*
 **Problem**
 - `[1, 5, 3].sorted()` works because `Int` already conforms to `Comparable`.
 - A custom struct like `User` can't use `sorted()` with no arguments, because Swift doesn't know whether to sort by first name, last name or something else.

 **Closure approach (works, but not ideal)**
 - `users.sorted { $0.lastName < $1.lastName }`
 - It puts model logic in the SwiftUI view code.
 - Copy-pasting the closure means every copy has to change if the sorting rules change.

 **Better approach: conform to `Comparable`**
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

 **Key points**
 - `<` is the "less than" operator. Defining it for your own type is **operator overloading**.
 - `lhs` and `rhs` stand for left-hand side and right-hand side, the two operands of `<`.
 - The method must return a `Bool`. There is no "equal" result, because equality is handled by `Equatable`.
 - It must be `static`, because it's called on the type itself rather than on an instance.
 - You can compare as many properties as you like inside it, as long as it ends in `true` or `false`.
 - Conforming to `Comparable` also gives you `>` for free. Swift flips the result of `<`.

 **Why it's better**
 - The sorting logic lives in the model, not the view.
 - There's one place to change it, and every `sorted()` call picks up the change.
*/
