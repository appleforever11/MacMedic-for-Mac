import SwiftUI

struct SettingsView: View {
    @State private var includeSerialNumber = true
    @State private var includeMicrosoftDiagnostics = true
    @State private var includeStorageHotspots = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Settings",
                    subtitle: "Local-only defaults for privacy-respecting diagnostics.",
                    symbol: "gearshape"
                )

                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Toggle("Include serial number in reports", isOn: $includeSerialNumber)
                        Toggle("Include Microsoft app diagnostic metadata", isOn: $includeMicrosoftDiagnostics)
                        Toggle("Include storage hotspot sizes", isOn: $includeStorageHotspots)
                        Divider()
                        Label(AppVariant.isAppStore ? "MacMedic does not collect analytics, upload reports, delete files, modify management profiles, or run third-party reset tools in the Mac App Store build." : "MacMedic does not collect analytics, upload reports, delete files, or modify management profiles. Reset tools require explicit user action.", systemImage: "lock.shield")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}
