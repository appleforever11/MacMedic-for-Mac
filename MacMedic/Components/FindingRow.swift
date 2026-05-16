import SwiftUI
import AppKit

struct FindingRow: View {
    var finding: DiagnosticFinding
    @State private var isExpanded = false

    private var permissionSettingsURL: URL? {
        guard finding.category == "Permissions" else { return nil }

        if finding.title.localizedCaseInsensitiveContains("Full Disk Access") {
            return URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")
        }

        return URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy")
    }

    var body: some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(finding.title)
                            .font(.headline)
                        Text(finding.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    SeverityBadge(severity: finding.severity)
                }

                Text(finding.suggestedAction)
                    .font(.callout)

                HStack {
                    if finding.canOpenPath, let path = finding.path {
                        ActionButton(title: "Open Folder", symbol: "folder") {
                            NSWorkspace.shared.open(URL(fileURLWithPath: path))
                        }
                    }
                    if let permissionSettingsURL {
                        ActionButton(title: "Open Settings", symbol: "gearshape") {
                            NSWorkspace.shared.open(permissionSettingsURL)
                        }
                    }
                    Button {
                        isExpanded.toggle()
                    } label: {
                        Label(isExpanded ? "Hide Steps" : "Show Manual Steps", systemImage: "list.bullet.clipboard")
                    }
                    .buttonStyle(.bordered)
                    Spacer()
                    if finding.includeInReport {
                        Label("Included in report", systemImage: "checkmark.circle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if isExpanded {
                    VStack(alignment: .leading, spacing: 10) {
                        if permissionSettingsURL != nil {
                            HStack(spacing: 12) {
                                FindingDraggableAppTile()
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Drag MacMedic into System Settings")
                                        .font(.callout.weight(.semibold))
                                    Text("Open the permission pane, then drag this tile into the app list and turn it on.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(10)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        ForEach(finding.manualSteps, id: \.self) { step in
                            Label(step, systemImage: "checkmark")
                                .font(.callout)
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
    }
}

private struct FindingDraggableAppTile: View {
    private var appURL: URL {
        MacMedicAppDragProvider.appURL
    }

    private var appIcon: NSImage {
        NSWorkspace.shared.icon(forFile: appURL.path)
    }

    var body: some View {
        VStack(spacing: 4) {
            Image(nsImage: appIcon)
                .resizable()
                .frame(width: 30, height: 30)
            Text("MacMedic")
                .font(.caption2.weight(.semibold))
        }
        .frame(width: 70, height: 58)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.white.opacity(0.22))
        )
        .onDrag {
            MacMedicAppDragProvider.itemProvider()
        } preview: {
            Image(nsImage: appIcon)
                .resizable()
                .frame(width: 56, height: 56)
        }
        .help("Drag MacMedic into System Settings permission lists that accept apps.")
    }
}
