import SwiftUI

struct DiagnosticRefreshBar: View {
    @EnvironmentObject private var store: DiagnosticStore

    var body: some View {
        GlassCard {
            HStack(spacing: 14) {
                Image(systemName: store.isRefreshingDiagnostics ? "arrow.triangle.2.circlepath" : "stethoscope")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.blue)
                    .frame(width: 38, height: 38)
                    .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Refresh diagnostic data")
                        .font(.headline)
                    Text("Runs local read-only checks for this Mac. MacMedic does not change settings or delete files during the scan.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    Task { await store.refreshAllDiagnostics() }
                } label: {
                    Label(store.isRefreshingDiagnostics ? "Scanning..." : "Refresh", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
                .disabled(store.isRefreshingDiagnostics)
            }
        }
    }
}
