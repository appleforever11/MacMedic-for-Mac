import Foundation

struct StorageItem: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var path: String
    var bytes: Int64
    var explanation: String
    var suggestedAction: String
    var riskLevel: DiagnosticFinding.Severity

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}
