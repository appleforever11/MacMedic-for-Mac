import SwiftUI
import AppKit

struct PermissionsView: View {
    private let permissions = PermissionGuide.all
    private let scanner = PermissionScanner()
    @State private var diagnostics: [String: PermissionDiagnostic] = [:]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Permissions Doctor",
                    subtitle: "Plain-language checks for privacy permissions that often break app features.",
                    symbol: "hand.raised"
                )

                PermissionDragHero()

                GlassCard {
                    HStack(spacing: 14) {
                        Image(systemName: "checklist.checked")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.blue)
                            .frame(width: 38, height: 38)
                            .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Check current permission status")
                                .font(.headline)
                            Text("MacMedic uses read-only local checks where macOS exposes a status or where access can be safely probed.")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button {
                            refreshPermissionStatus()
                        } label: {
                            Label("Refresh Status", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 340), spacing: 16)], spacing: 16) {
                    ForEach(permissions) { permission in
                        PermissionGuideCard(permission: permission, diagnostic: diagnostics[permission.id])
                    }
                }
            }
        }
        .task {
            refreshPermissionStatus()
        }
    }

    private func refreshPermissionStatus() {
        diagnostics = Dictionary(uniqueKeysWithValues: scanner.scan().map { ($0.id, $0) })
    }
}

private struct PermissionGuide: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let settingsURL: URL
    let supportsDragAdd: Bool
    let description: String
    let steps: [String]

    static let all: [PermissionGuide] = [
        PermissionGuide(
            id: "full-disk-access",
            title: "Full Disk Access",
            symbol: "externaldrive.badge.checkmark",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")!,
            supportsDragAdd: true,
            description: "Allows MacMedic to inspect protected locations when deeper diagnostics are needed.",
            steps: ["Open Full Disk Access", "Unlock settings if prompted", "Drag MacMedic into the app list", "Turn MacMedic on"]
        ),
        PermissionGuide(
            id: "accessibility",
            title: "Accessibility",
            symbol: "figure.stand",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!,
            supportsDragAdd: true,
            description: "Needed only for tools that inspect or guide app UI interactions.",
            steps: ["Open Accessibility", "Unlock settings if prompted", "Drag MacMedic into the app list", "Turn MacMedic on"]
        ),
        PermissionGuide(
            id: "screen-recording",
            title: "Screen Recording",
            symbol: "rectangle.dashed",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!,
            supportsDragAdd: true,
            description: "Useful when troubleshooting screen sharing, Teams, Zoom, or display capture issues.",
            steps: ["Open Screen Recording", "Unlock settings if prompted", "Drag MacMedic or the affected app into the list", "Quit and reopen the app if macOS asks"]
        ),
        PermissionGuide(
            id: "camera",
            title: "Camera",
            symbol: "camera",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera")!,
            supportsDragAdd: false,
            description: "Camera access is usually granted after an app requests it.",
            steps: ["Open Camera", "Find the affected app", "Turn the permission on", "Quit and reopen the app"]
        ),
        PermissionGuide(
            id: "microphone",
            title: "Microphone",
            symbol: "mic",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")!,
            supportsDragAdd: false,
            description: "Commonly needed for Teams, Zoom, Chrome, and meeting tools.",
            steps: ["Open Microphone", "Find the affected app", "Turn the permission on", "Quit and reopen the app"]
        ),
        PermissionGuide(
            id: "input-monitoring",
            title: "Input Monitoring",
            symbol: "keyboard",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!,
            supportsDragAdd: true,
            description: "Needed for apps that monitor keyboard input or global shortcuts.",
            steps: ["Open Input Monitoring", "Unlock settings if prompted", "Drag MacMedic or the affected app into the list", "Turn the permission on"]
        ),
        PermissionGuide(
            id: "files-and-folders",
            title: "Files and Folders",
            symbol: "folder.badge.gearshape",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders")!,
            supportsDragAdd: false,
            description: "Shows folder-level grants macOS has already asked about.",
            steps: ["Open Files and Folders", "Expand the affected app", "Turn on the needed folders", "Use Full Disk Access for broader diagnostics"]
        ),
        PermissionGuide(
            id: "notifications",
            title: "Notifications",
            symbol: "bell.badge",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension")!,
            supportsDragAdd: false,
            description: "Controls alert delivery for apps like Outlook, Teams, and OneDrive.",
            steps: ["Open Notifications", "Select the affected app", "Enable notifications", "Check banner, sound, and badge settings"]
        ),
        PermissionGuide(
            id: "login-items",
            title: "Login Items",
            symbol: "powerplug",
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension")!,
            supportsDragAdd: false,
            description: "Controls helper apps and background services that start with macOS.",
            steps: ["Open Login Items", "Find the affected app or helper", "Turn background access on if required", "Reopen the app"]
        )
    ]
}

