import Foundation

struct BatteryScanner {
    private let shell = ShellCommandRunner()

    func scan() -> BatteryDiagnostic {
        let power = shell.run("/usr/bin/pmset", arguments: ["-g", "batt"]) ?? ""
        let profiler = shell.run("/usr/sbin/system_profiler", arguments: ["SPPowerDataType"], timeout: 4) ?? ""
        let isPortable = power.contains("InternalBattery")
        let charge = power.components(separatedBy: .newlines)
            .first { $0.contains("%") }?
            .components(separatedBy: ";")
            .first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? (isPortable ? "Unavailable" : "No internal battery")
        let charging = power.components(separatedBy: .newlines)
            .first { $0.contains("%") }?
            .components(separatedBy: ";")
            .dropFirst()
            .first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "Unavailable"

        return BatteryDiagnostic(
            isPortable: isPortable,
            charge: charge,
            chargingStatus: charging,
            cycleCount: value(after: "Cycle Count:", in: profiler),
            condition: value(after: "Condition:", in: profiler),
            powerSource: power.components(separatedBy: .newlines).first?.replacingOccurrences(of: "Now drawing from '", with: "").replacingOccurrences(of: "'", with: "") ?? "Unavailable"
        )
    }

    private func value(after key: String, in text: String) -> String {
        text.components(separatedBy: .newlines)
            .first { $0.trimmingCharacters(in: .whitespaces).hasPrefix(key) }?
            .components(separatedBy: ":")
            .dropFirst()
            .joined(separator: ":")
            .trimmingCharacters(in: .whitespaces) ?? "Unavailable"
    }
}
