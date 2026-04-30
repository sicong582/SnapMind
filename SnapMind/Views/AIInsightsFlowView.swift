import Photos
import SwiftUI
import UIKit

/// After scan + classification: show structured **AI insights**, then let the user finish with a **3D paper** gesture — crumple (done) or fold into a plane (share).
struct AIInsightsFlowView: View {
    let item: ScreenshotItem

    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model

    @State private var shareBundle: ShareActivityBundle?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    insightSections

                    Text("When you’re done")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SnapMindStyle.textPrimary)
                        .padding(.top, 8)

                    Text("Drag the screenshot downward to crumple (done), or toward the right to fold a paper plane and share.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    Paper3DDisposalView(asset: item.asset) {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        model.markDismissed(item.id)
                        dismiss()
                    } onPlane: {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        model.markKept(item.id)
                        Task {
                            let payload = await model.exportPayload(for: item)
                            var items: [Any] = [payload.markdown]
                            if let img = payload.image { items.append(img) }
                            shareBundle = ShareActivityBundle(items: items)
                        }
                    }
                    .frame(height: 320)
                    .padding(.top, 4)
                }
                .padding(20)
            }
            .background(SnapMindStyle.background)
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .toolbarBackground(SnapMindStyle.background, for: .navigationBar)
        }
        .sheet(item: $shareBundle) { bundle in
            ShareSheet(items: bundle.items)
        }
    }

    private var insightSections: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(item.title)
                .font(SnapMindStyle.serif(22))
                .foregroundStyle(SnapMindStyle.royalBlue)
                .fixedSize(horizontal: false, vertical: true)

            Label(insightHeadline, systemImage: item.category.systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SnapMindStyle.royalBlue)

            ForEach(Array(insightRows.enumerated()), id: \.offset) { _, row in
                VStack(alignment: .leading, spacing: 8) {
                    Text(row.title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    ForEach(Array(row.lines.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.body)
                            .foregroundStyle(SnapMindStyle.textPrimary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.06), radius: 16, y: 6)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.black.opacity(0.05), lineWidth: 1)
                )
            }
        }
    }

    private var insightHeadline: String {
        switch item.category {
        case .learn: return "Knowledge notes"
        case .inspire: return "Inspiration board"
        case .todo: return "Check-ins & checklist"
        case .other: return "Summary"
        }
    }

    private var insightRows: [(title: String, lines: [String])] {
        var rows: [(String, [String])] = []
        let ex = item.extraction
        switch item.category {
        case .learn:
            let lines = ex.keyTakeaways.isEmpty ? [item.summary] : ex.keyTakeaways
            rows.append(("Key takeaways", lines))
            if let theme = ex.theme { rows.append(("Theme", [theme])) }
            if !ex.tags.isEmpty { rows.append(("Tags", ex.tags)) }
        case .inspire:
            var moodLines: [String] = []
            if let m = ex.mood { moodLines.append("Mood: \(m)") }
            if let t = ex.theme { moodLines.append("Visual theme: \(t)") }
            if moodLines.isEmpty { moodLines = [item.summary] }
            rows.append(("Board", moodLines))
            if !ex.tags.isEmpty { rows.append(("Palette & tags", ex.tags)) }
        case .todo:
            rows.append(("Action & places", [ex.actionSummary ?? item.summary]))
            if let d = ex.suggestedDeadline { rows.append(("Timing", [d])) }
            if !ex.tags.isEmpty { rows.append(("Shopping / errands", ex.tags)) }
        case .other:
            rows.append(("Notes", [item.summary]))
        }
        return rows
    }
}

private struct ShareActivityBundle: Identifiable {
    let id = UUID()
    let items: [Any]
}

// MARK: - 3D paper (crumple ↓ · plane →)

private struct Paper3DDisposalView: View {
    let asset: PHAsset
    var onCrumple: () -> Void
    var onPlane: () -> Void

    @State private var paperImage: UIImage?
    @State private var drag = CGSize.zero
    @State private var committed: Commit?
    @State private var hidePaper = false

    private enum Commit {
        case crumple
        case plane
    }

