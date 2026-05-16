import SwiftUI

struct PrintersView: View {
    @EnvironmentObject private var store: DiagnosticStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Printers",
                    subtitle: "Printer status, CUPS context, AirPrint guidance, and reset instructions.",
                    symbol: "printer"
                )
                PremiumGateView()
                DiagnosticRefreshBar()

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), spacing: 16)], spacing: 16) {
                    MetricCard(title: "Default Printer", value: store.printers.defaultPrinter, symbol: "printer")
                    MetricCard(title: "CUPS", value: store.printers.cupsStatus, symbol: "gearshape.2")
                    MetricCard(title: "Installed Printers", value: "\(store.printers.printers.count)", symbol: "list.bullet")
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Installed printers")
                            .font(.title3.weight(.semibold))
                        if store.printers.printers.isEmpty {
                            Text("No printers detected by lpstat.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(store.printers.printers, id: \.self) { printer in
                                Label(printer, systemImage: "printer")
                            }
                        }
                        Divider()
                        Text("Queue")
                            .font(.headline)
                        Text(store.printers.queueSummary)
                            .foregroundStyle(.secondary)
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Printer Details")
                            .font(.title3.weight(.semibold))
                        ForEach(store.printers.printerDetails, id: \.self) { detail in
                            Label(detail, systemImage: "info.circle")
                                .font(.callout)
                                .textSelection(.enabled)
                        }
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Guided Steps")
                            .font(.title3.weight(.semibold))
                        ForEach(["Remove and re-add printer", "Try AirPrint before vendor drivers", "Check printer IP address", "Open printer web console", "Reset printing system only with user approval"], id: \.self) { item in
                            Label(item, systemImage: "checkmark.circle")
                        }
                        Button {
                            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Print-Scan-Settings.extension")!)
                        } label: {
                            Label("Open Printers & Scanners", systemImage: "printer")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
        }
    }
}
