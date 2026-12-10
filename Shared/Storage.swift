import Foundation

enum Storage {
    static let group = "group.com.perstudy.capturelab"
    static var directory: URL? { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) }
    static var report: URL? { directory?.appendingPathComponent("report.json") }
}

struct CaptureReport: Codable {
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