private struct PermissionDragHero: View {
    var body: some View {
        GlassCard {
            HStack(alignment: .center, spacing: 18) {
                DraggableMacMedicTile(size: .large)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Drag MacMedic Into System Settings")
                        .font(.title3.weight(.semibold))
                    Text("For permissions that support adding apps, open the matching System Settings pane, then drag the MacMedic tile into the app list.")
                        .foregroundStyle(.secondary)

                    HStack(spacing: 12) {
                        Label("Open the permission pane", systemImage: "1.circle")
                        Label("Drag this app tile", systemImage: "2.circle")
                        Label("Turn it on", systemImage: "3.circle")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    NSWorkspace.shared.open(PermissionGuide.all[0].settingsURL)
                } label: {
                    Label("Open Full Disk Access", systemImage: "gearshape")
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

private struct PermissionGuideCard: View {
    let permission: PermissionGuide
    let diagnostic: PermissionDiagnostic?

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: permission.symbol)
                        .font(.title3)
                        .foregroundStyle(.blue)
                        .frame(width: 38, height: 38)
                        .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 5) {
                        Text(permission.title)
                            .font(.headline)
                        Text(permission.description)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    PermissionStatusPill(diagnostic: diagnostic)
                }

                if let diagnostic {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: diagnostic.state.symbol)
                            .foregroundStyle(diagnostic.state.color)
                        Text(diagnostic.detail)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }
                    .padding(10)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                if permission.supportsDragAdd {
                    HStack(spacing: 12) {
                        DraggableMacMedicTile(size: .compact)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Drag this into the app list")
                                .font(.callout.weight(.semibold))
                            Text("Drop it into System Settings after opening this permission.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(10)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                VStack(alignment: .leading, spacing: 7) {
                    ForEach(permission.steps, id: \.self) { step in
                        Label(step, systemImage: "checkmark")
                            .font(.callout)
                    }
                }

                HStack {
                    Button {
                        NSWorkspace.shared.open(permission.settingsURL)
                    } label: {
                        Label("Open \(permission.title)", systemImage: "gearshape")
                    }
                    .buttonStyle(.borderedProminent)

                    if permission.supportsDragAdd {
                        Text("Then drag MacMedic into the list.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

private struct PermissionStatusPill: View {
    let diagnostic: PermissionDiagnostic?

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: diagnostic?.state.symbol ?? "questionmark.circle")
            Text(diagnostic?.state.rawValue ?? "Checking")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(diagnostic?.state.color ?? .secondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background((diagnostic?.state.color ?? Color.secondary).opacity(0.14), in: Capsule())
    }
}

private struct DraggableMacMedicTile: View {
    enum Size {
        case compact
        case large

        var iconSize: CGFloat { self == .large ? 40 : 28 }
        var frameSize: CGFloat { self == .large ? 70 : 50 }
        var label: Bool { self == .large }
    }

    let size: Size

    private var appURL: URL {
        MacMedicAppDragProvider.appURL
    }

    private var appIcon: NSImage {
        NSWorkspace.shared.icon(forFile: appURL.path)
    }

    var body: some View {
        VStack(spacing: 6) {
            Image(nsImage: appIcon)
                .resizable()
                .frame(width: size.iconSize, height: size.iconSize)
            if size.label {
                Text("MacMedic")
                    .font(.caption.weight(.semibold))
            }
        }
        .frame(width: size.frameSize, height: size.frameSize)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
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
