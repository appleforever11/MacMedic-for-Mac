import SwiftUI

struct StorageView: View {
    @EnvironmentObject private var store: DiagnosticStore
    @State private var selectedItemID: StorageItem.ID?

    private var selectedItem: StorageItem? {
        guard let selectedItemID else { return store.storageItems.first }
        return store.storageItems.first { $0.id == selectedItemID } ?? store.storageItems.first
    }

    private var scannedBytes: Int64 {
        store.storageItems.reduce(0) { $0 + $1.bytes }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    SectionHeader(
                        title: "Storage",
                        subtitle: "Visualize common storage pressure sources before changing anything.",
                        symbol: "internaldrive"
                    )
                    Spacer()
                    Button {
                        Task { await rescanStorage() }
                    } label: {
                        Label(store.isScanningStorage ? "Scanning..." : "Scan Storage", systemImage: "magnifyingglass")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(store.isScanningStorage)
                }

                if store.storageItems.isEmpty {
                    EmptyStorageScannerCard(isScanning: store.isScanningStorage) {
                        Task { await rescanStorage() }
                    }
                } else {
                    StorageExplorerCard(
                        items: store.storageItems,
                        totalBytes: scannedBytes,
                        selectedItemID: $selectedItemID
                    )

                    if let selectedItem {
                        StorageInspectorCard(item: selectedItem, totalBytes: scannedBytes)
                    }

                    StorageFindingsList(
                        items: store.storageItems,
                        selectedItemID: $selectedItemID
                    )
                }
            }
        }
        .task {
            if store.storageItems.isEmpty {
                await rescanStorage()
            } else if selectedItemID == nil {
                selectedItemID = store.storageItems.first?.id
            }
        }
        .onChange(of: store.storageItems) { _, newItems in
            if selectedItemID == nil || !newItems.contains(where: { $0.id == selectedItemID }) {
                selectedItemID = newItems.first?.id
            }
        }
    }

    private func rescanStorage() async {
        await store.scanStorage()
        selectedItemID = store.storageItems.first?.id
    }
}

private struct EmptyStorageScannerCard: View {
    var isScanning: Bool
    var scan: () -> Void

    var body: some View {
        GlassCard {
            HStack(spacing: 18) {
                Image(systemName: "chart.pie")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.blue)
                    .frame(width: 70, height: 70)
                    .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 22, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text(isScanning ? "Scanning common storage locations" : "Storage scan has not run yet")
                        .font(.title3.weight(.semibold))
                    Text("MacMedic calculates sizes for user folders, cloud sync folders, Microsoft caches, device backups, Mail downloads, Adobe caches, and user caches. It does not delete or modify anything.")
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button(action: scan) {
                    Label(isScanning ? "Scanning..." : "Start Scan", systemImage: "magnifyingglass")
                }
                .buttonStyle(.borderedProminent)
                .disabled(isScanning)
            }
        }
    }
}

private struct StorageExplorerCard: View {
    let items: [StorageItem]
    let totalBytes: Int64
    @Binding var selectedItemID: StorageItem.ID?

    private var selectedItem: StorageItem? {
        guard let selectedItemID else { return items.first }
        return items.first { $0.id == selectedItemID } ?? items.first
    }

    var body: some View {
        GlassCard(padding: 0) {
            GeometryReader { proxy in
                let compact = proxy.size.width < 760

                Group {
                    if compact {
                        VStack(spacing: 18) {
                            map
                                .frame(minHeight: 360)
                            legend
                        }
                    } else {
                        HStack(alignment: .center, spacing: 22) {
                            map
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            legend
                                .frame(width: 330)
                        }
                    }
                }
                .padding(24)
            }
            .frame(minHeight: 520)
        }
    }

    private var map: some View {
        ZStack {
            StorageRadialMap(
                items: items,
                totalBytes: totalBytes,
                selectedItemID: $selectedItemID
            )
            .padding(12)

            StorageTotalBadge(totalBytes: totalBytes)
            .frame(width: 148, height: 148)
            .background(.ultraThinMaterial, in: Circle())
            .overlay(Circle().strokeBorder(.white.opacity(0.22)))
            .shadow(color: .black.opacity(0.18), radius: 18, y: 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Storage Map")
                    .font(.title2.weight(.semibold))
                Text("Select a segment to inspect why it matters and what to do next.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    StorageLegendRow(
                        item: item,
                        color: StoragePalette.color(at: index),
                        totalBytes: totalBytes,
                        isSelected: item.id == selectedItem?.id
                    ) {
                        selectedItemID = item.id
                    }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Label("No automatic cleanup", systemImage: "checkmark.shield")
                Label("Folder opening only", systemImage: "folder")
                Label("Manual review required", systemImage: "person.text.rectangle")
            }
            .font(.callout)
            .foregroundStyle(.secondary)
        }
    }
}

