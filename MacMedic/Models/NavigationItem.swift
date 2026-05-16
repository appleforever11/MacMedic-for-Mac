import Foundation

enum NavigationItem: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case storage = "Storage"
    case performance = "Performance"
    case microsoft365 = "Microsoft 365"
    case permissions = "Permissions"
    case network = "Network"
    case battery = "Battery"
    case printers = "Printers"
    case management = "MDM / Management"
    case toolkit = "Toolkit"
    case reports = "Reports"
    case settings = "Settings"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .overview: "gauge.with.dots.needle.67percent"
        case .storage: "internaldrive"
        case .performance: "speedometer"
        case .microsoft365: "square.grid.2x2"
        case .permissions: "hand.raised"
        case .network: "network"
        case .battery: "battery.75percent"
        case .printers: "printer"
        case .management: "building.2"
        case .toolkit: "wrench.and.screwdriver"
        case .reports: "doc.text.magnifyingglass"
        case .settings: "gearshape"
        }
    }
}
