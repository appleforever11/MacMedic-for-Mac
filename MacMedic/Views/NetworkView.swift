import AppKit
import SwiftUI

struct NetworkView: View {
    @EnvironmentObject private var store: DiagnosticStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Network Toolkit",
                    subtitle: "Basic connection context and guided steps for common Wi-Fi, VPN, and DNS issues.",
                    symbol: "network"
                )
                DiagnosticRefreshBar()

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                    MetricCard(title: "Interface", value: store.network.primaryInterface, symbol: "wifi")
                    MetricCard(title: "Local IP", value: store.network.localIPAddress, symbol: "number")
                    MetricCard(title: "Router", value: store.network.router, symbol: "point.3.connected.trianglepath.dotted")
                    MetricCard(title: "VPN", value: store.network.vpnStatus, symbol: "lock.shield")
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("DNS servers")
                            .font(.title3.weight(.semibold))
                        if store.network.dnsServers.isEmpty {
                            Text("No DNS servers detected.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(store.network.dnsServers, id: \.self) { server in
                                Label(server, systemImage: "server.rack")
                            }
                        }
                        Divider()
                        Text("DNS lookup test")
                            .font(.headline)
                        Text(store.network.dnsLookupResult)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                        Divider()
                        Text("Ping result")
                            .font(.headline)
                        Text(store.network.pingResult)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Guided troubleshooting")
                            .font(.title3.weight(.semibold))
                        ForEach(["Restart router", "Forget and rejoin Wi-Fi", "Check VPN status", "Test another network", "Technician command: sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder"], id: \.self) { step in
                            Label(step, systemImage: "checkmark.circle")
                        }
                        Button {
                            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Network-Settings.extension")!)
                        } label: {
                            Label("Open Network Settings", systemImage: "network")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
        }
    }
}
