import SwiftUI

struct StatusBadge: View {
    var status: HealthStatus

    var body: some View {
        Label(status.rawValue, systemImage: status.symbol)
            .font(.callout.weight(.semibold))
            .foregroundStyle(status.color)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(status.color.opacity(0.12), in: Capsule())
    }
}

struct SeverityBadge: View {
    var severity: DiagnosticFinding.Severity

    var body: some View {
        Text(severity.rawValue)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(color.opacity(0.12), in: Capsule())
    }

    private var color: Color {
        switch severity {
        case .info: .blue
        case .warning: .orange
        case .critical: .red
        }
    }
}
