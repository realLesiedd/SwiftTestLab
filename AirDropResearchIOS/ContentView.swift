import SwiftUI
import UniformTypeIdentifiers
import Security
import CoreFoundation

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView().tabItem { Label("Overview", systemImage: "shield.lefthalf.filled") }
            LogAnalyzerView().tabItem { Label("Log Lab", systemImage: "doc.text.magnifyingglass") }
            CertificateLabView().tabItem { Label("TLS Lab", systemImage: "lock.shield") }
            SimulatorView().tabItem { Label("Simulator", systemImage: "point.3.connected.trianglepath.dotted") }
            ShareTestView().tabItem { Label("Share Test", systemImage: "square.and.arrow.up") }
        }
        .tint(.cyan)
        .preferredColorScheme(.dark)
    }
}

struct DashboardView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("AIRDROP RESEARCH", systemImage: "waveform.path.ecg")
                            .font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(.cyan)
                        Text("Security\nWorkbench").font(.system(size: 34, weight: .bold, design: .rounded))
                        Text("Offline research tools for exported diagnostics and controlled test data.")
                            .foregroundStyle(.secondary)
                    }
                    HStack(spacing: 12) {
                        MetricCard(value: "3", title: "Research labs", symbol: "square.grid.2x2")
                        MetricCard(value: "0", title: "Confirmed threats", symbol: "checkmark.shield")
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("RESEARCH MODULES").font(.caption.weight(.bold)).tracking(1.2).foregroundStyle(.secondary)
                        ModuleRow(number: "01", title: "iOS Log Analyser", detail: "Inspect imported diagnostic text", symbol: "doc.text.magnifyingglass")
                        ModuleRow(number: "02", title: "TLS Certificate Lab", detail: "Parse a supplied DER certificate", symbol: "lock.shield")
                        ModuleRow(number: "03", title: "AirDrop Simulator", detail: "Explore synthetic trust decisions", symbol: "point.3.connected.trianglepath.dotted")
                    }
                    Label("This app cannot monitor AirDrop or access private iOS daemon logs. It analyses files you explicitly import.", systemImage: "info.circle")
                        .font(.footnote).foregroundStyle(.secondary)
                        .padding().frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
                }.padding()
            }
            .background(Color(red: 0.035, green: 0.055, blue: 0.09))
            .navigationBarHidden(true)
        }
    }
}

struct MetricCard: View {
    let value: String
    let title: String
    let symbol: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol).foregroundStyle(.cyan)
            Text(value).font(.largeTitle.bold()).monospacedDigit()
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding()
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
    }
}

struct ModuleRow: View {
    let number: String
    let title: String
    let detail: String
    let symbol: String
    var body: some View {
        HStack(spacing: 14) {
            Text(number).font(.headline.monospaced()).foregroundStyle(.cyan)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: symbol).font(.title3).foregroundStyle(.cyan)
        }
        .padding().background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct LogAnalyzerView: View {
    @State private var contents = ""
    @State private var fileName = "No file selected"
    @State private var showingImporter = false
    @State private var matches: [String] = []
    @State private var scanned = false

    private let indicators = [
        "Failed to extract certificate #0",
        "Found same account match",
        "Ask request END - Accept"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Import a diagnostic text export").font(.headline)
                    Text("Choose a .log or .txt file. Analysis happens locally; file contents are not uploaded.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Button { showingImporter = true } label: {
                        Label("Choose log file", systemImage: "folder")
                            .frame(maxWidth: .infinity).padding()
                            .background(.cyan.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))
                    }
                    Text(fileName).font(.caption).foregroundStyle(.secondary)
                    if !contents.isEmpty {
                        Button("Analyse imported text") { analyse() }
                            .buttonStyle(.borderedProminent)
                    }
                    if scanned {
                        Text("Analysis results").font(.headline)
                        if matches.isEmpty {
                            Label("No configured indicator strings found", systemImage: "checkmark.shield")
                                .foregroundStyle(.green)
                        } else {
                            ForEach(matches, id: \.self) { item in
                                Label(item, systemImage: "exclamationmark.triangle")
                                    .font(.subheadline).padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        Text("A string match is not proof of compromise. Correlate timestamps, device context and trusted forensic evidence.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }.padding()
            }
            .navigationTitle("iOS Log Lab")
            .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.plainText, .text, UTType(filenameExtension: "log") ?? .plainText]) { result in
                do {
                    let url = try result.get()
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    contents = try String(contentsOf: url, encoding: .utf8)
                    fileName = url.lastPathComponent
                    scanned = false
                } catch { fileName = "Import failed: \\(error.localizedDescription)" }
            }
        }
    }

    private func analyse() {
        let lower = contents.lowercased()
        matches = indicators.filter { lower.contains($0.lowercased()) }
        scanned = true
    }
}

