import Foundation

struct StorageScanner {
    func scan() async -> [StorageItem] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let candidates: [(String, URL, String, String, DiagnosticFinding.Severity)] = [
            ("Downloads", home.appendingPathComponent("Downloads"), "Downloads can accumulate installers, archives, and duplicate files.", "Review old downloads manually and remove only files you recognize.", .info),
            ("Desktop", home.appendingPathComponent("Desktop"), "Large Desktop folders can slow Finder previews and make backups heavier.", "Move long-term files into organized folders or cloud storage.", .info),
            ("Trash", home.appendingPathComponent(".Trash"), "Trash still consumes local disk space until emptied.", "Open Trash and confirm what is safe before emptying it.", .warning),
            ("OneDrive", home.appendingPathComponent("Library/CloudStorage/OneDrive"), "OneDrive may keep cloud files downloaded locally, reducing free disk space.", "Review sync settings and consider making large folders online-only.", .warning),
            ("Outlook Cache", home.appendingPathComponent("Library/Group Containers/UBF8T346G9.Office/Outlook"), "Outlook caches mailbox data locally. Large caches can affect storage and sync behavior.", "Use Outlook repair guidance before deleting or resetting data.", .warning),
            ("Teams Cache", home.appendingPathComponent("Library/Application Support/Microsoft/Teams"), "Classic Teams cache can grow after long use or failed sign-ins.", "Follow manual Teams cache reset steps if Teams is misbehaving.", .info),
            ("New Teams Cache", home.appendingPathComponent("Library/Containers/com.microsoft.teams2"), "New Teams stores local state in a macOS container that can grow after meetings, sign-ins, and updates.", "Quit Teams before using Microsoft 365 reset guidance.", .info),
            ("iOS Device Backups", home.appendingPathComponent("Library/Application Support/MobileSync/Backup"), "Local iPhone or iPad backups can consume significant disk space.", "Review backups in Finder before deleting anything.", .warning),
            ("Mail Downloads", home.appendingPathComponent("Library/Containers/com.apple.mail/Data/Library/Mail Downloads"), "Mail attachments opened from Mail can leave local downloaded copies.", "Review attachments manually if storage is low.", .info),
            ("Dropbox", home.appendingPathComponent("Library/CloudStorage/Dropbox"), "Dropbox can keep synced files local depending on sync settings.", "Review Dropbox selective sync or online-only settings.", .warning),
            ("Adobe Caches", home.appendingPathComponent("Library/Caches/Adobe"), "Adobe apps can build large caches during creative work.", "Use Adobe app settings or manual review before removing caches.", .info),
            ("User Caches", home.appendingPathComponent("Library/Caches"), "User caches can grow over time. Some cache files are recreated automatically, but deleting blindly can disrupt apps.", "Review only app-specific caches you understand.", .info)
        ]

        return candidates.compactMap { name, url, explanation, action, severity in
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            return StorageItem(
                name: name,
                path: url.path,
                bytes: directorySize(url),
                explanation: explanation,
                suggestedAction: action,
                riskLevel: severity
            )
        }
        .sorted { $0.bytes > $1.bytes }
    }

    private func directorySize(_ url: URL) -> Int64 {
        guard let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.isRegularFileKey, .fileAllocatedSizeKey, .totalFileAllocatedSizeKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return 0 }

        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            guard let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileAllocatedSizeKey, .totalFileAllocatedSizeKey]),
                  values.isRegularFile == true else { continue }
            total += Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)
        }
        return total
    }
}
