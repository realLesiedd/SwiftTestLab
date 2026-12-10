# SwiftTestLab

A small, harmless Swift starter project for testing a Swift build pipeline.

## Contents

- `Package.swift` — Swift Package Manager manifest.
- `Sources/QuartzHarbor/main.swift` — command-line Swift example with generated fictional names and sample calculations.
- `iOSDemo/ContentView.swift` — standalone SwiftUI view to copy into an iOS app project.

## Build the command-line sample

On a Mac with Swift installed:

```sh
swift build
swift run
```

This repository contains source code, not a prebuilt IPA. Building an iOS IPA requires an iOS app project, the Apple SDK, and code signing. The SwiftUI example is a starting point, not a complete signed iOS app.

All generated names and sample values are fictional.