struct CertificateLabView: View {
    @State private var showingImporter = false
    @State private var resultText = "Import a DER-encoded X.509 certificate (.der or .cer) to inspect whether iOS Security.framework can parse it."
    @State private var status: Bool?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "lock.shield").font(.system(size: 42)).foregroundStyle(.cyan)
                Text("X.509 Certificate Parser").font(.title2.bold())
                Text("Parses a certificate supplied by you using Apple's public Security framework. It does not connect to AirDrop or validate an Apple identity.")
                    .foregroundStyle(.secondary)
                Button { showingImporter = true } label: {
                    Label("Import DER / CER certificate", systemImage: "doc.badge.plus")
                        .frame(maxWidth: .infinity).padding()
                }.buttonStyle(.borderedProminent)
                if let status {
                    Label(status ? "Certificate parsed" : "Certificate could not be parsed",
                          systemImage: status ? "checkmark.circle" : "xmark.octagon")
                        .foregroundStyle(status ? .green : .orange).font(.headline)
                }
                Text(resultText).font(.footnote).textSelection(.enabled)
                    .padding().frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                Spacer()
            }.padding().navigationTitle("TLS Certificate Lab")
            .fileImporter(isPresented: $showingImporter, allowedContentTypes: [UTType(filenameExtension: "der") ?? .data, UTType(filenameExtension: "cer") ?? .data, .data]) { result in
                inspect(result)
            }
        }
    }

    private func inspect(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let access = url.startAccessingSecurityScopedResource()
            defer { if access { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            guard let certificate = SecCertificateCreateWithData(nil, data as CFData) else {
                status = false
                resultText = "Security.framework rejected the supplied data as an X.509 certificate."
                return
            }
            status = true
            let summary = SecCertificateCopySubjectSummary(certificate) as String? ?? "Subject summary unavailable"
            resultText = "File: \\(url.lastPathComponent)\nBytes: \\(data.count)\nSubject: \\(summary)\n\nParse success only means the certificate structure was accepted. It does not establish trust, validity, or vulnerability."
        } catch {
            status = false
            resultText = error.localizedDescription
        }
    }
}

struct SimulatorView: View {
    @State private var identity = "Known contact"
    @State private var certificate = "Parses successfully"
    @State private var proximity = true
    @State private var outcome = "Run the simulation to see a trust decision."

    var body: some View {
        NavigationStack {
            Form {
                Section("Synthetic peer") {
                    Picker("Identity claim", selection: $identity) {
                        Text("Known contact").tag("Known contact")
                        Text("Unknown peer").tag("Unknown peer")
                        Text("Malformed identity").tag("Malformed identity")
                    }
                    Picker("Certificate input", selection: $certificate) {
                        Text("Parses successfully").tag("Parses successfully")
                        Text("Malformed certificate").tag("Malformed certificate")
                    }
                    Toggle("Peer is in proximity", isOn: $proximity)
                }
                Section {
                    Button("Run simulated trust decision") { simulate() }
                        .frame(maxWidth: .infinity)
                    Text(outcome).font(.subheadline).foregroundStyle(.secondary)
                } footer: {
                    Text("Synthetic educational model only. It does not implement Apple's AirDrop protocol, contact matching, credential exchange or network transmission.")
                }
            }.navigationTitle("AirDrop Simulator")
        }
    }

    private func simulate() {
        if !proximity { outcome = "No discovery: peer is outside the simulated proximity range." }
        else if certificate == "Malformed certificate" { outcome = "Rejected: certificate structure failed the simulated parser gate." }
        else if identity == "Malformed identity" { outcome = "Rejected: identity data is malformed." }
        else if identity == "Known contact" { outcome = "Eligible for a simulated consent prompt. No automatic acceptance is performed." }
        else { outcome = "Unknown peer: explicit user consent would be required in this model." }
    }
}


struct ShareTestView: View {
    private let testPayload = """
    AirDrop Research — native iOS share-sheet test
    Test ID: AIRDROP-LOCAL-SHARE-001
    Purpose: Verify that the app can hand harmless text to the iOS share sheet.
    This is synthetic test content, not an AirDrop protocol message.
    """

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "square.and.arrow.up.circle")
                    .font(.system(size: 46)).foregroundStyle(.cyan)
                Text("Native iOS Sharing Test").font(.title2.bold())
                Text("This opens Apple's standard share sheet. If AirDrop is available, you can choose a nearby receiving device. The app does not implement or imitate the AirDrop protocol.")
                    .foregroundStyle(.secondary)
                ShareLink(
                    item: testPayload,
                    subject: Text("AirDrop Research share test"),
                    preview: SharePreview("AirDrop Research test", image: Image(systemName: "antenna.radiowaves.left.and.right"))
                ) {
                    Label("Open iOS share sheet", systemImage: "airdrop")
                        .font(.headline)
                        .frame(maxWidth: .infinity).padding()
                }
                .buttonStyle(.borderedProminent)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Test payload").font(.headline)
                    Text(testPayload)
                        .font(.footnote.monospaced())
                        .textSelection(.enabled)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                }
                Label("To receive an AirDrop, iOS needs a separate eligible receiving device. An iPhone cannot AirDrop a file to itself.", systemImage: "info.circle")
                    .font(.footnote).foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("Share Test")
        }
    }
}
