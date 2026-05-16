import SwiftUI

struct ContentView: View {
    @State private var selection: NavigationItem = .overview

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selection)
                .navigationSplitViewColumnWidth(min: 220, ideal: 250)
        } detail: {
            ZStack {
                AppBackground()
                selectedView
                    .padding(28)
            }
        }
    }

    @ViewBuilder
    private var selectedView: some View {
        switch selection {
        case .overview:
            DashboardView()
        case .storage:
            StorageView()
        case .performance:
            PerformanceView()
        case .microsoft365:
            Microsoft365View()
        case .permissions:
            PermissionsView()
        case .network:
            NetworkView()
        case .battery:
            BatteryView()
        case .printers:
            PrintersView()
        case .management:
            ManagementView()
        case .toolkit:
            ToolkitView()
        case .reports:
            ReportsView()
        case .settings:
            SettingsView()
        }
    }
}

private struct AppBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.08, green: 0.09, blue: 0.11), Color(red: 0.12, green: 0.14, blue: 0.16)]
                : [Color(red: 0.94, green: 0.97, blue: 0.98), Color(red: 0.98, green: 0.98, blue: 0.95)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
