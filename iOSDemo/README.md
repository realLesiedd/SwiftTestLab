# iOS Diagnostics app source

This folder contains a minimal SwiftUI iOS app.

## Files

- `IOSDiagnosticsApp.swift` — app entry point.
- `ContentView.swift` — device summary, framework-path check, refresh and report export.
- `DiagnosticReport.swift` — collects the report using public iOS APIs.

## Scope

The app reads the device model identifier with `sysctlbyname("hw.machine")`, reads the iOS version through `UIDevice`, reads the app build string from its own bundle, and checks whether the IOSurface framework path exists.

It does not load private frameworks, invoke exploit code, access kernel memory, assess CVE exploitability, or test jailbreak compatibility. A present framework path is not evidence of a vulnerability.

## Build

Add these three Swift files to a new iOS App target in Xcode or an iOS-capable build service. Use Swift 5.9 or later and an iOS deployment target supported by the installed Xcode SDK. Code signing is required to install an IPA on a physical iPhone.
