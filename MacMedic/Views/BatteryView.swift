import AppKit
import SwiftUI

struct BatteryView: View {
    @EnvironmentObject private var store: DiagnosticStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Battery",
                    subtitle: "Battery health, cycle count, charging status, and adapter guidance for portable Macs.",
                    symbol: "battery.75percent"
                )
                DiagnosticRefreshBar()

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                    MetricCard(title: "Portable Mac", value: store.battery.isPortable ? "Yes" : "No", symbol: "laptopcomputer")
                    MetricCard(title: "Charge", value: store.battery.charge, symbol: "battery.75percent")
                    MetricCard(title: "Charging", value: store.battery.chargingStatus, symbol: "bolt")
                    MetricCard(title: "Cycle Count", value: store.battery.cycleCount, symbol: "arrow.triangle.2.circlepath")
                    MetricCard(title: "Condition", value: store.battery.condition, symbol: "heart.text.square")
                    MetricCard(title: "Power Source", value: store.battery.powerSource, symbol: "powerplug")
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Plain-English interpretation")
                            .font(.title3.weight(.semibold))
                        Text("Normal means the battery is reporting healthy operation. Service Recommended, high cycle count, not charging, or an unexpected power source should be reviewed before assuming the Mac has a performance issue.")
                            .foregroundStyle(.secondary)
                        Button {
                            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Battery-Settings.extension")!)
                        } label: {
                            Label("Open Battery Settings", systemImage: "battery.75percent")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
        }
    }
}
