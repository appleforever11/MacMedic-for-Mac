import SwiftUI

struct SidebarView: View {
    @Binding var selection: NavigationItem

    var body: some View {
        List(selection: $selection) {
            Section {
                ForEach(NavigationItem.allCases) { item in
                    NavigationLink(value: item) {
                        Label(item.rawValue, systemImage: item.symbol)
                    }
                }
            }
        }
        .safeAreaInset(edge: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Label(AppVariant.displayName, systemImage: "cross.case.fill")
                    .font(.title2.weight(.semibold))
                Text(AppVariant.tagline)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding([.horizontal, .top], 18)
            .padding(.bottom, 10)
        }
    }
}
