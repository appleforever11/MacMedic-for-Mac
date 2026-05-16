import Foundation
import SwiftUI

enum PermissionState: String, Codable {
    case allowed = "Allowed"
    case needsPermission = "Needs Permission"
    case notDetermined = "Not Asked Yet"
    case unavailable = "Unavailable"
    case unknown = "Unknown"

    var color: Color {
        switch self {
        case .allowed:
            .green
        case .needsPermission:
            .orange
        case .notDetermined, .unknown:
            .secondary
        case .unavailable:
            .gray
        }
    }

    var symbol: String {
        switch self {
        case .allowed:
            "checkmark.circle.fill"
        case .needsPermission:
            "exclamationmark.triangle.fill"
        case .notDetermined:
            "questionmark.circle.fill"
        case .unavailable:
            "minus.circle.fill"
        case .unknown:
            "questionmark.circle"
        }
    }
}

struct PermissionDiagnostic: Identifiable, Codable {
    let id: String
    let title: String
    let state: PermissionState
    let detail: String
}
