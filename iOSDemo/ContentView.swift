import SwiftUI

struct ContentView: View {
    @State private var report = DiagnosticReport.collect()
    @State private var showingShareSheet = false

    var body: some View {
        NavigationStack {
            List {
                Section("Device") {
                    valueRow("Model identifier", report.deviceModelIdentifier)
                    valueRow("Device type", report.deviceType)
                    valueRow("iOS version", report.systemVersion)
                    valueRow("App build", report.appBuildMetadata)
                }

                Section("Framework check") {
                    HStack {
                        Text("IOSurface framework path")
                        Spacer()
                        Label(
                            report.iosurfaceFrameworkPathPresent ? "Present" : "Not found",
                            systemImage: report.iosurfaceFrameworkPathPresent ? "checkmark.circle.fill" : "xmark.circle"
                        )
                        .foregroundStyle(report.iosurfaceFrameworkPathPresent ? .green : .secondary)
                    }
                    Text("This checks only whether the framework path exists. It does not test exploitability or kernel access.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Report") {
                    Text("Generated: \(report.generatedAt)")
                        .font(.footnote.monospaced())
                    Button {
                        showingShareSheet = true
                    } label: {
                        Label("Export diagnostic report", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        report = DiagnosticReport.collect()
                    } label: {
                        Label("Run checks again", systemImage: "arrow.clockwise")
                    }
                }

                Section("Scope and limitations") {
                    Text(report.scope)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("iOS Diagnostics")
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [report.formattedText])
            }
        }
    }

    private func valueRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
