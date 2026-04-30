import SwiftUI

/// BRD: landing hub — Pool-inspired piles + Airbnb Services–style clay category icons.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Binding var selectedTab: Int

    private let bucketOrder: [ScreenshotCategory] = [.learn, .inspire, .todo]
    private let gridColumns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    pileHero

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Screenshot with purpose")
                            .font(SnapMindStyle.serif(28))
                            .foregroundStyle(SnapMindStyle.royalBlue)
                            .tracking(-0.5)
                        Text("Capture not just what you saw, but why it matters — then send it to Learn, Inspiration, or Things to do.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    LazyVGrid(columns: gridColumns, spacing: 12) {
                        ForEach(bucketOrder, id: \.self) { cat in
                            categoryTile(cat)
                        }
                    }

                    reviewTile

                    NavigationLink {
                        IdeasBoardView()
                    } label: {
                        HStack(alignment: .center, spacing: 14) {
                            ClayAccentIcon(
                                systemName: "sparkles",
                                top: Color(red: 0.75, green: 0.82, blue: 1.0),
                                bottom: SnapMindStyle.royalBlue,
                                size: 48
                            )
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ideas board")
                                    .font(.headline)
                                    .foregroundStyle(SnapMindStyle.textPrimary)
                                Text("Inspiration you saved from Review")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(model.ideas.count)")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(SnapMindStyle.royalBlue)
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(18)
                        .background(poolCardBackground)
                    }
                    .buttonStyle(.plain)
                }
                .padding(24)
            }
            .background(SnapMindStyle.background)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("SnapMind")
                        .font(SnapMindStyle.serif(20))
                        .foregroundStyle(SnapMindStyle.royalBlue)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var pileHero: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white,
                                Color(red: 0.97, green: 0.98, blue: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 148, height: 188)
                    .shadow(color: .black.opacity(0.1), radius: 24, y: 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.9), lineWidth: 1)
                    )
                    .rotationEffect(.degrees(Double(i - 1) * 7))
                    .offset(x: CGFloat(i - 1) * 8, y: CGFloat(i) * 6)
            }
        }
        .frame(height: 220)
        .frame(maxWidth: .infinity)
    }

    private func categoryTile(_ category: ScreenshotCategory) -> some View {
        Button {
            model.libraryFilter = category
            selectedTab = 2
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center) {
                    ClayCategoryIcon(category: category, size: 56)
                    Spacer(minLength: 8)
                    Text("\(model.items(in: category).count)")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(SnapMindStyle.royalBlue)
                }
                Text(category.brdBucketTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SnapMindStyle.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(category.detailDescription)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(poolCardBackground)
        }
        .buttonStyle(.plain)
    }

    private var reviewTile: some View {
        Button {
            selectedTab = 3
        } label: {
            HStack(alignment: .center, spacing: 14) {
                ClayAccentIcon(
                    systemName: "rectangle.stack.fill",
                    top: Color(red: 0.7, green: 0.88, blue: 0.95),
                    bottom: Color(red: 0.2, green: 0.55, blue: 0.88),
                    size: 48
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text("Review queue")
                        .font(.headline)
                        .foregroundStyle(SnapMindStyle.textPrimary)
                    Text("Keep, export, or save to ideas")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(model.pendingQueue.count)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(SnapMindStyle.royalBlue)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(18)
            .background(poolCardBackground)
        }
        .buttonStyle(.plain)
    }

    private var poolCardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(SnapMindStyle.cardSurface)
            .shadow(color: .black.opacity(0.07), radius: 20, y: 8)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.black.opacity(0.05), lineWidth: 1)
            )
    }
}
