import Foundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class DiagnosticStore: ObservableObject {
    @Published var deviceInfo: DeviceInfo
    @Published var storageItems: [StorageItem] = []
    @Published var findings: [DiagnosticFinding] = []
    @Published var network: NetworkDiagnostic
    @Published var battery: BatteryDiagnostic
    @Published var printers: PrinterDiagnostic
    @Published var management: ManagementDiagnostic
    @Published var performance: PerformanceDiagnostic
    @Published var healthStatus: HealthStatus = .looksGood
    @Published var isScanningStorage = false
    @Published var isRefreshingDiagnostics = false

    private let systemInfo = SystemInfoService()
    private let storageScanner = StorageScanner()
    private let microsoftScanner = MicrosoftAppScanner()
    private let reportGenerator = ReportGenerator()
    private let networkScanner = NetworkScanner()
    private let batteryScanner = BatteryScanner()
    private let printerScanner = PrinterScanner()
    private let managementScanner = ManagementScanner()
    private let performanceScanner = PerformanceScanner()

    init() {
        deviceInfo = systemInfo.currentDeviceInfo()
        network = Self.pendingNetwork
        battery = Self.pendingBattery
        printers = Self.pendingPrinters
        management = Self.pendingManagement
        performance = Self.pendingPerformance
        findings = Self.mockFindings() + microsoftScanner.findings()
    }

    func refresh() {
        deviceInfo = systemInfo.currentDeviceInfo()
        network = networkScanner.scan()
        battery = batteryScanner.scan()
        printers = printerScanner.scan()
        management = managementScanner.scan()
        performance = performanceScanner.scan()
        findings = Self.mockFindings()
            + microsoftScanner.findings()
            + diagnosticFindings()
        updateHealth()
    }

    func refreshAllDiagnostics() async {
        isRefreshingDiagnostics = true
        refresh()
        await scanStorage()
        isRefreshingDiagnostics = false
    }

    func scanStorage() async {
        isScanningStorage = true
        storageItems = await storageScanner.scan()
        let storageFindings = storageItems.map { item in
            DiagnosticFinding(
                title: "\(item.name) is using \(item.formattedSize)",
                description: item.explanation,
                severity: item.riskLevel,
                category: "Storage",
                suggestedAction: item.suggestedAction,
                manualSteps: ["Open the folder", "Sort by size or date", "Move or remove only files you understand"],
                relatedApp: nil,
                canOpenPath: true,
                path: item.path,
                includeInReport: true
            )
        }
        findings.removeAll { $0.category == "Storage" }
        findings.append(contentsOf: storageFindings)
        updateHealth()
        isScanningStorage = false
    }

    func exportMarkdownReport() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.nameFieldStringValue = "MacMedic-Report.md"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }
        let report = makeReport()
        try? reportGenerator.markdown(report: report).write(to: url, atomically: true, encoding: .utf8)
    }

    func exportTextReport() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "MacMedic-Report.txt"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }
        let report = makeReport()
        try? reportGenerator.plainText(report: report).write(to: url, atomically: true, encoding: .utf8)
    }

    private func makeReport() -> DiagnosticReport {
        DiagnosticReport(
            generatedAt: Date(),
            deviceInfo: deviceInfo,
            storageItems: storageItems,
            findings: findings,
            network: network,
            battery: battery,
            printers: printers,
            management: management,
            performance: performance
        )
    }

    private func updateHealth() {
        if findings.contains(where: { $0.severity == .critical }) {
            healthStatus = .critical
        } else if findings.contains(where: { $0.severity == .warning }) {
            healthStatus = .needsAttention
        } else {
            healthStatus = .looksGood
        }
    }

    private func diagnosticFindings() -> [DiagnosticFinding] {
        networkFindings() + batteryFindings() + printerFindings() + managementFindings() + performanceFindings()
    }

    private func networkFindings() -> [DiagnosticFinding] {
        var results: [DiagnosticFinding] = []

        if network.localIPAddress == "Unavailable" {
            results.append(finding(
                title: "No local IP address detected",
                description: "MacMedic could not find an IPv4 address on the primary network interface. This can happen when Wi-Fi or Ethernet is disconnected, captive portal sign-in is incomplete, or DHCP did not assign an address.",
                severity: .warning,
                category: "Network",
                suggestedAction: "Check Wi-Fi or Ethernet, reconnect to the network, then scan again.",
                manualSteps: ["Open System Settings > Network", "Confirm Wi-Fi or Ethernet is connected", "Try another known-good network", "Restart the router if multiple devices are affected"]
            ))
        }

        if network.dnsServers.isEmpty {
            results.append(finding(
                title: "No DNS servers returned",
                description: "DNS is required to translate website and service names into network addresses. Missing DNS can make the internet appear broken even when Wi-Fi is connected.",
                severity: .warning,
                category: "Network",
                suggestedAction: "Review DNS settings or test another network.",
                manualSteps: ["Open System Settings > Network", "Select the active network service", "Review DNS settings", "Try automatic DHCP/DNS if a manual configuration looks incorrect"]
            ))
        }

        if network.dnsLookupResult.localizedCaseInsensitiveContains("failed")
            || network.dnsLookupResult.localizedCaseInsensitiveContains("no IP addresses") {
            results.append(finding(
                title: "DNS lookup test did not resolve Microsoft sign-in",
                description: "MacMedic could not resolve login.microsoftonline.com during the scan. DNS failures can break Microsoft 365 sign-in, Outlook, OneDrive, Teams, and web browsing.",
                severity: .warning,
                category: "Network",
                suggestedAction: "Check DNS, VPN, captive portal, and filtering before changing Microsoft app settings.",
                manualSteps: ["Open a browser and test microsoft.com", "Check VPN or security filtering", "Try another DNS/network configuration", "Test another network if available"]
            ))
        }

        if network.pingResult.localizedCaseInsensitiveContains("100.0% packet loss")
            || network.pingResult.localizedCaseInsensitiveContains("100% packet loss") {
            results.append(finding(
                title: "Network ping test lost all packets",
                description: "The Mac could not reach the test address during the scan. This often points to a disconnected network, captive portal, VPN, firewall, or upstream internet problem.",
                severity: .warning,
                category: "Network",
                suggestedAction: "Test another website or network before changing system settings.",
                manualSteps: ["Check VPN status", "Open a browser to check for a captive portal", "Try another Wi-Fi network", "Restart the router if appropriate"]
            ))
        }

        if network.vpnStatus.localizedCaseInsensitiveContains("detected") {
            results.append(finding(
                title: "VPN-like tunnel interface detected",
                description: "A VPN or network extension can change DNS, routing, and access to Microsoft 365, printers, or internal services.",
                severity: .info,
                category: "Network",
                suggestedAction: "Temporarily test with VPN disabled if the issue is network-specific.",
                manualSteps: ["Confirm whether a VPN is expected", "Disconnect VPN briefly for testing if allowed", "Compare the same workflow on another network"]
            ))
        }

        return results
    }

    private func batteryFindings() -> [DiagnosticFinding] {
        guard battery.isPortable else { return [] }
        var results: [DiagnosticFinding] = []

        if battery.condition.localizedCaseInsensitiveContains("service") {
            results.append(finding(
                title: "Battery service may be recommended",
                description: "macOS is reporting a battery condition that may require service. Battery problems can look like performance or charging issues.",
                severity: .warning,
                category: "Battery",
                suggestedAction: "Review battery health in System Settings and plan service if the warning persists.",
                manualSteps: ["Open System Settings > Battery", "Check Battery Health", "Confirm the charger and cable are known-good", "Contact Apple or IT if Service Recommended remains"]
            ))
        }

        if let cycles = Int(battery.cycleCount), cycles >= 900 {
            results.append(finding(
                title: "Battery cycle count is high",
                description: "This Mac reports \(cycles) battery cycles. High cycle counts can reduce runtime and make charging behavior less predictable.",
                severity: .warning,
                category: "Battery",
                suggestedAction: "Use battery health and service guidance rather than treating this as a software cleanup issue.",
                manualSteps: ["Compare cycle count with Apple battery specifications", "Check Battery Health", "Test with the correct power adapter"]
            ))
        }

        if battery.chargingStatus.localizedCaseInsensitiveContains("not charging") {
            results.append(finding(
                title: "Battery is not charging",
                description: "The Mac reports that the battery is not charging. This can be caused by optimized charging, insufficient adapter wattage, cable problems, or battery service issues.",
                severity: .warning,
                category: "Battery",
                suggestedAction: "Verify the adapter, cable, and Battery settings before assuming a deeper issue.",
                manualSteps: ["Use the correct Apple power adapter or a known-good charger", "Check the cable and port", "Open System Settings > Battery", "Review Battery Health"]
            ))
        }

        return results
    }

    private func printerFindings() -> [DiagnosticFinding] {
        var results: [DiagnosticFinding] = []

        if printers.cupsStatus.localizedCaseInsensitiveContains("unavailable") {
            results.append(finding(
                title: "CUPS printer service status is unavailable",
                description: "MacMedic could not confirm the local printing service status. Printing may still work, but deeper printer diagnostics may be limited.",
                severity: .warning,
                category: "Printers",
                suggestedAction: "Open Printers & Scanners and test the printer from macOS.",
                manualSteps: ["Open System Settings > Printers & Scanners", "Confirm the printer appears", "Try printing a test page", "Remove and re-add the printer if it is stuck"]
            ))
        }

        if printers.printers.isEmpty {
            results.append(finding(
                title: "No installed printers detected",
                description: "No printers were returned by the macOS printing system. This is expected if the Mac does not use printers.",
                severity: .info,
                category: "Printers",
                suggestedAction: "Add a printer only if the user needs printing from this Mac.",
                manualSteps: ["Open System Settings > Printers & Scanners", "Click Add Printer, Scanner, or Fax", "Prefer AirPrint when available", "Use vendor drivers only when AirPrint does not support required features"]
            ))
        } else if printers.defaultPrinter.localizedCaseInsensitiveContains("no system default destination") {
            results.append(finding(
                title: "No default printer is selected",
                description: "Printers are installed, but macOS did not report a default destination. Some apps may prompt each time or choose an unexpected printer.",
                severity: .info,
                category: "Printers",
                suggestedAction: "Set the expected printer as default if printing behavior is confusing.",
                manualSteps: ["Open System Settings > Printers & Scanners", "Select the expected printer", "Set it as default if appropriate"]
            ))
        }

        if !printers.queueSummary.localizedCaseInsensitiveContains("no queued jobs") {
            results.append(finding(
                title: "Printer queue may need review",
                description: "The printing system returned queue information. Stuck jobs can block later print attempts.",
                severity: .warning,
                category: "Printers",
                suggestedAction: "Open the printer queue and clear only jobs the user approves.",
                manualSteps: ["Open System Settings > Printers & Scanners", "Select the printer", "Open the print queue", "Pause, resume, or delete stuck jobs only with user approval"]
            ))
        }

        return results
    }

    private func managementFindings() -> [DiagnosticFinding] {
        var results: [DiagnosticFinding] = []

        if !management.profileNames.isEmpty {
            results.append(finding(
                title: "Configuration profiles are installed",
                description: "This Mac has \(management.profileNames.count) configuration profile(s). Profiles can intentionally control network, security, privacy, login items, extensions, and app settings.",
                severity: .info,
                category: "MDM / Management",
                suggestedAction: "Review profiles before changing managed settings.",
                manualSteps: ["Open System Settings > Privacy & Security > Profiles if available", "Confirm whether the Mac is work-managed", "Do not remove profiles without administrator approval"]
            ))
        }

        if management.fileVaultStatus.localizedCaseInsensitiveContains("off") {
            results.append(finding(
                title: "FileVault appears to be off",
                description: "FileVault encrypts the startup disk. Some organizations require it for compliance and data protection.",
                severity: .warning,
                category: "MDM / Management",
                suggestedAction: "Confirm whether FileVault is required before changing encryption settings.",
                manualSteps: ["Open System Settings > Privacy & Security > FileVault", "Check organization policy", "Enable only with user or administrator approval"]
            ))
        }

        if management.firewallStatus.localizedCaseInsensitiveContains("disabled")
            || management.firewallStatus.localizedCaseInsensitiveContains("off") {
            results.append(finding(
                title: "Application firewall appears to be off",
                description: "The macOS application firewall controls inbound network connections. Some managed environments require it to be enabled.",
                severity: .info,
                category: "MDM / Management",
                suggestedAction: "Review firewall policy before making changes.",
                manualSteps: ["Open System Settings > Network > Firewall", "Check organization policy", "Change only with user or administrator approval"]
            ))
        }

        if management.gatekeeperStatus.localizedCaseInsensitiveContains("disabled") {
            results.append(finding(
                title: "Gatekeeper appears disabled",
                description: "Gatekeeper helps protect users from untrusted apps. Disabled Gatekeeper is unusual on most production Macs.",
                severity: .critical,
                category: "MDM / Management",
                suggestedAction: "Have a technician review why Gatekeeper is disabled.",
                manualSteps: ["Confirm whether this was intentional", "Check management policy", "Re-enable only with administrator approval"]
            ))
        }

        if management.sipStatus.localizedCaseInsensitiveContains("disabled") {
            results.append(finding(
                title: "System Integrity Protection appears disabled",
                description: "SIP protects macOS system files and runtime behavior. Disabled SIP is a technician-level finding and should be intentional.",
                severity: .critical,
                category: "MDM / Management",
                suggestedAction: "Escalate to a technician before changing anything else.",
                manualSteps: ["Confirm why SIP is disabled", "Review device management and security requirements", "Re-enable from macOS Recovery only if approved"]
            ))
        }

        if management.secureTokenStatus.localizedCaseInsensitiveContains("disabled") {
            results.append(finding(
                title: "Secure Token may be missing for this user",
                description: "Secure Token affects FileVault and some account-management workflows. A missing token can block encryption or user administration tasks.",
                severity: .warning,
                category: "MDM / Management",
                suggestedAction: "Have a technician verify account token status before enabling FileVault.",
                manualSteps: ["Confirm the signed-in user", "Check whether an admin account has Secure Token", "Use approved IT workflow to grant token if needed"]
            ))
        }

        return results
    }

    private func performanceFindings() -> [DiagnosticFinding] {
        var results: [DiagnosticFinding] = []

        if performance.memoryPressure.localizedCaseInsensitiveContains("critical")
            || performance.memoryPressure.localizedCaseInsensitiveContains("warn") {
            results.append(finding(
                title: "Memory pressure may be elevated",
                description: "macOS reported memory pressure that may affect responsiveness. This can be caused by too many apps, browser tabs, background tools, or a memory-heavy workflow.",
                severity: .warning,
                category: "Performance",
                suggestedAction: "Review top memory processes before quitting anything.",
                manualSteps: ["Open the Performance section", "Review top memory processes", "Save work before quitting apps", "Restart only if the Mac remains unstable"]
            ))
        }

        if performance.recentCrashes.count >= 5 {
            results.append(finding(
                title: "Multiple recent diagnostic reports found",
                description: "MacMedic found \(performance.recentCrashes.count) recent crash or diagnostic report files. These can help a technician identify repeated app or system failures.",
                severity: .info,
                category: "Performance",
                suggestedAction: "Review the report names and reveal relevant files in Finder when needed.",
                manualSteps: ["Open the Performance section", "Right-click a crash report", "Choose Show in Finder", "Share only relevant reports with a trusted technician"]
            ))
        }

        return results
    }

    private func finding(
        title: String,
        description: String,
        severity: DiagnosticFinding.Severity,
        category: String,
        suggestedAction: String,
        manualSteps: [String],
        relatedApp: String? = nil,
        canOpenPath: Bool = false,
        path: String? = nil,
        includeInReport: Bool = true
    ) -> DiagnosticFinding {
        DiagnosticFinding(
            title: title,
            description: description,
            severity: severity,
            category: category,
            suggestedAction: suggestedAction,
            manualSteps: manualSteps,
            relatedApp: relatedApp,
            canOpenPath: canOpenPath,
            path: path,
            includeInReport: includeInReport
        )
    }

    private static let pendingNetwork = NetworkDiagnostic(
        primaryInterface: "Not scanned yet",
        localIPAddress: "Not scanned yet",
        router: "Not scanned yet",
        dnsServers: [],
        dnsLookupResult: "Not scanned yet",
        pingResult: "Not scanned yet",
        vpnStatus: "Not scanned yet"
    )

    private static let pendingBattery = BatteryDiagnostic(
        isPortable: false,
        charge: "Not scanned yet",
        chargingStatus: "Not scanned yet",
        cycleCount: "Not scanned yet",
        condition: "Not scanned yet",
        powerSource: "Not scanned yet"
    )

    private static let pendingPrinters = PrinterDiagnostic(
        defaultPrinter: "Not scanned yet",
        printers: [],
        cupsStatus: "Not scanned yet",
        queueSummary: "Not scanned yet",
        printerDetails: []
    )

    private static let pendingManagement = ManagementDiagnostic(
        enrollmentStatus: "Not scanned yet",
        profileSummary: "Not scanned yet",
        fileVaultStatus: "Not scanned yet",
        firewallStatus: "Not scanned yet",
        gatekeeperStatus: "Not scanned yet",
        sipStatus: "Not scanned yet",
        secureTokenStatus: "Not scanned yet",
        profileNames: []
    )

    private static let pendingPerformance = PerformanceDiagnostic(
        cpuLoad: "Not scanned yet",
        memoryPressure: "Not scanned yet",
        topCPUProcesses: [],
        topMemoryProcesses: [],
        loginItemsSummary: "Not scanned yet",
        launchAgentSummary: "Not scanned yet",
        thermalState: "Not scanned yet",
        recentCrashes: []
    )

    private static func mockFindings() -> [DiagnosticFinding] {
        [
            DiagnosticFinding(
                title: "Full Disk Access may be needed for deeper diagnostics",
                description: "Some diagnostic categories can only show limited information unless the user grants Full Disk Access.",
                severity: .info,
                category: "Permissions",
                suggestedAction: "Open System Settings > Privacy & Security > Full Disk Access, drag MacMedic into the app list, then turn it on if deeper scans are needed.",
                manualSteps: ["Click Open Settings", "Unlock System Settings if prompted", "Drag the MacMedic tile into the app list", "Turn MacMedic on", "Quit and reopen MacMedic if macOS asks"],
                relatedApp: "MacMedic",
                canOpenPath: false,
                path: nil,
                includeInReport: true
            ),
            DiagnosticFinding(
                title: "Microsoft 365 repair workflows are available",
                description: AppVariant.isAppStore
                    ? "MacMedic can detect installed Microsoft apps, explain repair options, and link to official third-party Office Reset guidance without bundling or running reset tools."
                    : "MacMedic can detect installed Microsoft apps, explain repair options, and run bundled Office Reset tools only after explicit confirmation.",
                severity: .info,
                category: "Microsoft 365",
                suggestedAction: AppVariant.isAppStore
                    ? "Confirm symptoms, verify cloud sync or backups, then follow official Microsoft or third-party guidance outside MacMedic if reset work is needed."
                    : "Confirm symptoms, verify cloud sync or backups, then choose the smallest reset action that matches the issue.",
                manualSteps: AppVariant.isAppStore
                    ? ["Confirm symptoms", "Save open work", "Quit Microsoft apps", "Verify sync or backup status", "Use official guidance separately from MacMedic"]
                    : ["Confirm symptoms", "Save open work", "Quit Microsoft apps", "Verify sync or backup status", "Run the smallest matching reset tool"],
                relatedApp: "Microsoft 365",
                canOpenPath: false,
                path: nil,
                includeInReport: true
            )
        ]
    }
}
