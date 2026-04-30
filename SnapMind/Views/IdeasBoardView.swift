import SwiftUI

struct IdeasBoardView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if model.ideas.isEmpty {
                ContentUnavailableView(
                    "Ideas board",
                    systemImage: "sparkles",
                    description: Text("Send inspiration captures here from Review.")
                )
            } else {
                List {
                    ForEach(model.ideas) { item in
                        HStack(spacing: 14) {
                            AssetThumbnailView(asset: item.asset, cornerRadius: 12)
                                .frame(width: 64, height: 64)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.headline)
                                Text(item.extraction.theme ?? item.summary)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        .listRowBackground(Color.white)
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .background(SnapMindStyle.background)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Inspiration")
                    .font(SnapMindStyle.serif(20))
                    .foregroundStyle(SnapMindStyle.royalBlue)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
