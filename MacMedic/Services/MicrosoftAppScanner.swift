import Foundation

struct MicrosoftAppScanner {
    func findings() -> [DiagnosticFinding] {
        let apps = [
            ("Microsoft Outlook", "/Applications/Microsoft Outlook.app", "Outlook profiles and cache can be checked when mail search, sync, or launch behavior is unreliable."),
            ("OneDrive", "/Applications/OneDrive.app", "OneDrive sync issues often involve storage pressure, long paths, account linking, or cloud-only file state."),
            ("Microsoft Teams", "/Applications/Microsoft Teams.app", "Teams problems commonly involve cache, camera, microphone, and screen recording permissions.")
        ]

        var results = apps.map { name, path, description in
            DiagnosticFinding(
                title: FileManager.default.fileExists(atPath: path) ? "\(name) is installed" : "\(name) was not found in Applications",
                description: description,
                severity: FileManager.default.fileExists(atPath: path) ? .info : .warning,
                category: "Microsoft 365",
                suggestedAction: FileManager.default.fileExists(atPath: path) ? "Use the guidance below if this app is behaving incorrectly." : "Install or reinstall from Microsoft if the user expects this app to be present.",
                manualSteps: ["Confirm app version", "Check related privacy permissions", "Review cache size before resetting anything"],
                relatedApp: name,
                canOpenPath: FileManager.default.fileExists(atPath: path),
                path: path,
                includeInReport: true
            )
        }

        results.append(DiagnosticFinding(
            title: "Office Reset reference",
            description: "Office Reset is a third-party utility commonly used to reset Microsoft Office apps on macOS when Outlook, Word, Excel, or Teams are behaving incorrectly. MacMedic does not own Office Reset. Use only from the official website.",
            severity: .info,
            category: "Microsoft 365",
            suggestedAction: "Open the official Office Reset website when manual Microsoft app reset guidance is needed.",
            manualSteps: ["Visit office-reset.com", "Read the reset scope carefully", "Back up important data before running third-party repair tools"],
            relatedApp: "Microsoft Office",
            canOpenPath: false,
            path: nil,
            includeInReport: true
        ))

        return results
    }
}
