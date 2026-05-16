import Foundation

struct ReportGenerator {
    func markdown(report: DiagnosticReport) -> String {
        var lines: [String] = [
            "# MacMedic Diagnostic Report",
            "",
            "Generated: \(report.generatedAt.formatted(date: .abbreviated, time: .standard))",
            "",
            "> Privacy notice: Reports may include device and app diagnostic metadata but do not include personal file contents.",
            "",
            "## Device",
            "- macOS: \(report.deviceInfo.macOSVersion)",
            "- Model: \(report.deviceInfo.modelName)",
            "- Serial number: \(report.deviceInfo.serialNumber)",
            "- Processor: \(report.deviceInfo.processorKind)",
            "- Memory: \(report.deviceInfo.memory)",
            "- Storage: \(report.deviceInfo.storageSummary)",
            "- Uptime: \(report.deviceInfo.uptime)",
            "- Last reboot: \(report.deviceInfo.lastReboot)",
            "- Network: \(report.deviceInfo.networkStatus)",
            "",
            "## Storage Summary"
        ]

        if report.storageItems.isEmpty {
            lines.append("- No common storage hotspots were detected.")
        } else {
            for item in report.storageItems {
                lines.append("- \(item.name): \(item.formattedSize)")
            }
        }

        lines += ["", "## Findings"]
        for finding in report.findings where finding.includeInReport {
            lines += [
                "### \(finding.title)",
                "- Severity: \(finding.severity.rawValue)",
                "- Category: \(finding.category)",
                "- What it means: \(finding.description)",
                "- Suggested action: \(finding.suggestedAction)"
            ]
        }

        lines += [
            "",
            "## Network",
            "- Primary interface: \(report.network.primaryInterface)",
            "- Local IP: \(report.network.localIPAddress)",
            "- Router: \(report.network.router)",
            "- DNS: \(report.network.dnsServers.joined(separator: ", "))",
            "- DNS lookup: \(report.network.dnsLookupResult)",
            "- Ping: \(report.network.pingResult)",
            "- VPN: \(report.network.vpnStatus)",
            "",
            "## Battery",
            "- Portable: \(report.battery.isPortable ? "Yes" : "No")",
            "- Charge: \(report.battery.charge)",
            "- Charging: \(report.battery.chargingStatus)",
            "- Cycle count: \(report.battery.cycleCount)",
            "- Condition: \(report.battery.condition)",
            "- Power source: \(report.battery.powerSource)",
            "",
            "## Printers",
            "- Default: \(report.printers.defaultPrinter)",
            "- Printers: \(report.printers.printers.joined(separator: ", "))",
            "- CUPS: \(report.printers.cupsStatus)",
            "- Queue: \(report.printers.queueSummary)",
            "- Details: \(report.printers.printerDetails.joined(separator: " | "))",
            "",
            "## Management and Security",
            "- Enrollment: \(report.management.enrollmentStatus.replacingOccurrences(of: "\n", with: " "))",
            "- Profiles: \(report.management.profileSummary)",
            "- Profile names: \(report.management.profileNames.joined(separator: ", "))",
            "- FileVault: \(report.management.fileVaultStatus)",
            "- Firewall: \(report.management.firewallStatus)",
            "- Gatekeeper: \(report.management.gatekeeperStatus)",
            "- SIP: \(report.management.sipStatus)",
            "- Secure Token: \(report.management.secureTokenStatus)",
            "",
            "## Performance",
            "- CPU load: \(report.performance.cpuLoad)",
            "- Memory pressure: \(report.performance.memoryPressure)",
            "- Launch agents: \(report.performance.launchAgentSummary)",
            "- Login/background items: \(report.performance.loginItemsSummary)",
            "- Thermal: \(report.performance.thermalState)",
            "- Recent crashes: \(report.performance.recentCrashes.map(\.name).joined(separator: ", "))"
        ]

        lines += [
            "",
            "## Suggested Next Steps",
            "1. Review warnings before making any changes.",
            "2. Use manual steps for Microsoft 365, permissions, network, and storage issues.",
            "3. Do not delete, reset, or remove management profiles without user or administrator approval."
        ]

        return lines.joined(separator: "\n")
    }

    func plainText(report: DiagnosticReport) -> String {
        markdown(report: report)
            .replacingOccurrences(of: "# ", with: "")
            .replacingOccurrences(of: "## ", with: "")
            .replacingOccurrences(of: "### ", with: "")
            .replacingOccurrences(of: "> ", with: "")
    }
}
