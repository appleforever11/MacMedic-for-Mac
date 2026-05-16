import Foundation

enum AppVariant {
    static var isPersonal: Bool {
        #if PERSONAL
        true
        #else
        false
        #endif
    }

    static var isAppStore: Bool {
        #if APPSTORE
        true
        #else
        false
        #endif
    }

    static var displayName: String {
        isPersonal ? "MacMedic Personal" : "MacMedic"
    }

    static var tagline: String {
        isPersonal ? "Technician workflow for personal and work troubleshooting." : "Modern diagnostics for real Mac problems."
    }

    static var premiumProductID: String {
        "com.kevinhowe.MacMedic.premium"
    }

    static var premiumPriceCopy: String {
        "$5 one-time unlock"
    }
}
