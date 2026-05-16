import Foundation

struct OfficeResetTool: Identifiable, Hashable {
    enum Risk: String {
        case guided = "Guided"
        case dataRemoval = "Data removal"
        case appRemoval = "App removal"
    }

    var id: String
    var title: String
    var description: String
    var risk: Risk
    var choiceIDs: [String]
    var warning: String

    static let all: [OfficeResetTool] = [
        OfficeResetTool(
            id: "word",
            title: "Reset Word",
            description: "Resets Microsoft Word preferences and related app state using the Office Reset package.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.Word"],
            warning: "Quit Word and save open documents before continuing."
        ),
        OfficeResetTool(
            id: "excel",
            title: "Reset Excel",
            description: "Resets Microsoft Excel preferences and related app state using the Office Reset package.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.Excel"],
            warning: "Quit Excel and save open workbooks before continuing."
        ),
        OfficeResetTool(
            id: "powerpoint",
            title: "Reset PowerPoint",
            description: "Resets Microsoft PowerPoint preferences and related app state using the Office Reset package.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.PowerPoint"],
            warning: "Quit PowerPoint and save open presentations before continuing."
        ),
        OfficeResetTool(
            id: "outlook",
            title: "Reset Outlook",
            description: "Resets Outlook app preferences and local app state without choosing the full Outlook data removal package.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.Outlook"],
            warning: "Quit Outlook first. For Exchange or Microsoft 365 mailboxes, allow time for sync after reopening."
        ),
        OfficeResetTool(
            id: "outlook-data",
            title: "Remove Outlook Data",
            description: "Removes Outlook local profile data. This can require Outlook to rebuild or resync mailbox content.",
            risk: .dataRemoval,
            choiceIDs: ["com.microsoft.remove.Outlook.Data"],
            warning: "This removes local Outlook data. Confirm mailbox data is backed up or server-synced before continuing."
        ),
        OfficeResetTool(
            id: "onenote",
            title: "Reset OneNote",
            description: "Resets OneNote preferences and related app state.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.OneNote"],
            warning: "Quit OneNote and confirm notebooks are synced before continuing."
        ),
        OfficeResetTool(
            id: "onenote-data",
            title: "Remove OneNote Data",
            description: "Removes OneNote local container data.",
            risk: .dataRemoval,
            choiceIDs: ["com.microsoft.remove.OneNote.Data"],
            warning: "This removes local OneNote data. Confirm notebooks are synced before continuing."
        ),
        OfficeResetTool(
            id: "onedrive",
            title: "Reset OneDrive",
            description: "Resets OneDrive app state using the Office Reset package.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.OneDrive"],
            warning: "Quit OneDrive first. You may need to sign in and re-check sync settings afterward."
        ),
        OfficeResetTool(
            id: "teams",
            title: "Reset Teams",
            description: "Resets Teams cache and app state using the Office Reset package.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.Teams"],
            warning: "Quit Teams first. You may need to sign in again afterward."
        ),
        OfficeResetTool(
            id: "credentials",
            title: "Reset Office Credentials",
            description: "Removes Microsoft Office credential entries from Keychain through the Office Reset package.",
            risk: .dataRemoval,
            choiceIDs: ["com.microsoft.reset.Credentials"],
            warning: "This removes saved Office sign-in credentials. Users should know their account password and MFA method."
        ),
        OfficeResetTool(
            id: "autoupdate",
            title: "Reset Microsoft AutoUpdate",
            description: "Resets Microsoft AutoUpdate local state.",
            risk: .guided,
            choiceIDs: ["com.microsoft.reset.AutoUpdate"],
            warning: "Use when Microsoft AutoUpdate is stuck or not detecting updates."
        ),
        OfficeResetTool(
            id: "factory",
            title: "Factory Reset Office",
            description: "Runs the Office Reset package's broad factory reset choices for Office apps, OneDrive, Teams, AutoUpdate, and credentials.",
            risk: .dataRemoval,
            choiceIDs: ["com.microsoft.reset.Word", "com.microsoft.reset.Excel", "com.microsoft.reset.PowerPoint", "com.microsoft.reset.Outlook", "com.microsoft.reset.OneNote", "com.microsoft.reset.OneDrive", "com.microsoft.reset.Teams", "com.microsoft.reset.AutoUpdate", "com.microsoft.reset.Credentials", "com.microsoft.reset.Factory"],
            warning: "Broad reset. Save work, quit Microsoft apps, confirm cloud sync, and expect users to sign in again."
        ),
        OfficeResetTool(
            id: "remove-office",
            title: "Remove Office",
            description: "Runs the Office Reset package's Office removal workflow.",
            risk: .appRemoval,
            choiceIDs: ["com.microsoft.remove.Office"],
            warning: "This removes Microsoft Office components and package receipts. Use only when preparing a reinstall."
        ),
        OfficeResetTool(
            id: "remove-defender",
            title: "Remove Defender",
            description: "Runs the Office Reset package's Microsoft Defender removal workflow.",
            risk: .appRemoval,
            choiceIDs: ["com.microsoft.remove.Defender"],
            warning: "This removes Microsoft Defender. Confirm this is acceptable for the user's organization."
        ),
        OfficeResetTool(
            id: "remove-zoom-plugin",
            title: "Remove Zoom Outlook Plugin",
            description: "Removes the legacy Zoom Outlook plugin components handled by Office Reset.",
            risk: .appRemoval,
            choiceIDs: ["com.microsoft.remove.ZoomPlugin"],
            warning: "Use when cleaning up legacy Outlook meeting plugins."
        ),
        OfficeResetTool(
            id: "remove-webex-plugin",
            title: "Remove WebEx Productivity Tools",
            description: "Removes legacy WebEx Productivity Tools components handled by Office Reset.",
            risk: .appRemoval,
            choiceIDs: ["com.microsoft.remove.WebExPT"],
            warning: "Use when cleaning up legacy Outlook meeting plugins."
        )
    ]
}