private struct StorageTotalBadge: View {
    let totalBytes: Int64

    private var parts: (value: String, unit: String) {
        let formatted = ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .file)
        let pieces = formatted.split(separator: " ", maxSplits: 1).map(String.init)
        guard pieces.count == 2 else { return (formatted, "") }
        return (pieces[0], pieces[1].uppercased())
    }

    private var valueFontSize: CGFloat {
        switch parts.value.count {
        case 0...4:
            34
        case 5:
            31
        case 6:
            28
        default:
            25
        }
    }

    var body: some View {
        VStack(spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(parts.value)
                    .font(.system(size: valueFontSize, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                if !parts.unit.isEmpty {
                    Text(parts.unit)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: 118)
            .fixedSize(horizontal: false, vertical: true)

            Text("scanned")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.top, -1)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .file)) scanned")
    }
}

private struct StorageRadialMap: View {
    let items: [StorageItem]
    let totalBytes: Int64
    @Binding var selectedItemID: StorageItem.ID?

    private var segments: [StorageSegment] {
        StorageSegment.makeSegments(items: items, totalBytes: totalBytes)
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let lineWidth = max(54, side * 0.14)
            let selectedLineWidth = lineWidth + 10

            ZStack {
                ForEach(segments) { segment in
                    let isSelected = segment.item.id == selectedItemID
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            selectedItemID = segment.item.id
                        }
                    } label: {
                        ZStack {
                            RadialSegmentShape(
                                startAngle: segment.startAngle,
                                endAngle: segment.endAngle,
                                inset: side * 0.18
                            )
                            .stroke(
                                StoragePalette.color(at: segment.index)
                                    .gradient,
                                style: StrokeStyle(
                                    lineWidth: isSelected ? selectedLineWidth : lineWidth,
                                    lineCap: .butt,
                                    lineJoin: .round
                                )
                            )
                            .shadow(color: StoragePalette.color(at: segment.index).opacity(isSelected ? 0.45 : 0.2), radius: isSelected ? 16 : 8)

                            ForEach(segment.children) { child in
                                RadialSegmentShape(
                                    startAngle: child.startAngle,
                                    endAngle: child.endAngle,
                                    inset: side * child.insetRatio
                                )
                                .stroke(
                                    StoragePalette.color(at: segment.index).opacity(child.opacity),
                                    style: StrokeStyle(lineWidth: max(8, side * child.lineRatio), lineCap: .butt)
                                )
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(segment.item.name), \(segment.item.formattedSize)")
                }
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }
}

private struct StorageSegment: Identifiable {
    let id: StorageItem.ID
    let item: StorageItem
    let index: Int
    let startAngle: Angle
    let endAngle: Angle
    let children: [StorageChildSegment]

    static func makeSegments(items: [StorageItem], totalBytes: Int64) -> [StorageSegment] {
        guard totalBytes > 0 else { return [] }
        let usableDegrees = 342.0
        let gapDegrees = 3.0
        var cursor = -105.0

        return items.enumerated().map { index, item in
            let share = max(Double(item.bytes) / Double(totalBytes), 0.012)
            let sweep = max(usableDegrees * share - gapDegrees, 5)
            let start = cursor
            let end = cursor + sweep
            cursor = end + gapDegrees

            return StorageSegment(
                id: item.id,
                item: item,
                index: index,
                startAngle: .degrees(start),
                endAngle: .degrees(end),
                children: StorageChildSegment.makeChildren(
                    startDegrees: start,
                    endDegrees: end,
                    seed: index,
                    bytes: item.bytes
                )
            )
        }
    }
}

private struct StorageChildSegment: Identifiable {
    let id = UUID()
    let startAngle: Angle
    let endAngle: Angle
    let insetRatio: CGFloat
    let lineRatio: CGFloat
    let opacity: Double

    static func makeChildren(startDegrees: Double, endDegrees: Double, seed: Int, bytes: Int64) -> [StorageChildSegment] {
        let sweep = endDegrees - startDegrees
        guard sweep > 12, bytes > 0 else { return [] }

        let count = min(7, max(2, Int(sweep / 18)))
        return (0..<count).map { childIndex in
            let fraction = Double(childIndex + 1) / Double(count + 2)
            let center = startDegrees + sweep * fraction
            let width = max(2.4, min(8.0, sweep / Double(count + 4)))
            let depth = CGFloat((childIndex + seed) % 4)

            return StorageChildSegment(
                startAngle: .degrees(center - width / 2),
                endAngle: .degrees(center + width / 2),
                insetRatio: 0.31 + depth * 0.055,
                lineRatio: 0.045 + CGFloat((childIndex + seed) % 3) * 0.012,
                opacity: 0.48 + Double((childIndex + seed) % 3) * 0.12
            )
        }
    }
}

private struct RadialSegmentShape: Shape {
    var startAngle: Angle
    var endAngle: Angle
    var inset: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = max(1, min(rect.width, rect.height) / 2 - inset)

        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        return path
    }
}

private struct StorageLegendRow: View {
    let item: StorageItem
    let color: Color
    let totalBytes: Int64
    let isSelected: Bool
    let select: () -> Void

