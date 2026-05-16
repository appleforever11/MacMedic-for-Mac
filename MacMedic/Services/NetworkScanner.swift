import Foundation

struct NetworkScanner {
    private let shell = ShellCommandRunner()

    func scan() -> NetworkDiagnostic {
        let primary = shell.run("/usr/sbin/route", arguments: ["get", "default"])?
            .components(separatedBy: .newlines)
            .first { $0.trimmingCharacters(in: .whitespaces).hasPrefix("interface:") }?
            .components(separatedBy: ":")
            .last?
            .trimmingCharacters(in: .whitespaces) ?? "Unavailable"

        let router = shell.run("/usr/sbin/route", arguments: ["get", "default"])?
            .components(separatedBy: .newlines)
            .first { $0.trimmingCharacters(in: .whitespaces).hasPrefix("gateway:") }?
            .components(separatedBy: ":")
            .last?
            .trimmingCharacters(in: .whitespaces) ?? "Unavailable"

        let ip = shell.run("/sbin/ifconfig", arguments: [primary])?
            .components(separatedBy: .newlines)
            .first { $0.trimmingCharacters(in: .whitespaces).hasPrefix("inet ") }?
            .split(separator: " ")
            .dropFirst()
            .first
            .map(String.init) ?? "Unavailable"

        let dns = shell.run("/usr/sbin/scutil", arguments: ["--dns"])?
            .components(separatedBy: .newlines)
            .compactMap { line -> String? in
                guard line.contains("nameserver[") else { return nil }
                return line.components(separatedBy: ":").last?.trimmingCharacters(in: .whitespaces)
            }
            .removingDuplicates() ?? []

        let ping = shell.run("/sbin/ping", arguments: ["-c", "2", "-W", "1000", "1.1.1.1"]) ?? "Ping unavailable"
        let loss = ping.components(separatedBy: .newlines).first { $0.contains("packet loss") } ?? "Ping did not complete"
        let dnsLookup = dnsLookupResult()
        let vpn = shell.run("/sbin/ifconfig", arguments: ["-l"])?.contains("utun") == true ? "VPN-like tunnel interface detected" : "No VPN tunnel detected"

        return NetworkDiagnostic(
            primaryInterface: primary,
            localIPAddress: ip,
            router: router,
            dnsServers: dns,
            dnsLookupResult: dnsLookup,
            pingResult: loss,
            vpnStatus: vpn
        )
    }

    private func dnsLookupResult() -> String {
        guard let output = shell.run("/usr/bin/dscacheutil", arguments: ["-q", "host", "-a", "name", "login.microsoftonline.com"], timeout: 3),
              !output.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "DNS lookup failed for login.microsoftonline.com"
        }

        let addresses = output
            .components(separatedBy: .newlines)
            .compactMap { line -> String? in
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix("ip_address:") else { return nil }
                return trimmed.replacingOccurrences(of: "ip_address:", with: "")
                    .trimmingCharacters(in: .whitespaces)
            }
            .prefix(3)

        if addresses.isEmpty {
            return "DNS lookup returned no IP addresses for login.microsoftonline.com"
        }

        return "Resolved login.microsoftonline.com to \(addresses.joined(separator: ", "))"
    }
}

private extension Array where Element: Hashable {
    func removingDuplicates() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
