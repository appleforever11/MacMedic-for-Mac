import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var store: DiagnosticStore
    @EnvironmentObject private var purchases: PurchaseManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    SectionHeader(
                        title: AppVariant.displayName,
                        subtitle: "Understand what is wrong with your Mac before changing anything.",
                        symbol: "cross.case.fill"
                    )
                    Spacer()
                    StatusBadge(status: store.healthStatus)
                }

                GlassCard {
                    HStack(alignment: .center, spacing: 22) {
                        Image(systemName: store.healthStatus.symbol)
                            .font(.system(size: 52, weight: .semibold))
                            .foregroundStyle(store.healthStatus.color)
                            .frame(width: 88, height: 88)
                            .background(store.healthStatus.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 24, style: .continuous))

                        VStack(alignment: .leading, spacing: 8) {
                            Text(store.healthStatus.rawValue)
                                .font(.system(size: 34, weight: .semibold))
                            Text("MacMedic found \(store.findings.filter { $0.severity != .info }.count) item(s) that may need attention. No repairs, cleanup, or reset actions run automatically.")
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            Task { await store.refreshAllDiagnostics() }
                        } label: {
                            Label(store.isRefreshingDiagnostics ? "Scanning..." : "Run Full Scan", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(store.isRefreshingDiagnostics)
                    }
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 210), spacing: 16)], spacing: 16) {
                    MetricCard(title: "macOS", value: store.deviceInfo.macOSVersion, symbol: "desktopcomputer")
                    MetricCard(title: "Mac Model", value: store.deviceInfo.modelName, symbol: "macbook")
                    MetricCard(title: "Serial Number", value: store.deviceInfo.serialNumber, symbol: "number")
                    MetricCard(title: "Memory", value: store.deviceInfo.memory, symbol: "memorychip")
                    MetricCard(title: "Storage", value: store.deviceInfo.storageSummary, symbol: "internaldrive")
                    MetricCard(title: "Uptime", value: store.deviceInfo.uptime, symbol: "clock")
                    MetricCard(title: "Last Reboot", value: store.deviceInfo.lastReboot, symbol: "power")
                    MetricCard(title: "Network", value: store.deviceInfo.networkStatus, symbol: "network")
                }

                if AppVariant.isAppStore {
                    GlassCard {
                        HStack(spacing: 18) {
                            Image(systemName: purchases.isPremiumUnlocked ? "lock.open.fill" : "lock.fill")
                                .font(.title2)
                                .foregroundStyle(purchases.isPremiumUnlocked ? .green : .orange)
                                .frame(width: 42, height: 42)
                                .background((purchases.isPremiumUnlocked ? Color.green : Color.orange).opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(purchases.isPremiumUnlocked ? "Premium toolkit available" : "Premium toolkit locked")
                                    .font(.headline)
                                Text("The Mac App Store build can unlock technician modules with a \(AppVariant.premiumPriceCopy).")
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if !purchases.isPremiumUnlocked {
                                Button {
                                    Task { await purchases.purchasePremium() }
                                } label: {
                                    Label(purchases.unlockTitle, systemImage: "cart")
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("Recent Findings")
                        .font(.title2.weight(.semibold))
                    ForEach(store.findings.prefix(4)) { finding in
                        FindingRow(finding: finding)
                    }
                }
            }
        }
        .task {
            await purchases.loadProducts()
            await purchases.refreshEntitlements()
        }
    }
}
