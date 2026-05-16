import Foundation

struct ProcessMetric: Identifiable, Hashable, Codable {
    var id = UUID()
    var pid: String
    var cpu: String
    var memory: String
    var command: String
}

struct CrashReport: Identifiable, Hashable, Codable {
    var id: String { path }
    var name: String
    var path: String
}

struct NetworkDiagnostic: Codable {
    var primaryInterface: String
    var localIPAddress: String
    var router: String
    var dnsServers: [String]
    var dnsLookupResult: String
    var pingResult: String
    var vpnStatus: String
}

struct BatteryDiagnostic: Codable {
    var isPortable: Bool
    var charge: String
    var chargingStatus: String
    var cycleCount: String
    var condition: String
    var powerSource: String
}

struct PrinterDiagnostic: Codable {
    var defaultPrinter: String
    var printers: [String]
    var cupsStatus: String
    var queueSummary: String
    var printerDetails: [String]
}

struct ManagementDiagnostic: Codable {
    var enrollmentStatus: String
    var profileSummary: String
    var fileVaultStatus: String
    var firewallStatus: String
    var gatekeeperStatus: String
    var sipStatus: String
    var secureTokenStatus: String
    var profileNames: [String]
}

struct PerformanceDiagnostic: Codable {
    var cpuLoad: String
    var memoryPressure: String
    var topCPUProcesses: [ProcessMetric]
    var topMemoryProcesses: [ProcessMetric]
    var loginItemsSummary: String
    var launchAgentSummary: String
    var thermalState: String
    var recentCrashes: [CrashReport]
}
