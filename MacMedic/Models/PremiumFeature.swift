import Foundation

struct PremiumFeature: Identifiable, Hashable {
    enum SourceInspiration: String {
        case macMedic = "MacMedic"
        case cleanMyMacStyle = "CleanMyMac-style"
        case onyxStyle = "OnyX-style"
    }

    enum SafetyLevel: String {
        case scanOnly = "Scan only"
        case guided = "Guided"
        case futureApprovalRequired = "Approval required later"
    }

    var id: String
    var title: String
    var category: String
    var description: String
    var sourceInspiration: SourceInspiration
    var safetyLevel: SafetyLevel
    var isPremium: Bool
    var plannedActions: [String]
}