    private var percent: Double {
        guard totalBytes > 0 else { return 0 }
        return Double(item.bytes) / Double(totalBytes)
    }

    var body: some View {
        Button(action: select) {
            HStack(spacing: 10) {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.callout.weight(isSelected ? .semibold : .regular))
                    Text(percent.formatted(.percent.precision(.fractionLength(0...1))))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(item.formattedSize)
                    .font(.callout.monospacedDigit().weight(.semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(isSelected ? color.opacity(0.16) : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct StorageInspectorCard: View {
    let item: StorageItem
    let totalBytes: Int64

    private var percent: Double {
        guard totalBytes > 0 else { return 0 }
        return Double(item.bytes) / Double(totalBytes)
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: iconName)
                        .font(.title2)
                        .foregroundStyle(.blue)
                        .frame(width: 44, height: 44)
                        .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(item.name)
                                .font(.title2.weight(.semibold))
                            Spacer()
                            Text(item.formattedSize)
                                .font(.title3.monospacedDigit().weight(.semibold))
                        }

                        Text("\(percent.formatted(.percent.precision(.fractionLength(0...1)))) of scanned diagnostic locations")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    InfoLine(title: "What was found", value: item.explanation)
                    InfoLine(title: "Suggested action", value: item.suggestedAction)
                    InfoLine(title: "Safety note", value: "MacMedic opens folders and explains findings. It does not remove files automatically.")
                }

                HStack {
                    SeverityBadge(severity: item.riskLevel)
                    Spacer()
                    ActionButton(title: "Open Folder", symbol: "folder") {
                        NSWorkspace.shared.open(URL(fileURLWithPath: item.path))
                    }
                    Button {
                        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: item.path)])
                    } label: {
                        Label("Reveal", systemImage: "arrow.up.forward.app")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private var iconName: String {
        let name = item.name.lowercased()
        if name.contains("onedrive") || name.contains("dropbox") { return "cloud" }
        if name.contains("cache") { return "archivebox" }
        if name.contains("trash") { return "trash" }
        if name.contains("backup") { return "iphone" }
        return "folder"
    }
}

private struct StorageFindingsList: View {
    let items: [StorageItem]
    @Binding var selectedItemID: StorageItem.ID?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Storage Findings")
                .font(.title2.weight(.semibold))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), spacing: 16)], spacing: 16) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            selectedItemID = item.id
                        }
                    } label: {
                        GlassCard {
                            HStack(alignment: .top, spacing: 14) {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(StoragePalette.color(at: index).gradient)
                                    .frame(width: 8)

                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(alignment: .firstTextBaseline) {
                                        Text(item.name)
                                            .font(.headline)
                                        Spacer()
                                        Text(item.formattedSize)
                                            .font(.headline.monospacedDigit())
                                    }
                                    Text(item.suggestedAction)
                                        .font(.callout)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct InfoLine: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.callout)
        }
    }
}

private enum StoragePalette {
    private static let colors: [Color] = [
        .green,
        .cyan,
        .blue,
        .purple,
        .pink,
        .orange,
        .yellow,
        .mint,
        .indigo,
        .red
    ]

    static func color(at index: Int) -> Color {
        colors[index % colors.count]
    }
}
