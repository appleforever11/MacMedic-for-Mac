import AppKit
import SwiftUI

struct ManagementView: View {
    @EnvironmentObject private var store: DiagnosticStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "MDM / Management",
                    subtitle: "Technician-focused profile, FileVault, firewall, Gatekeeper, SIP, and secure token context.",
                    symbol: "building.2"
                )
                PremiumGateView()
                DiagnosticRefreshBar()

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16)], spacing: 16) {
                    MetricCard(title: "Profiles", value: store.management.profileSummary, symbol: "person.text.rectangle")
                    MetricCard(title: "FileVault", value: store.management.fileVaultStatus, symbol: "lock.laptopcomputer")
                    MetricCard(title: "Firewall", value: store.management.firewallStatus, symbol: "firewall")
                    MetricCard(title: "Gatekeeper", value: store.management.gatekeeperStatus, symbol: "checkmark.shield")
                    MetricCard(title: "SIP", value: store.management.sipStatus, symbol: "shield.lefthalf.filled")
                    MetricCard(title: "Secure Token", value: store.management.secureTokenStatus, symbol: "key")
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Enrollment")
                            .font(.title3.weight(.semibold))
                        Text(store.management.enrollmentStatus)
                            .foregroundStyle(.secondary)
                        Divider()
                        Label("MacMedic does not modify MDM profiles, FileVault, firewall, Gatekeeper, or SIP settings.", systemImage: "lock.shield")
                            .foregroundStyle(.secondary)
                        HStack {
                            Button {
                                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension")!)
                            } label: {
                                Label("Open Privacy & Security", systemImage: "lock.shield")
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Network-Settings.extension?Firewall")!)
                            } label: {
                                Label("Open Firewall", systemImage: "firewall")
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Configuration Profiles")
                            .font(.title3.weight(.semibold))
                        if store.management.profileNames.isEmpty {
                            Text("No named configuration profiles were returned by the system profile inventory.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(store.management.profileNames, id: \.self) { profile in
                                Label(profile, systemImage: "person.text.rectangle")
                                    .font(.callout)
                            }
                        }
                    }
                }
            }
        }
    }
}
