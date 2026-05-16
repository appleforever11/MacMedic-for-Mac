import Foundation

struct SystemInfoService {
    private let shell = ShellCommandRunner()

    func currentDeviceInfo() -> DeviceInfo {
        let processInfo = ProcessInfo.processInfo
        let os = processInfo.operatingSystemVersion
        let osVersion = "\(os.majorVersion).\(os.minorVersion).\(os.patchVersion)"
        let model = shell.run("/usr/sbin/sysctl", arguments: ["-n", "hw.model"]) ?? "Unknown Mac"
        let serial = serialNumber()
        let processor = processorKind()
        let memory = ByteCountFormatter.string(fromByteCount: Int64(processInfo.physicalMemory), countStyle: .memory)
        let uptimeSeconds = processInfo.systemUptime
        let bootDate = Date(timeIntervalSinceNow: -uptimeSeconds)

        return DeviceInfo(
            macOSVersion: "macOS \(osVersion)",
            modelName: model,
            serialNumber: serial,
            processorKind: processor,
            memory: memory,
            uptime: Self.durationFormatter.string(from: uptimeSeconds) ?? "Unknown",
            lastReboot: bootDate.formatted(date: .abbreviated, time: .shortened),
            storageSummary: storageSummary(),
            startupDiskStatus: "Read/write and mounted",
            networkStatus: networkStatus()
        )
    }

    private func storageSummary() -> String {
        guard let values = try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey]),
              let available = values.volumeAvailableCapacityForImportantUsage,
              let total = values.volumeTotalCapacity else {
            return "Storage unavailable"
        }

        let used = Int64(total) - available
        return "\(ByteCountFormatter.string(fromByteCount: used, countStyle: .file)) used of \(ByteCountFormatter.string(fromByteCount: Int64(total), countStyle: .file))"
    }

    private func networkStatus() -> String {
        let interfaces = shell.run("/sbin/ifconfig", arguments: ["-l"]) ?? ""
        if interfaces.contains("en0") || interfaces.contains("en1") {
            return "Network interfaces available"
        }
        return "No primary interface detected"
    }

    private func serialNumber() -> String {
        shell.run("/usr/sbin/ioreg", arguments: ["-rd1", "-c", "IOPlatformExpertDevice"], timeout: 2)?
            .components(separatedBy: .newlines)
            .first { $0.contains("IOPlatformSerialNumber") }?
            .components(separatedBy: "=")
            .last?
            .replacingOccurrences(of: "\"", with: "")
            .trimmingCharacters(in: .whitespaces) ?? "Unavailable"
    }

    private func processorKind() -> String {
        if let machine = shell.run("/usr/bin/uname", arguments: ["-m"], timeout: 1), machine == "arm64" {
            return "Apple Silicon"
        }
        return shell.run("/usr/sbin/sysctl", arguments: ["-n", "machdep.cpu.brand_string"], timeout: 2) ?? "Intel / Unknown"
    }

    private static let durationFormatter: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.day, .hour, .minute]
        formatter.unitsStyle = .abbreviated
        formatter.maximumUnitCount = 2
        return formatter
    }()
}
