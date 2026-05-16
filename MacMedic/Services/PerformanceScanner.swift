import Foundation

struct PerformanceScanner {
    private let shell = ShellCommandRunner()

    func scan() -> PerformanceDiagnostic {
        PerformanceDiagnostic(
            cpuLoad: shell.run("/usr/bin/uptime") ?? "Unavailable",
            memoryPressure: shell.run("/usr/bin/memory_pressure")?
                .components(separatedBy: .newlines)
                .prefix(3)
                .joined(separator: " ") ?? "Unavailable",
            topCPUProcesses: parseProcesses(shell.run("/bin/ps", arguments: ["-axo", "pid,pcpu,pmem,comm", "-r"]) ?? "", limit: 8),
            topMemoryProcesses: parseProcesses(shell.run("/bin/ps", arguments: ["-axo", "pid,pmem,pcpu,comm", "-m"]) ?? "", limit: 8, memoryFirst: true),
            loginItemsSummary: loginItemsSummary(),
            launchAgentSummary: launchSummary(),
            thermalState: thermalState(),
            recentCrashes: recentCrashes()
        )
    }

    private func parseProcesses(_ output: String, limit: Int, memoryFirst: Bool = false) -> [ProcessMetric] {
        output.components(separatedBy: .newlines)
            .dropFirst()
            .prefix(limit)
            .compactMap { line in
                let parts = line.split(separator: " ", maxSplits: 3, omittingEmptySubsequences: true)
                guard parts.count == 4 else { return nil }
                return ProcessMetric(
                    pid: String(parts[0]),
                    cpu: memoryFirst ? String(parts[2]) : String(parts[1]),
                    memory: memoryFirst ? String(parts[1]) : String(parts[2]),
                    command: String(parts[3])
                )
            }
    }

    private func launchSummary() -> String {
        let userAgents = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents")
        let userCount = (try? FileManager.default.contentsOfDirectory(atPath: userAgents.path).filter { $0.hasSuffix(".plist") }.count) ?? 0
        let systemAgents = (try? FileManager.default.contentsOfDirectory(atPath: "/Library/LaunchAgents").filter { $0.hasSuffix(".plist") }.count) ?? 0
        let daemons = (try? FileManager.default.contentsOfDirectory(atPath: "/Library/LaunchDaemons").filter { $0.hasSuffix(".plist") }.count) ?? 0
        return "\(userCount) user agents, \(systemAgents) local agents, \(daemons) local daemons"
    }

    private func loginItemsSummary() -> String {
        let userAgents = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents")
        let userCount = readablePlistCount(at: userAgents)
        let localAgentCount = readablePlistCount(at: URL(fileURLWithPath: "/Library/LaunchAgents"))
        let daemonCount = readablePlistCount(at: URL(fileURLWithPath: "/Library/LaunchDaemons"))

        return "\(userCount) user launch agents, \(localAgentCount) local launch agents, \(daemonCount) local launch daemons. Login Items are managed in System Settings > General > Login Items."
    }

    private func readablePlistCount(at folder: URL) -> Int {
        ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
            .filter { $0.hasSuffix(".plist") }
            .count
    }

    private func thermalState() -> String {
        if let pressure = shell.run("/usr/bin/pmset", arguments: ["-g", "thermlog"], timeout: 1)?
            .components(separatedBy: .newlines)
            .first(where: { $0.localizedCaseInsensitiveContains("thermal pressure") || $0.localizedCaseInsensitiveContains("cpu speed limit") }) {
            return pressure.trimmingCharacters(in: .whitespaces)
        }

        return "Thermal pressure unavailable"
    }

    private func recentCrashes() -> [CrashReport] {
        let folders = [
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/DiagnosticReports"),
            URL(fileURLWithPath: "/Library/Logs/DiagnosticReports")
        ]

        let crashURLs = folders.flatMap { folder -> [URL] in
            guard let urls = try? FileManager.default.contentsOfDirectory(
                at: folder,
                includingPropertiesForKeys: [.contentModificationDateKey],
                options: [.skipsHiddenFiles]
            ) else { return [] }

            return urls.filter { url in
                ["crash", "ips", "spin", "diag"].contains(url.pathExtension.lowercased())
            }
        }

        return crashURLs
            .sorted { lhs, rhs in
                let left = (try? lhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                let right = (try? rhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                return left > right
            }
            .prefix(8)
            .map { url in
                CrashReport(name: url.lastPathComponent, path: url.path)
            }
    }
}
