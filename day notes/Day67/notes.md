# Day 67 - Instafilter - project 13 part 6 - Challenge

## Challenge list
1. Disable the Slider and Change Filter button when no image is selected. ✅ Done
2. Add more than one slider to control each input key (e.g. radius and intensity). ✅ Done
3. Explore the Core Image filters and add three of my choosing to the app. ✅ Done

## Part 1: Disable Slider and Change Filter button when no image is selected

### Goal
Grey out the Slider and the "Change Filter" button until the user has picked a photo.

### Solution
Use the `.disabled(_:)` modifier, which takes a Bool (`true` = disabled).

```swift
HStack {
    Text("Intensity")
    Slider(value: $filterIntensity)
        .onChange(of: filterIntensity, applyProcessing)
        .disabled(processedImage == nil)
}

HStack {
    Button("Change Filter", action: changeFilter)
        .disabled(processedImage == nil)

    Spacer()

    if let processedImage {
        ShareLink(item: processedImage, preview: SharePreview("Instafilter image", image: processedImage))
    }
}
```

### What I learned
- `.disabled()` is attached like any other modifier, and `true` means the control is off.
- `selectedItem` becomes non-nil as soon as the user picks a photo, even if loading it fails.
- `processedImage` only becomes non-nil after the image has loaded and been processed, so it's the safer condition for "there is something to edit."
- Comparing an optional to `nil` (`== nil`) gives a Bool, which is what `.disabled()` needs.

### Tested
- [x] On launch, the Change Filter button is greyed out
- [x] On launch, the slider is greyed out
- [x] After picking a photo, both controls become usable

## Part 2: Separate sliders for each input key

### Goal
Control each filter input key (intensity, radius) with its own slider, and grey out sliders that don't apply to the current filter.

### Solution
- Added `@State private var radiusIntensity = 50.0` alongside `filterIntensity`.
- `applyProcessing()` now reads radius from `radiusIntensity` instead of `filterIntensity * 200`.
- Radius slider uses `in: 0...100` so the range matches what the filter needs.

```swift
HStack {
    Text("Intensity")
    Slider(value: $filterIntensity)
        .onChange(of: filterIntensity, applyProcessing)
        .disabled(processedImage == nil || (!currentFilter.inputKeys.contains(kCIInputIntensityKey) && !currentFilter.inputKeys.contains(kCIInputScaleKey)))
}
HStack {
    Text("Radius")
    Slider(value: $radiusIntensity, in: 0...100)
        .onChange(of: radiusIntensity, applyProcessing)
        .disabled(processedImage == nil || !currentFilter.inputKeys.contains(kCIInputRadiusKey))
}
```

### What I learned
- `.disabled()` is true when ANY piece joined by `||` is true, so each piece must mean "a reason to disable."
- `currentFilter.inputKeys.contains(key)` tells me whether a filter supports an input. `!` flips it to "does not support."
- The Intensity slider drives two keys (intensity and scale), so it should only be disabled when the filter has **neither** (`!A && !B`).
- `currentFilter` is `@State`, so changing the filter re-evaluates `.disabled` automatically.
- A slider's range (`in:`) replaces the old multiplier trick, and the starting value should sit inside that range.

### Tested
- [x] Sepia: Intensity usable, Radius greyed out
- [x] Gaussian Blur: Intensity greyed out, Radius usable
- [x] Pixellate: Intensity usable, Radius greyed out

## Part 3: Add three new Core Image filters

### Filters added
- `CIFilter.bloom()`: has intensity and radius keys, so both sliders work
- `CIFilter.comicEffect()`: no adjustable keys, so both sliders are greyed out
- `CIFilter.photoEffectNoir()`: no adjustable keys, so both sliders are greyed out

```swift
Button("Bloom") { setFilter(CIFilter.bloom() )}
Button("Comic Effect") { setFilter(CIFilter.comicEffect() )}
Button("Noir") { setFilter(CIFilter.photoEffectNoir() )}
```

### What I learned
- Each filter exposes different input keys, so the same sliders don't apply to every filter.
- Filters with no adjustable keys (Comic Effect, Noir) apply a fixed look, and the `inputKeys` checks from part 2 correctly grey out the sliders.
- Adding a filter only takes one `Button` line, since `applyProcessing()` already handles whichever keys the filter has.

### Tested
- [x] Bloom: Intensity and Radius both change the result
- [x] Comic Effect: sliders greyed out, photo changes
- [x] Noir: sliders greyed out, photo changes
