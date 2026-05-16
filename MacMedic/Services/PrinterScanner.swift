import Foundation

struct PrinterScanner {
    private let shell = ShellCommandRunner()

    func scan() -> PrinterDiagnostic {
        let defaultPrinter = shell.run("/usr/bin/lpstat", arguments: ["-d"]) ?? "Default printer unavailable"
        let printersOutput = shell.run("/usr/bin/lpstat", arguments: ["-p"]) ?? ""
        let printers = printersOutput
            .components(separatedBy: .newlines)
            .filter { $0.hasPrefix("printer ") }
            .map { line in
                line.replacingOccurrences(of: "printer ", with: "")
                    .components(separatedBy: " ")
                    .first ?? line
            }
        let queues = shell.run("/usr/bin/lpstat", arguments: ["-o"]) ?? "No queued jobs or queue unavailable"
        let devices = shell.run("/usr/bin/lpstat", arguments: ["-v"]) ?? ""
        let status = shell.run("/usr/bin/lpstat", arguments: ["-t"]) ?? ""

        return PrinterDiagnostic(
            defaultPrinter: defaultPrinter,
            printers: printers,
            cupsStatus: shell.run("/bin/launchctl", arguments: ["print", "system/org.cups.cupsd"]) == nil ? "CUPS status unavailable" : "CUPS service is present",
            queueSummary: queues.isEmpty ? "No queued jobs" : queues,
            printerDetails: printerDetails(devices: devices, status: status)
        )
    }

    private func printerDetails(devices: String, status: String) -> [String] {
        var details: [String] = []

        details += devices.components(separatedBy: .newlines)
            .filter { $0.hasPrefix("device for ") }
            .map { line in
                line.replacingOccurrences(of: "device for ", with: "")
            }

        details += status.components(separatedBy: .newlines)
            .filter { line in
                line.hasPrefix("printer ") || line.hasPrefix("system default destination:")
            }

        return details.isEmpty ? ["No detailed printer status returned by CUPS."] : Array(details.prefix(12))
    }
}
