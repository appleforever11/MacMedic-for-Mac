import SwiftUI

struct PremiumGateView: View {
    @EnvironmentObject private var purchases: PurchaseManager

    var body: some View {
        if AppVariant.isAppStore && !purchases.isPremiumUnlocked {
            GlassCard {
                HStack(spacing: 16) {
                    Image(systemName: "lock.fill")
                        .font(.title2)
                        .foregroundStyle(.orange)
                        .frame(width: 42, height: 42)
                        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Premium feature")
                            .font(.headline)
                        Text("Unlock the technician toolkit with a \(AppVariant.premiumPriceCopy).")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        Task { await purchases.purchasePremium() }
                    } label: {
                        Label(purchases.unlockTitle, systemImage: "cart")
                    }
                    .buttonStyle(.borderedProminent)
                    Button {
                        Task { await purchases.restorePurchases() }
                    } label: {
                        Text("Restore")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
}