    private let paperW: CGFloat = 200
    private let paperH: CGFloat = 260
    private let threshold: CGFloat = 96

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Soft zones (depth cues)
                VStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.92, green: 0.93, blue: 0.95).opacity(0.85),
                                    Color(red: 0.88, green: 0.89, blue: 0.92).opacity(0.5)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: geo.size.height * 0.38)
                        .overlay(alignment: .top) {
                            Label("Crumple — done", systemImage: "trash.circle.fill")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                                .padding(.top, 10)
                        }
                }
                HStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.88, green: 0.93, blue: 1.0).opacity(0.9),
                                    Color(red: 0.82, green: 0.9, blue: 1.0).opacity(0.45)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * 0.36)
                        .overlay(alignment: .bottom) {
                            Label("Plane — share", systemImage: "paperplane.circle.fill")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(SnapMindStyle.royalBlue.opacity(0.85))
                                .padding(.bottom, 8)
                        }
                }

                if !hidePaper {
                    paperLayer
                        .position(x: geo.size.width / 2 + drag.width, y: geo.size.height / 2 + drag.height)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .task(id: asset.localIdentifier) {
            paperImage = await PhotoLibraryService.shared.loadUIImageAsync(
                for: asset,
                targetSize: CGSize(width: 800, height: 1000)
            )
        }
    }

    private var paperLayer: some View {
        let dominant = dominantAxis(drag)
        let crumpleP: CGFloat = {
            guard dominant == .vertical else { return 0 }
            return min(1, max(0, drag.height / threshold))
        }()
        let planeP: CGFloat = {
            guard dominant == .horizontal else { return 0 }
            return min(1, max(0, drag.width / threshold))
        }()

        let crumpleActive = committed == .crumple ? 1.0 : crumpleP
        let planeActive = committed == .plane ? 1.0 : planeP

        return ZStack {
            RoundedRectangle(cornerRadius: 18 - crumpleActive * 10, style: .continuous)
                .fill(Color.white)
                .frame(width: paperW, height: paperH)
                .shadow(color: .black.opacity(0.18 - crumpleActive * 0.08), radius: 20 - crumpleActive * 8, y: 12)

            Group {
                if let paperImage {
                    Image(uiImage: paperImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.secondary.opacity(0.15)
                }
            }
            .frame(width: paperW - 4, height: paperH - 4)
            .clipShape(RoundedRectangle(cornerRadius: 16 - crumpleActive * 8, style: .continuous))
        }
        .frame(width: paperW, height: paperH)
        .scaleEffect(1 - crumpleActive * 0.62)
        .rotation3DEffect(
            .degrees(Double(-crumpleActive * 28 + planeActive * -55)),
            axis: (x: 1, y: CGFloat(crumpleActive * 0.4 + planeActive * 0.2), z: CGFloat(crumpleActive * 0.35)),
            anchor: .center,
            anchorZ: 0,
            perspective: 0.45
        )
        .rotation3DEffect(
            .degrees(Double(planeActive * 72)),
            axis: (x: 0.15, y: 1, z: 0.05),
            anchor: .center,
            anchorZ: 0,
            perspective: 0.5
        )
        .offset(x: planeActive * 40, y: crumpleActive * 35)
        .gesture(
            DragGesture()
                .onChanged { value in
                    guard committed == nil else { return }
                    drag = value.translation
                }
                .onEnded { value in
                    guard committed == nil else { return }
                    let t = value.translation
                    let ax = abs(t.width)
                    let ay = abs(t.height)
                    if ax > ay, t.width > threshold * 0.65 {
                        commitPlane()
                    } else if ay > ax, t.height > threshold * 0.65 {
                        commitCrumple()
                    } else {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                            drag = .zero
                        }
                    }
                }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Screenshot paper. Drag down to crumple and finish, or right to fold and share.")
    }

    private enum AxisDir {
        case vertical
        case horizontal
    }

    private func dominantAxis(_ s: CGSize) -> AxisDir {
        abs(s.height) >= abs(s.width) ? .vertical : .horizontal
    }

    private func commitCrumple() {
        committed = .crumple
        withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
            drag = CGSize(width: 0, height: threshold * 1.35)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeOut(duration: 0.22)) {
                hidePaper = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                onCrumple()
            }
        }
    }

    private func commitPlane() {
        committed = .plane
        withAnimation(.spring(response: 0.52, dampingFraction: 0.72)) {
            drag = CGSize(width: threshold * 1.6, height: -12)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.48) {
            withAnimation(.easeIn(duration: 0.25)) {
                hidePaper = true
            }
            onPlane()
        }
    }
}
