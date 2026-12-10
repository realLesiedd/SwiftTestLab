import SwiftUI

struct ContentView: View {
    @State private var generatedName = "AmberKestrel"

    private let names = [
        "AmberKestrel", "VelvetOrbit", "CobaltFern",
        "SilverComet", "QuietHarbor", "PixelMeadow"
    ]

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "swift")
                .font(.system(size: 54))
                .foregroundStyle(.orange)

            Text("SwiftTestLab")
                .font(.largeTitle.bold())

            Text("Generated codename")
                .foregroundStyle(.secondary)

            Text(generatedName)
                .font(.title2.monospaced())
                .accessibilityIdentifier("generated-codename")

            Button("Generate another") {
                generatedName = names.randomElement() ?? "Northstar"
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
