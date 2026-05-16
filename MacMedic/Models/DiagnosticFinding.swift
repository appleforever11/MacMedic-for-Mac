import Foundation

struct DiagnosticFinding: Identifiable, Codable, Hashable {
    enum Severity: String, Codable, CaseIterable {
        case info = "Info"
        case warning = "Warning"
        case critical = "Critical"
    }

    var id = UUID()
    var title: String
    var description: String
    var severity: Severity
    var category: String
    var suggestedAction: String
    var manualSteps: [String]
    var relatedApp: String?
    var canOpenPath: Bool
    var path: String?
    var includeInReport: Bool
}
