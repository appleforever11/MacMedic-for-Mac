import SwiftUI

@main
struct MacMedicApp: App {
    @StateObject private var diagnostics = DiagnosticStore()
    @StateObject private var purchases = PurchaseManager()
    @StateObject private var officeReset = OfficeResetRunner()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(diagnostics)
                .environmentObject(purchases)
                .environmentObject(officeReset)
                .frame(minWidth: 1180, minHeight: 760)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
