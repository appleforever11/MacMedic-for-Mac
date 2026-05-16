import Foundation

struct ManagementScanner {
    private let shell = ShellCommandRunner()

    func scan() -> ManagementDiagnostic {
        let profiles = shell.run("/usr/bin/profiles", arguments: ["status", "-type", "enrollment"]) ?? "Enrollment status unavailable"
        let profileList = shell.run("/usr/bin/profiles", arguments: ["list"]) ?? "Profile list unavailable"
        let names = profileNames(profileList)

        return ManagementDiagnostic(
            enrollmentStatus: profiles,
            profileSummary: summarizeProfiles(profileList, names: names),
            fileVaultStatus: shell.run("/usr/bin/fdesetup", arguments: ["status"]) ?? "FileVault status unavailable",
            firewallStatus: shell.run("/usr/libexec/ApplicationFirewall/socketfilterfw", arguments: ["--getglobalstate"]) ?? "Firewall status unavailable",
            gatekeeperStatus: shell.run("/usr/sbin/spctl", arguments: ["--status"]) ?? "Gatekeeper status unavailable",
            sipStatus: shell.run("/usr/bin/csrutil", arguments: ["status"]) ?? "SIP status unavailable",
            secureTokenStatus: secureTokenStatus(),
            profileNames: names
        )
    }

    private func summarizeProfiles(_ output: String, names: [String]) -> String {
        if output.localizedCaseInsensitiveContains("There are no configuration profiles installed") {
            return "No configuration profiles installed"
        }
        if !names.isEmpty {
            return "\(names.count) configuration profile(s) detected"
        }

        let count = output.components(separatedBy: .newlines).filter { $0.contains("_computerlevel[") || $0.contains("_userlevel[") }.count
        return count > 0 ? "\(count) profile entries detected" : output.components(separatedBy: .newlines).prefix(3).joined(separator: " ")
    }

    private func profileNames(_ output: String) -> [String] {
        output.components(separatedBy: .newlines)
            .compactMap { line -> String? in
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix("attribute: name:") else { return nil }
                return trimmed.replacingOccurrences(of: "attribute: name:", with: "")
                    .trimmingCharacters(in: .whitespaces)
            }
            .removingDuplicates()
    }

    private func secureTokenStatus() -> String {
        let user = NSUserName()
        return shell.run("/usr/sbin/sysadminctl", arguments: ["-secureTokenStatus", user], timeout: 2) ?? "Secure Token status unavailable"
    }
}

private extension Array where Element: Hashable {
    func removingDuplicates() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
