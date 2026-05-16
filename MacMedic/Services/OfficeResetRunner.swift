import Foundation
import AppKit

@MainActor
final class OfficeResetRunner: ObservableObject {
    @Published var packagePath = OfficeResetRunner.bundledPackagePath
    @Published private(set) var isRunning = false
    @Published var lastResult: String?

    static let officialWebsiteURL = URL(string: "https://office-reset.com/")!
    static let officialDownloadURL = URL(string: "https://office-reset.com/download/Microsoft_Office_Reset_2.0.0.pkg")!

    var packageExists: Bool {
        FileManager.default.fileExists(atPath: packagePath)
    }

    static var bundledPackagePath: String {
        #if APPSTORE
        return ""
        #else
        if let packageURL = Bundle.main.url(
            forResource: "Microsoft_Office_Reset_2.0.0",
            withExtension: "pkg"
        ) {
            return packageURL.path
        }

        if let packageURL = Bundle.main.url(
            forResource: "Microsoft_Office_Reset_2.0.0",
            withExtension: "pkg",
            subdirectory: "Tools"
        ) {
            return packageURL.path
        }

        return "/Users/kevinhowe/Downloads/Microsoft_Office_Reset_2.0.0.pkg"
        #endif
    }

    private let allChoiceIDs = [
        "com.microsoft.reset.Word",
        "com.microsoft.reset.Excel",
        "com.microsoft.reset.PowerPoint",
        "com.microsoft.reset.Outlook",
        "com.microsoft.remove.Outlook.Data",
        "com.microsoft.reset.OneNote",
        "com.microsoft.remove.OneNote.Data",
        "com.microsoft.reset.OneDrive",
        "com.microsoft.reset.Teams",
        "com.microsoft.remove.SkypeForBusiness",
        "com.microsoft.remove.Defender",
        "com.microsoft.reset.AutoUpdate",
        "com.microsoft.reset.Credentials",
        "com.microsoft.reset.Factory",
        "com.microsoft.remove.Office",
        "com.microsoft.remove.ZoomPlugin",
        "com.microsoft.remove.WebExPT"
    ]

    func run(_ tool: OfficeResetTool) async {
        guard AppVariant.isPersonal else {
            lastResult = "Office Reset execution is available only in the Personal build. The App Store build can show guidance but should not run privileged package tools."
            return
        }

        guard packageExists else {
            lastResult = "Bundled Office Reset package not found inside MacMedic."
            return
        }

        isRunning = true
        defer { isRunning = false }

        do {
            let choicesURL = try writeChoices(for: tool)
            let command = "/usr/sbin/installer -pkg \(shellQuote(packagePath)) -target / -applyChoiceChangesXML \(shellQuote(choicesURL.path))"
            let output = try await runWithAdministratorPrivileges(command)
            lastResult = output.isEmpty ? "\(tool.title) completed." : output
        } catch {
            lastResult = "\(tool.title) failed: \(error.localizedDescription)"
        }
    }

    func revealPackage() {
        guard AppVariant.isPersonal else {
            lastResult = "The Mac App Store build does not bundle Office Reset. Use the official Office Reset website for current third-party guidance."
            return
        }
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: packagePath)])
    }

    func openOfficialWebsite() {
        NSWorkspace.shared.open(Self.officialWebsiteURL)
    }

    func openOfficialDownload() {
        guard AppVariant.isPersonal else {
            openOfficialWebsite()
            return
        }
        NSWorkspace.shared.open(Self.officialDownloadURL)
    }

    func saveBundledPackage() {
        guard AppVariant.isPersonal else {
            lastResult = "The Mac App Store build does not bundle or export third-party installer packages."
            return
        }

        guard packageExists else {
            lastResult = "Bundled Office Reset package not found inside MacMedic."
            return
        }

        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Microsoft_Office_Reset_2.0.0.pkg"
        panel.canCreateDirectories = true
        panel.title = "Save Office Reset Installer"

        guard panel.runModal() == .OK, let destinationURL = panel.url else { return }

        do {
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try FileManager.default.copyItem(at: URL(fileURLWithPath: packagePath), to: destinationURL)
            lastResult = "Saved Office Reset installer to \(destinationURL.path)."
        } catch {
            lastResult = "Could not save Office Reset installer: \(error.localizedDescription)"
        }
    }

    private func writeChoices(for tool: OfficeResetTool) throws -> URL {
        let selected = Set(tool.choiceIDs)
        let entries = allChoiceIDs.map { choiceID in
            """
            \t<dict>
            \t\t<key>choiceAttribute</key>
            \t\t<string>selected</string>
            \t\t<key>choiceIdentifier</key>
            \t\t<string>\(choiceID)</string>
            \t\t<key>attributeSetting</key>
            \t\t<integer>\(selected.contains(choiceID) ? 1 : 0)</integer>
            \t</dict>
            """
        }.joined(separator: "\n")

        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <array>
        \(entries)
        </array>
        </plist>
        """

        let url = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("MacMedic-\(tool.id)-office-reset-choices.plist")
        try xml.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private func runWithAdministratorPrivileges(_ command: String) async throws -> String {
        try await Task.detached {
            let escaped = command
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"")
            let process = Process()
            let output = Pipe()

            process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            process.arguments = ["-e", "do shell script \"\(escaped)\" with administrator privileges"]
            process.standardOutput = output
            process.standardError = output

            try process.run()
            process.waitUntilExit()

            let data = output.fileHandleForReading.readDataToEndOfFile()
            let text = String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            if process.terminationStatus != 0 {
                throw OfficeResetError.commandFailed(text.isEmpty ? "Installer exited with code \(process.terminationStatus)." : text)
            }
            return text
        }.value
    }

    private func shellQuote(_ value: String) -> String {
        "'\(value.replacingOccurrences(of: "'", with: "'\\''"))'"
    }
}

enum OfficeResetError: LocalizedError {
    case commandFailed(String)

    var errorDescription: String? {
        switch self {
        case .commandFailed(let message): message
        }
    }
}
