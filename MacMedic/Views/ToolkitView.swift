import SwiftUI

struct ToolkitView: View {
    @EnvironmentObject private var purchases: PurchaseManager
    @State private var selectedCategory = "All"

    private var categories: [String] {
        ["All"] + Array(Set(FeatureCatalog.all.map(\.category))).sorted()
    }

    private var features: [PremiumFeature] {
        FeatureCatalog.all.filter { selectedCategory == "All" || $0.category == selectedCategory }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(
                    title: "Toolkit",
                    subtitle: "MacMedic's feature roadmap: troubleshooting-first coverage inspired by advanced Mac utility workflows.",
                    symbol: "wrench.and.screwdriver"
                )

                PremiumGateView()

                Picker("Category", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.segmented)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 330), spacing: 16)], spacing: 16) {
                    ForEach(features) { feature in
                        FeatureCard(
                            feature: feature,
                            isUnlocked: purchases.isPremiumUnlocked || !feature.isPremium,
                            showsAccessState: AppVariant.isAppStore
                        )
                    }
                }
            }
        }
        .task {
            await purchases.loadProducts()
            await purchases.refreshEntitlements()
        }
        .alert("Premium", isPresented: Binding(
            get: { purchases.purchaseMessage != nil },
            set: { if !$0 { purchases.purchaseMessage = nil } }
        )) {
            Button("OK", role: .cancel) { purchases.purchaseMessage = nil }
        } message: {
            Text(purchases.purchaseMessage ?? "")
        }
    }
}

private struct FeatureCard: View {
    var feature: PremiumFeature
    var isUnlocked: Bool
    var showsAccessState: Bool
    @State private var expanded = false

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(feature.title)
                            .font(.headline)
                        Text(feature.category)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if showsAccessState && feature.isPremium {
                        Label(isUnlocked ? "Unlocked" : "Premium", systemImage: isUnlocked ? "lock.open" : "lock")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(isUnlocked ? .green : .orange)
                    }
                }

                Text(feature.description)
                    .font(.callout)
                    .foregroundStyle(.secondary)

                HStack {
                    Text(feature.sourceInspiration.rawValue)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(.secondary.opacity(0.12), in: Capsule())
                    Text(feature.safetyLevel.rawValue)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(.blue.opacity(0.12), in: Capsule())
                    Spacer()
                }

                Button {
                    expanded.toggle()
                } label: {
                    Label(expanded ? "Hide Details" : "Reveal Details", systemImage: "list.bullet.rectangle")
                }
                .buttonStyle(.bordered)
                .disabled(showsAccessState && !isUnlocked)

                if expanded && (isUnlocked || !showsAccessState) {
                    VStack(alignment: .leading, spacing: 7) {
                        ForEach(feature.plannedActions, id: \.self) { action in
                            Label(action, systemImage: "checkmark.circle")
                                .font(.callout)
                        }
                    }
                }
            }
            .opacity(isUnlocked || !showsAccessState ? 1 : 0.72)
        }
    }
}
