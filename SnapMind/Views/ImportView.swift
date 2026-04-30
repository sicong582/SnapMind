import Photos
import PhotosUI
import SwiftUI

/// BRD: Library scan & import + user-selected photos (upload flow).
struct ImportView: View {
    @Environment(AppModel.self) private var model
    @State private var selection: [PhotosPickerItem] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Add screenshots")
                        .font(SnapMindStyle.serif(26))
                        .foregroundStyle(SnapMindStyle.royalBlue)

                    Text("Scan every screenshot in your library, or choose specific photos to classify into Learn, Inspiration, and Things to do.")
                        .font(.body)
                        .foregroundStyle(.secondary)

                    PhotosPicker(
                        selection: $selection,
                        maxSelectionCount: 50,
                        matching: .images,
                        photoLibrary: PHPhotoLibrary.shared()
                    ) {
                        Label("Choose from library", systemImage: "photo.on.rectangle.angled")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(model.isScanning)

                    if !selection.isEmpty {
                        Button {
                            Task { await processSelection() }
                        } label: {
                            Label(
                                "Add \(selection.count) to SnapMind",
                                systemImage: "arrow.down.circle.fill"
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(SnapMindStyle.royalBlue)
                        .disabled(model.isScanning)
                    }

                    Divider().padding(.vertical, 4)

                    Text("Full library scan")
                        .font(.headline)
                        .foregroundStyle(SnapMindStyle.textPrimary)

                    Text("Separates screenshots from photos automatically (up to your batch limit in Settings).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    Button {
                        Task { await model.scanLibrary() }
                    } label: {
                        Label(model.isScanning ? "Scanning…" : "Scan screenshot library", systemImage: "arrow.triangle.2.circlepath")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(SnapMindStyle.royalBlue)
                    .disabled(model.isScanning)

                    if !model.scanProgress.isEmpty {
                        Text(model.scanProgress)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    if model.items.isEmpty && !model.isScanning {
                        Text("No items yet. Choose photos or run a full scan.")
                            .font(.footnote)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(24)
            }
            .background(SnapMindStyle.background)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Import")
                        .font(SnapMindStyle.serif(20))
                        .foregroundStyle(SnapMindStyle.royalBlue)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func processSelection() async {
        let ids = selection.compactMap(\.itemIdentifier)
        guard !ids.isEmpty else { return }
        await model.ingestPickedAssetIdentifiers(ids)
        selection = []
    }
}
