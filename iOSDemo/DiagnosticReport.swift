import Foundation
import UIKit
import Darwin

struct DiagnosticReport: Codable {
    let generatedAt: String
    let deviceModelIdentifier: String
    let deviceType: String
    let systemVersion: String
    let appBuildMetadata: String
    let iosurfaceFrameworkPathPresent: Bool
    let scope: String

    static func collect() -> DiagnosticReport {
        let model = Self.machineIdentifier()
        let frameworkPath = "/System/Library/Frameworks/IOSurface.framework"

        return DiagnosticReport(
            generatedAt: ISO8601DateFormatter().string(from: Date()),
            deviceModelIdentifier: model,
            deviceType: UIDevice.current.model,
            systemVersion: UIDevice.current.systemVersion,
            appBuildMetadata: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Not exposed to app",
            iosurfaceFrameworkPathPresent: FileManager.default.fileExists(atPath: frameworkPath),
            scope: "Public iOS APIs and a local framework-path existence check only. No kernel reads or writes, exploit execution, CVE exploitability assessment, or jailbreak compatibility test. No serial number, UDID, or network requests."
        )
    }

    var formattedText: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(self),
              let json = String(data: data, encoding: .utf8) else {
            return "Unable to encode diagnostic report."
        }
        return """
        iOS Diagnostics Report
        ======================

        \(json)
        """
    }

    private static func machineIdentifier() -> String {
        var size = 0
        guard sysctlbyname("hw.machine", nil, &size, nil, 0) == 0, size > 0 else {
            return "Unavailable"
        }
        var identifier = [CChar](repeating: 0, count: size)
        guard sysctlbyname("hw.machine", &identifier, &size, nil, 0) == 0 else {
            return "Unavailable"
        }
        return String(cString: identifier)
    }
}