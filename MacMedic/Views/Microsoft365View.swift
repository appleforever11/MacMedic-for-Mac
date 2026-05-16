import SwiftUI

struct Microsoft365View: View {
    @EnvironmentObject private var store: DiagnosticStore
    @EnvironmentObject private var purchases: PurchaseManager
    @EnvironmentObject private var officeReset: OfficeResetRunner
    @State private var pendingTool: OfficeResetTool?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Microsoft 365",
                    subtitle: "Outlook, OneDrive, Teams, and Office reset guidance for real support workflows.",
                    symbol: "square.grid.2x2"
                )

                PremiumGateView()

                ForEach(store.findings.filter { $0.category == "Microsoft 365" }) { finding in
                    FindingRow(finding: finding)
                }

                #if APPSTORE
                AppStoreOfficeResetReference()
                #else
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Bundled Office Reset")
                            .font(.title3.weight(.semibold))
                        Text("MacMedic includes the local Office Reset package as a bundled tool and can run specific reset choices directly with administrator approval.")
                            .foregroundStyle(.secondary)
                        Text("Office Reset is third-party software by Paul Bowden. Reset actions can remove local app state, credentials, or app data depending on the selected tool.")
                            .font(.callout.weight(.semibold))
                        HStack {
                            Label(officeReset.packageExists ? "Bundled package ready" : "Bundled package missing", systemImage: officeReset.packageExists ? "checkmark.seal" : "xmark.octagon")
                                .foregroundStyle(officeReset.packageExists ? .green : .red)
                            Spacer()
                            Button {
                                officeReset.openOfficialWebsite()
                            } label: {
                                Label("Official Website", systemImage: "safari")
                            }
                            .buttonStyle(.bordered)
                            Button {
                                officeReset.openOfficialDownload()
                            } label: {
                                Label("Download PKG", systemImage: "arrow.down.circle")
                            }
                            .buttonStyle(.bordered)
                            Button {
                                officeReset.saveBundledPackage()
                            } label: {
                                Label("Save Bundled PKG", systemImage: "square.and.arrow.down")
                            }
                            .buttonStyle(.bordered)
                            Button {
                                officeReset.revealPackage()
                            } label: {
                                Label("Reveal Package", systemImage: "shippingbox")
                            }
                            .buttonStyle(.bordered)
                        }
                        Text("Use the official website when you want the current public release. Use Save Bundled PKG when you need the exact installer included with this MacMedic build.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                #endif

                OfficeResetQuickGuide()

                #if !APPSTORE
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 330), spacing: 16)], spacing: 16) {
                    ForEach(OfficeResetTool.all) { tool in
                        OfficeResetToolCard(tool: tool, isRunning: officeReset.isRunning) {
                            pendingTool = tool
                        }
                    }
                }
                #endif

                if let result = officeReset.lastResult {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Last Office Reset Result")
                                .font(.headline)
                            Text(result)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                        }
                    }
                }
            }
        }
        .task {
            await purchases.refreshEntitlements()
        }
        .confirmationDialog(
            pendingTool?.title ?? "Run Office Reset Tool",
            isPresented: Binding(
                get: { pendingTool != nil },
                set: { if !$0 { pendingTool = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let pendingTool {
                Button("Run \(pendingTool.title)", role: pendingTool.risk == .guided ? nil : .destructive) {
                    let tool = pendingTool
                    self.pendingTool = nil
                    Task { await officeReset.run(tool) }
                }
                Button("Cancel", role: .cancel) {
                    self.pendingTool = nil
                }
            }
        } message: {
            Text(pendingTool?.warning ?? "")
        }
    }
}

private struct AppStoreOfficeResetReference: View {
    @EnvironmentObject private var officeReset: OfficeResetRunner

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Office Reset Reference")
                    .font(.title3.weight(.semibold))
                Text("MacMedic does not bundle, install, or run Office Reset in the Mac App Store build. This section explains when a technician may consider third-party Microsoft Office reset guidance.")
                    .foregroundStyle(.secondary)
                Text("Office Reset is third-party software by Paul Bowden. MacMedic does not own it, does not redistribute it in this build, and does not perform reset actions automatically.")
                    .font(.callout.weight(.semibold))
                HStack {
                    Label("Guidance only", systemImage: "checkmark.shield")
                        .foregroundStyle(.green)
                    Spacer()
                    Button {
                        officeReset.openOfficialWebsite()
                    } label: {
                        Label("Open Official Website", systemImage: "safari")
                    }
                    .buttonStyle(.borderedProminent)
                }
                Text("Use only the official website when a user or technician chooses to evaluate Office Reset separately from MacMedic.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct OfficeResetQuickGuide: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick How-To")
                .font(.title2.weight(.semibold))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 16)], spacing: 16) {
                OfficeResetGuideCard(
                    step: "1",
                    title: "Start With Diagnosis",
                    description: "Check the Microsoft 365 findings first. Confirm the affected app, whether it is installed, and whether cache or sync issues are likely.",
                    symbol: "stethoscope",
                    preview: .findings
                )

                OfficeResetGuideCard(
                    step: "2",
                    title: "Choose The Smallest Reset",
                    description: "Pick the app-specific guidance before broad data removal. For Outlook or OneNote data removal, confirm mailbox or notebook sync first.",
                    symbol: "slider.horizontal.3",
                    preview: .tools
                )

                OfficeResetGuideCard(
                    step: "3",
                    title: AppVariant.isAppStore ? "Use External Tools Separately" : "Confirm And Run",
                    description: AppVariant.isAppStore ? "Save open Office work, quit Microsoft apps, and use only official third-party instructions outside MacMedic if a reset is appropriate." : "Save open Office work, quit Microsoft apps, then run the selected tool. MacMedic asks for administrator approval only at run time.",
                    symbol: "checkmark.shield",
                    preview: .confirmation
                )
            }

            GlassCard {
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: "person.2.badge.gearshape")
                        .font(.title2)
                        .foregroundStyle(.blue)
                        .frame(width: 42, height: 42)
                        .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Technician Notes")
                            .font(.headline)
                        Text(AppVariant.isAppStore ? "The Mac App Store build is guidance-only for Office Reset. It helps identify symptoms, app state, caches, and permission checks, then links to the official third-party site when a technician wants to evaluate it separately." : "Use Reset Word, Reset Excel, Reset PowerPoint, Reset Teams, or Reset OneDrive first. Escalate to credential reset, Outlook data removal, factory reset, or Office removal only after confirming sync, backups, and user sign-in readiness.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

private struct OfficeResetGuideCard: View {
    enum PreviewStyle {
        case findings
        case tools
        case confirmation
    }

    var step: String
    var title: String
    var description: String
    var symbol: String
    var preview: PreviewStyle

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Text(step)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.accentColor, in: Circle())
                    Image(systemName: symbol)
                        .foregroundStyle(.secondary)
                    Text(title)
                        .font(.headline)
                    Spacer()
                }

                OfficeResetPreview(style: preview)

                Text(description)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct OfficeResetPreview: View {
    var style: OfficeResetGuideCard.PreviewStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Circle().fill(.red.opacity(0.75)).frame(width: 8, height: 8)
                Circle().fill(.yellow.opacity(0.75)).frame(width: 8, height: 8)
                Circle().fill(.green.opacity(0.75)).frame(width: 8, height: 8)
                Spacer()
                Text(previewTitle)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            switch style {
            case .findings:
                PreviewLine(icon: "exclamationmark.triangle", title: "Outlook cache is large", tint: .orange)
                PreviewLine(icon: "checkmark.circle", title: "OneDrive installed", tint: .green)
                PreviewLine(icon: "info.circle", title: "Teams permissions checklist", tint: .blue)
            case .tools:
                PreviewPill(title: AppVariant.isAppStore ? "Outlook guidance" : "Reset Outlook", tint: .blue)
                PreviewPill(title: AppVariant.isAppStore ? "Teams guidance" : "Reset Teams", tint: .blue)
                PreviewPill(title: AppVariant.isAppStore ? "Data risk notes" : "Remove Outlook Data", tint: .orange)
            case .confirmation:
                PreviewLine(icon: AppVariant.isAppStore ? "safari" : "wrench.and.screwdriver", title: AppVariant.isAppStore ? "Open official guidance" : "Run Reset Teams", tint: .blue)
                Text(AppVariant.isAppStore ? "MacMedic does not run third-party reset tools in this build." : "Quit Teams first. You may need to sign in again afterward.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                PreviewPill(title: AppVariant.isAppStore ? "Guidance Only" : "Run Tool", tint: .accentColor)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.white.opacity(0.18))
        )
    }

    private var previewTitle: String {
        switch style {
        case .findings: "Findings"
        case .tools: AppVariant.isAppStore ? "Guidance" : "Tool Cards"
        case .confirmation: AppVariant.isAppStore ? "Handoff" : "Confirm"
        }
    }
}

private struct PreviewLine: View {
    var icon: String
    var title: String
    var tint: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(tint)
                .frame(width: 18)
            Text(title)
                .font(.caption.weight(.medium))
                .lineLimit(1)
            Spacer()
        }
        .padding(8)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct PreviewPill: View {
    var title: String
    var tint: Color

    var body: some View {
        HStack {
            Text(title)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .foregroundStyle(tint)
    }
}

private struct OfficeResetToolCard: View {
    var tool: OfficeResetTool
    var isRunning: Bool
    var action: () -> Void

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(tool.title)
                            .font(.headline)
                        Text(tool.description)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(tool.risk.rawValue)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(riskColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(riskColor.opacity(0.12), in: Capsule())
                }

                Text(tool.warning)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button {
                    action()
                } label: {
                    Label(isRunning ? "Running..." : "Run Tool", systemImage: "wrench.and.screwdriver")
                }
                .buttonStyle(.borderedProminent)
                .disabled(isRunning)
            }
        }
    }

    private var riskColor: Color {
        switch tool.risk {
        case .guided: .blue
        case .dataRemoval: .orange
        case .appRemoval: .red
        }
    }
}
