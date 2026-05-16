import Foundation

struct FeatureCatalog {
    static let all: [PremiumFeature] = [
        PremiumFeature(
            id: "system-junk-review",
            title: "System junk review",
            category: "Storage",
            description: "Find cache, log, temporary, incomplete download, Trash, device backup, and Mail attachment storage hotspots without deleting them automatically.",
            sourceInspiration: .cleanMyMacStyle,
            safetyLevel: .scanOnly,
            isPremium: false,
            plannedActions: ["User cache inventory", "System cache inventory where readable", "Trash and downloads review", "Mail attachment cache summary"]
        ),
        PremiumFeature(
            id: "space-lens",
            title: "Space lens map",
            category: "Storage",
            description: "Visualize large folders and old files so a technician can explain what is consuming disk space.",
            sourceInspiration: .cleanMyMacStyle,
            safetyLevel: .guided,
            isPremium: true,
            plannedActions: ["Large folder map", "Old file buckets", "Cloud storage local/offline comparison"]
        ),
        PremiumFeature(
            id: "malware-posture",
            title: "Security posture check",
            category: "Protection",
            description: "Check Gatekeeper, XProtect metadata, quarantine patterns, login persistence, and suspicious launch items. This is not an antivirus engine.",
            sourceInspiration: .cleanMyMacStyle,
            safetyLevel: .scanOnly,
            isPremium: true,
            plannedActions: ["Gatekeeper status", "XProtect version metadata", "Launch persistence review", "Unsigned app inventory"]
        ),
        PremiumFeature(
            id: "privacy-permissions",
            title: "Privacy permissions doctor",
            category: "Permissions",
            description: "Guide users through Full Disk Access, Accessibility, Screen Recording, Camera, Microphone, Input Monitoring, and Files and Folders permissions.",
            sourceInspiration: .macMedic,
            safetyLevel: .guided,
            isPremium: false,
            plannedActions: ["System Settings shortcuts", "Per-app checklist", "Reportable permission gaps"]
        ),
        PremiumFeature(
            id: "app-uninstaller-inventory",
            title: "Application inventory and uninstall guidance",
            category: "Applications",
            description: "Identify installed apps, related support files, login items, extensions, and update state. MacMedic keeps this read-only and provides locations plus guidance.",
            sourceInspiration: .cleanMyMacStyle,
            safetyLevel: .guided,
            isPremium: true,
            plannedActions: ["App inventory", "Support file map", "Login item correlation", "Safe manual uninstall checklist"]
        ),
        PremiumFeature(
            id: "maintenance-routines",
            title: "Maintenance routines planner",
            category: "Maintenance",
            description: "Create technician checklists for periodic scripts, cache rebuilds, APFS snapshot review, and post-update cleanup.",
            sourceInspiration: .onyxStyle,
            safetyLevel: .futureApprovalRequired,
            isPremium: true,
            plannedActions: ["Maintenance checklist", "Snapshot review", "Manual approval prompts", "Restart-required warnings"]
        ),
        PremiumFeature(
            id: "volume-verification",
            title: "Volume verification guidance",
            category: "Maintenance",
            description: "Surface disk, SMART, APFS, FileVault, and startup volume status with clear next steps for Disk Utility or admin repair.",
            sourceInspiration: .onyxStyle,
            safetyLevel: .scanOnly,
            isPremium: true,
            plannedActions: ["SMART status", "APFS snapshot count", "FileVault status", "Disk Utility handoff"]
        ),
        PremiumFeature(
            id: "rebuild-indexes",
            title: "Index and database rebuild guidance",
            category: "Maintenance",
            description: "Explain when to rebuild Spotlight, Launch Services, locate, dyld, help, font, and mailbox indexes.",
            sourceInspiration: .onyxStyle,
            safetyLevel: .futureApprovalRequired,
            isPremium: true,
            plannedActions: ["Spotlight index status", "Launch Services notes", "Font cache guidance", "Mail index guidance"]
        ),
        PremiumFeature(
            id: "browser-safari-review",
            title: "Browser and Safari troubleshooting",
            category: "Network",
            description: "Review browser cache symptoms, captive portal patterns, DNS issues, and Safari privacy settings without reading history.",
            sourceInspiration: .onyxStyle,
            safetyLevel: .guided,
            isPremium: true,
            plannedActions: ["DNS check", "Captive portal guidance", "Safari settings checklist", "Cache reset instructions"]
        ),
        PremiumFeature(
            id: "m365-deep-repair",
            title: "Microsoft 365 deep repair center",
            category: "Microsoft 365",
            description: "Outlook, OneDrive, Teams, Office Reset references, cache sizing, profiles, sync state guidance, and permission checks.",
            sourceInspiration: .macMedic,
            safetyLevel: .guided,
            isPremium: true,
            plannedActions: ["Outlook profile review", "OneDrive path length checks", "Teams permission checklist", "Office Reset website handoff"]
        ),
        PremiumFeature(
            id: "printer-cups",
            title: "Printer and CUPS toolkit",
            category: "Printers",
            description: "Review installed printers, CUPS queue issues, AirPrint guidance, vendor driver guidance, and reset printing system warnings.",
            sourceInspiration: .onyxStyle,
            safetyLevel: .guided,
            isPremium: true,
            plannedActions: ["Printer list", "CUPS status", "Queue review", "Open printer web console"]
        ),
        PremiumFeature(
            id: "mdm-technician",
            title: "MDM and management diagnostics",
            category: "MDM / Management",
            description: "Summarize profiles, supervision, FileVault, firewall, Gatekeeper, SIP, secure token notes, and management constraints.",
            sourceInspiration: .macMedic,
            safetyLevel: .scanOnly,
            isPremium: true,
            plannedActions: ["Profile summary", "Security controls", "Management warnings", "Technician report export"]
        )
    ]
}
