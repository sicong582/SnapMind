import SwiftUI

struct ReviewQueueView: View {
    @Environment(AppModel.self) private var model
    @State private var shareItems: ShareItems?
    @State private var insightsItem: ScreenshotItem?

    var body: some View {
        NavigationStack {
            ZStack {
                SnapMindStyle.background.ignoresSafeArea()

                if model.pendingQueue.isEmpty {
                    ContentUnavailableView(
                        "Queue clear",
                        systemImage: "checkmark.circle",
                        description: Text("Scan your library or everything is reviewed.")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(model.pendingQueue) { item in
                                ReviewCard(
                                    item: item,
                                    onOverride: { cat in model.overrideCategory(for: item.id, to: cat) },
                                    onInsights: { insightsItem = item },
                                    onKeep: { model.markKept(item.id) },
                                    onIdeas: { model.addToIdeas(item) },
                                    onDismiss: { model.markDismissed(item.id) },
                                    onExport: {
                                        Task {
                                            let payload = await model.exportPayload(for: item)
                                            var items: [Any] = [payload.markdown]
                                            if let img = payload.image { items.append(img) }
                                            shareItems = ShareItems(items: items)
                                        }
                                    },
                                    onDeleteFromLibrary: {
                                        Task {
                                            try? await model.deleteFromLibrary([item.asset])
                                        }
                                    }
                                )
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Review")
                        .font(SnapMindStyle.serif(20))
                        .foregroundStyle(SnapMindStyle.royalBlue)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $shareItems) { bundle in
                ShareSheet(items: bundle.items)
            }
            .fullScreenCover(item: $insightsItem) { item in
                AIInsightsFlowView(item: item)
            }
        }
    }
}

private struct ShareItems: Identifiable {
    let id = UUID()
    let items: [Any]
}

private struct ReviewCard: View {
    let item: ScreenshotItem
    var onOverride: (ScreenshotCategory) -> Void
    var onInsights: () -> Void
    var onKeep: () -> Void
    var onIdeas: () -> Void
    var onDismiss: () -> Void
    var onExport: () -> Void
    var onDeleteFromLibrary: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                AssetThumbnailView(asset: item.asset, cornerRadius: 14)
                    .frame(width: 96, height: 96)

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.headline)
                        .foregroundStyle(SnapMindStyle.textPrimary)
                        .lineLimit(2)

                    Label(item.category.rawValue, systemImage: item.category.systemImage)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(SnapMindStyle.royalBlue)

                    Text(String(format: "Confidence %.0f%%", item.confidence * 100))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(item.summary)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
            }

            Picker("Category", selection: Binding(
                get: { item.category },
                set: { onOverride($0) }
            )) {
                ForEach(ScreenshotCategory.allCases, id: \.self) { cat in
                    Text(cat.rawValue).tag(cat)
                }
            }
            .pickerStyle(.segmented)

            HStack(spacing: 10) {
                Button("Insights", action: onInsights)
                    .buttonStyle(.borderedProminent)
                    .tint(SnapMindStyle.royalBlue)

                Button("Export", action: onExport)
                    .buttonStyle(.bordered)

                Button("Ideas", action: onIdeas)
                    .buttonStyle(.bordered)

                Button("Keep", action: onKeep)
                    .buttonStyle(.bordered)

                Menu {
                    Button("Dismiss", role: .destructive, action: onDismiss)
                    Button("Delete from library", role: .destructive, action: onDeleteFromLibrary)
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 24, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
    }
}
