import Foundation

struct DiagnosticReport {
    var generatedAt: Date
    var deviceInfo: DeviceInfo
    var storageItems: [StorageItem]
    var findings: [DiagnosticFinding]
    var network: NetworkDiagnostic
    var battery: BatteryDiagnostic
    var printers: PrinterDiagnostic
    var management: ManagementDiagnostic
    var performance: PerformanceDiagnostic
}
