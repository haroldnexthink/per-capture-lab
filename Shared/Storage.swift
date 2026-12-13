import Foundation

enum Storage {
    static let group = "group.com.perstudy.capturelab"
    // AltStore can rename the group when signing with a personal Apple account.
    // Only use groups explicitly authorized in this bundle's signed profile.
    static var signedGroups: [String] {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url),
              let text = String(data: data, encoding: .isoLatin1),
              let start = text.range(of: "<plist"),
              let end = text.range(of: "</plist>", range: start.lowerBound..<text.endIndex),
              let xml = String(text[start.lowerBound..<end.upperBound]).data(using: .isoLatin1),
              let plist = try? PropertyListSerialization.propertyList(from: xml, format: nil),
              let dictionary = plist as? [String: Any],
              let entitlements = dictionary["Entitlements"] as? [String: Any],
              let groups = entitlements["com.apple.security.application-groups"] as? [String]
        else { return [] }
        return groups.filter { $0.contains("com.perstudy.capturelab") }
    }
    static var directory: URL? {
        for candidate in signedGroups + [group] {
            if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: candidate) { return url }
        }
        return nil
    }
    static var report: URL? { directory?.appendingPathComponent("report.json") }
}

struct CaptureReport: Codable {
    var schemaVersion: Int? = 2
    var exam: ExamCapture? = ExamCapture()
    var started: Date
    var updated: Date
    var frames: Int
    var analyzed: Int
    var width: Int
    var height: Int
    var rotation: UInt32
    var status: String
    var text: String
    var error: String?
}
