import Foundation
import StoreKit

@MainActor
final class PurchaseManager: ObservableObject {
    @Published private(set) var isPremiumUnlocked: Bool = AppVariant.isPersonal
    @Published private(set) var product: Product?
    @Published var purchaseMessage: String?

    var unlockTitle: String {
        if AppVariant.isPersonal {
            "Ready"
        } else if let product {
            "Unlock Premium - \(product.displayPrice)"
        } else {
            "Unlock Premium - \(AppVariant.premiumPriceCopy)"
        }
    }

    func refreshEntitlements() async {
        guard AppVariant.isAppStore else {
            isPremiumUnlocked = true
            return
        }

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.productID == AppVariant.premiumProductID else { continue }
            isPremiumUnlocked = true
            return
        }
        isPremiumUnlocked = false
    }

    func loadProducts() async {
        guard AppVariant.isAppStore else { return }
        do {
            product = try await Product.products(for: [AppVariant.premiumProductID]).first
        } catch {
            purchaseMessage = "Premium purchase is not available yet. Confirm the in-app purchase is configured in App Store Connect."
        }
    }

    func purchasePremium() async {
        guard AppVariant.isAppStore else {
            isPremiumUnlocked = true
            return
        }

        if product == nil {
            await loadProducts()
        }

        guard let product else {
            purchaseMessage = "Premium purchase is not configured yet. Expected product ID: \(AppVariant.premiumProductID)."
            return
        }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(.verified(let transaction)):
                isPremiumUnlocked = true
                await transaction.finish()
            case .success(.unverified):
                purchaseMessage = "The purchase could not be verified."
            case .pending:
                purchaseMessage = "The purchase is pending approval."
            case .userCancelled:
                break
            @unknown default:
                purchaseMessage = "The purchase did not complete."
            }
        } catch {
            purchaseMessage = "The purchase failed: \(error.localizedDescription)"
        }
    }

    func restorePurchases() async {
        guard AppVariant.isAppStore else {
            isPremiumUnlocked = true
            return
        }

        do {
            try await AppStore.sync()
            await refreshEntitlements()
        } catch {
            purchaseMessage = "Restore failed: \(error.localizedDescription)"
        }
    }
}
