import Foundation

struct DeviceInfo: Codable {
    var macOSVersion: String
    var modelName: String
    var serialNumber: String
    var processorKind: String
    var memory: String
    var uptime: String
    var lastReboot: String
    var storageSummary: String
    var startupDiskStatus: String
    var networkStatus: String
}
