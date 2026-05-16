import SwiftUI

struct ReportsView: View {
    @EnvironmentObject private var store: DiagnosticStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Reports",
                    subtitle: "Export local diagnostic summaries for technicians without personal file contents.",
                    symbol: "doc.text.magnifyingglass"
                )

                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Privacy notice")
                            .font(.title3.weight(.semibold))
                        Text("Reports may include device and app diagnostic metadata but do not include personal file contents, browser history, passwords, tokens, or email content.")
                            .foregroundStyle(.secondary)
                        HStack {
                            Button {
                                store.exportMarkdownReport()
                            } label: {
                                Label("Export Markdown", systemImage: "doc.badge.arrow.up")
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                store.exportTextReport()
                            } label: {
                                Label("Export Plain Text", systemImage: "doc.text")
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }

                ForEach(store.findings.filter(\.includeInReport)) { finding in
                    FindingRow(finding: finding)
                }
            }
        }
    }
}
