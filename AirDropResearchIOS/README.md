# AirDrop Research iOS

Native SwiftUI offline research companion.

Modules:
- Import and search user-selected iOS diagnostic text exports for configured indicator strings.
- Parse user-selected DER X.509 certificates using Apple's public Security.framework.
- Run a synthetic trust-decision simulator.

Limitations: the app cannot monitor AirDrop, inspect private iOS daemon processes, read arbitrary system logs, impersonate Apple Accounts, extract device credentials or exploit iOS. A log match is not proof of compromise. Certificate parsing is not certificate trust validation.

## iPhone-only build
The GitHub Actions workflow builds an unsigned device IPA on a hosted macOS runner. Download the workflow artifact from Actions and sign it using AltStore or another signing tool with your own Apple ID. The unsigned IPA cannot be installed directly on a standard iPhone. Free provisioning commonly expires after 7 days.
