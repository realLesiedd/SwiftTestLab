import Foundation

struct SampleRecord: Codable {
    let codename: String
    let project: String
    let buildNumber: Int
    let isReady: Bool
}

let codenames = [
    "AmberKestrel", "VelvetOrbit", "CobaltFern",
    "SilverComet", "QuietHarbor", "PixelMeadow"
]

let projects = [
    "Northstar", "Bluejay", "PaperMoon",
    "Driftwood", "Juniper", "Cloudline"
]

func pick<T>(_ values: [T]) -> T {
    values.randomElement()!
}

let record = SampleRecord(
    codename: pick(codenames),
    project: pick(projects),
    buildNumber: Int.random(in: 1000...9999),
    isReady: Bool.random()
)

let encoder = JSONEncoder()
encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

do {
    let data = try encoder.encode(record)
    print(String(decoding: data, as: UTF8.self))
} catch {
    fputs("Could not encode sample record: \(error)\n", stderr)
    exit(EXIT_FAILURE)
}
