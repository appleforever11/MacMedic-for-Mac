import SwiftUI

enum HealthStatus: String, Codable {
    case looksGood = "Looks Good"
    case needsAttention = "Needs Attention"
    case critical = "Critical Issue Detected"

    var color: Color {
        switch self {
        case .looksGood: .green
        case .needsAttention: .orange
        case .critical: .red
        }
    }

    var symbol: String {
        switch self {
        case .looksGood: "checkmark.seal.fill"
        case .needsAttention: "exclamationmark.triangle.fill"
        case .critical: "xmark.octagon.fill"
        }
    }
}
