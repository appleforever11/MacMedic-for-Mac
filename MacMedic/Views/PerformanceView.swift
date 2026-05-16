import AppKit
import SwiftUI

struct PerformanceView: View {
    @EnvironmentObject private var store: DiagnosticStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Performance",
                    subtitle: "CPU, memory pressure, login items, launch agents, crashes, and thermal context.",
                    symbol: "speedometer"
                )
                PremiumGateView()
                DiagnosticRefreshBar()

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16)], spacing: 16) {
                    MetricCard(title: "CPU Load", value: store.performance.cpuLoad, symbol: "cpu")
                    MetricCard(title: "Memory Pressure", value: store.performance.memoryPressure, symbol: "memorychip")
                    MetricCard(title: "Launch Items", value: store.performance.launchAgentSummary, symbol: "paperplane")
                    MetricCard(title: "Thermal State", value: store.performance.thermalState, symbol: "thermometer.medium")
                }

                ProcessTable(title: "Top CPU Processes", processes: store.performance.topCPUProcesses)
                ProcessTable(title: "Top Memory Processes", processes: store.performance.topMemoryProcesses)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Login and Background Items")
                            .font(.title3.weight(.semibold))
                        Text(store.performance.loginItemsSummary)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Crash Reports")
                            .font(.title3.weight(.semibold))
                        if store.performance.recentCrashes.isEmpty {
                            Text("No recent crash report files found in standard diagnostic report folders.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(store.performance.recentCrashes) { crash in
                                CrashReportRow(crash: crash)
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct CrashReportRow: View {
    let crash: CrashReport

    var body: some View {
        Label(crash.name, systemImage: "exclamationmark.triangle")
            .font(.callout)
            .lineLimit(1)
            .truncationMode(.middle)
            .help(crash.path)
            .contextMenu {
                Button {
                    NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: crash.path)])
                } label: {
                    Label("Show in Finder", systemImage: "finder")
                }

                Button {
                    NSWorkspace.shared.open(URL(fileURLWithPath: crash.path).deletingLastPathComponent())
                } label: {
                    Label("Open Containing Folder", systemImage: "folder")
                }
            }
    }
}

private struct ProcessTable: View {
    var title: String
    var processes: [ProcessMetric]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.title3.weight(.semibold))
                Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 8) {
                    GridRow {
                        Text("PID").font(.caption.weight(.semibold))
                        Text("CPU").font(.caption.weight(.semibold))
                        Text("Memory").font(.caption.weight(.semibold))
                        Text("Process").font(.caption.weight(.semibold))
                    }
                    Divider()
                    ForEach(processes) { process in
                        GridRow {
                            Text(process.pid).monospacedDigit()
                            Text(process.cpu).monospacedDigit()
                            Text(process.memory).monospacedDigit()
                            Text(process.command)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        .font(.callout)
                    }
                }
            }
        }
    }
}
