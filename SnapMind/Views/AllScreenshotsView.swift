import SwiftUI

/// BRD: “homepage” of all processed screenshots, grouped by Things to learn / Inspiration / Things to do.
struct AllScreenshotsView: View {
    @Environment(AppModel.self) private var model

    private let ordered: [ScreenshotCategory] = [.learn, .inspire, .todo, .other]

    var body: some View {
        NavigationStack {
            Group {
                if model.activeItems.isEmpty {
                    ContentUnavailableView(
                        "No screenshots yet",
                        systemImage: "photo.on.rectangle.angled",
                        description: Text("Import or scan your library from the Import tab.")
                    )
                } else if let filter = model.libraryFilter, model.items(in: filter).isEmpty {
                    ContentUnavailableView(
                        "Nothing here yet",
                        systemImage: "tray",
                        description: Text("No screenshots in \(filter.brdBucketTitle). Try another category or clear the filter.")
                    )
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Button("Show all") {
                                model.libraryFilter = nil
                            }
                        }
                    }
                } else {
                    List {
                        if let filter = model.libraryFilter {
                            Section {
                                Button("Show all categories") {
                                    model.libraryFilter = nil
                                }
                                .foregroundStyle(SnapMindStyle.royalBlue)
                            }
                        }

                        ForEach(sectionsToShow, id: \.self) { category in
                            let rows = model.items(in: category)
                            if !rows.isEmpty {
                                Section(category.brdBucketTitle) {
                                    ForEach(rows) { item in
                                        NavigationLink {
                                            ScreenshotDetailView(item: item)
                                        } label: {
                                            LibraryRow(item: item)
                                        }
                                        .listRowBackground(Color.white)
                                    }
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(SnapMindStyle.background)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Library")
                        .font(SnapMindStyle.serif(20))
                        .foregroundStyle(SnapMindStyle.royalBlue)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var sectionsToShow: [ScreenshotCategory] {
        if let f = model.libraryFilter {
            return [f]
        }
        return ordered
    }
}

private struct LibraryRow: View {
    let item: ScreenshotItem

    var body: some View {
        HStack(spacing: 14) {
            AssetThumbnailView(asset: item.asset, cornerRadius: 12)
                .frame(width: 56, height: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SnapMindStyle.textPrimary)
                    .lineLimit(2)
                Text(item.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

/// Lightweight detail for library browsing (BRD knowledge extraction preview).
private struct ScreenshotDetailView: View {
    let item: ScreenshotItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AssetThumbnailView(asset: item.asset, cornerRadius: 16)
                    .frame(maxHeight: 220)
                    .frame(maxWidth: .infinity)

                Text(item.title)
                    .font(SnapMindStyle.serif(22))

                Label(item.category.brdBucketTitle, systemImage: item.category.systemImage)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(SnapMindStyle.royalBlue)

                Text(item.summary)
                    .font(.body)
                    .foregroundStyle(.secondary)

                if !item.extraction.keyTakeaways.isEmpty {
                    Text("Key takeaways")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    ForEach(item.extraction.keyTakeaways, id: \.self) { line in
                        Text("• \(line)")
                            .font(.subheadline)
                    }
                }

                if !(item.extraction.tags.isEmpty) {
                    FlowTags(tags: item.extraction.tags)
                }
            }
            .padding(24)
        }
        .background(SnapMindStyle.background)
        .navigationTitle("Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct FlowTags: View {
    let tags: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tags")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72))], alignment: .leading, spacing: 8) {
                ForEach(tags, id: \.self) { t in
                    Text(t)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.black.opacity(0.06), lineWidth: 1)
                        )
                }
            }
        }
    }
}
