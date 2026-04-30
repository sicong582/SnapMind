import Foundation
import Photos
import SwiftUI
import UIKit

@Observable
@MainActor
final class AppModel {
    var access: PhotoAccessState = .notDetermined
    var items: [ScreenshotItem] = []
    var ideas: [ScreenshotItem] = []
    var isScanning = false
    var scanProgress: String = ""
    var autoScanEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.autoScan) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.autoScan) }
    }
    /// Max screenshots to pull per scan (MVP guardrail).
    var scanBatchLimit: Int = 80

    private enum Keys {
        static let autoScan = "snapmind.autoScan"
    }

    init() {
        UserDefaults.standard.register(defaults: [Keys.autoScan: true])
    }

    func refreshAccess() async {
        access = await PhotoLibraryService.shared.currentAccess()
    }

    func requestPhotoAccess() async {
        access = await PhotoLibraryService.shared.requestAccess()
    }

    func runInitialScanIfNeeded() async {
        guard autoScanEnabled else { return }
        guard access == .authorized || access == .limited else { return }
        await scanLibrary()
    }

    func scanLibrary() async {
        guard !isScanning else { return }
        isScanning = true
        scanProgress = "Finding screenshots…"
        let limit = scanBatchLimit
        let assets = await Task.detached {
            PhotoLibraryService.shared.fetchScreenshotAssets(limit: limit)
        }.value
        await processAssets(assets)
        isScanning = false
        scanProgress = ""
    }

    /// BRD: user-selected photos from the library (upload / add flow).
    func ingestPickedAssetIdentifiers(_ identifiers: [String]) async {
        guard !identifiers.isEmpty else { return }
        guard !isScanning else { return }
        isScanning = true
        scanProgress = "Loading photos…"
        let assets: [PHAsset] = await Task.detached {
            identifiers.compactMap { id -> PHAsset? in
                let r = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil)
                guard r.count > 0 else { return nil }
                return r.object(at: 0)
            }
        }.value
        await processAssets(assets)
        isScanning = false
        scanProgress = ""
    }

    private func processAssets(_ assets: [PHAsset]) async {
        scanProgress = "Processing \(assets.count) screenshots…"
        var built: [ScreenshotItem] = []
        for (index, asset) in assets.enumerated() {
            scanProgress = "Analyzing \(index + 1) / \(assets.count)"
            let image = await loadImage(asset)
            let (cat, conf, title, summary, extraction, ocr) = await ClassificationService.shared.classify(image: image)
            let item = ScreenshotItem(
                id: asset.localIdentifier,
                asset: asset,
                ocrText: ocr,
                category: cat,
                confidence: conf,
                title: title,
                summary: summary,
                extraction: extraction,
                reviewState: .pending
            )
            built.append(item)
        }
        var map = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        for i in built { map[i.id] = i }
        items = map.values.sorted { a, b in
            (a.asset.creationDate ?? .distantPast) > (b.asset.creationDate ?? .distantPast)
        }
    }

    private func loadImage(_ asset: PHAsset) async -> UIImage {
        await withCheckedContinuation { cont in
            let size = CGSize(width: 1200, height: 1200)
            PhotoLibraryService.shared.loadUIImage(for: asset, targetSize: size) { img in
                cont.resume(returning: img ?? UIImage())
            }
        }
    }

    var pendingQueue: [ScreenshotItem] {
        items.filter { $0.reviewState == .pending }
    }

    /// Excludes dismissed items from library / home counts (BRD cleanup flow).
    var activeItems: [ScreenshotItem] {
        items.filter { $0.reviewState != .dismissed }
    }

    func items(in category: ScreenshotCategory) -> [ScreenshotItem] {
        activeItems.filter { $0.category == category }
    }

    /// When set, Library tab can focus one BRD bucket (Things to learn / Inspiration / Things to do).
    var libraryFilter: ScreenshotCategory? = nil

    func overrideCategory(for id: String, to category: ScreenshotCategory) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].category = category
        let rebuilt = ClassificationService.shared.rebuild(for: category, ocrText: items[idx].ocrText)
        items[idx].summary = rebuilt.0
        items[idx].extraction = rebuilt.1
    }

    func markKept(_ id: String) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].reviewState = .kept
    }

    func markDismissed(_ id: String) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].reviewState = .dismissed
    }

    func addToIdeas(_ item: ScreenshotItem) {
        if !ideas.contains(where: { $0.id == item.id }) {
            var copy = item
            copy.reviewState = .kept
            ideas.insert(copy, at: 0)
        }
        markKept(item.id)
    }

    func exportPayload(for item: ScreenshotItem) async -> (markdown: String, image: UIImage?) {
        let md = ExportFormatting.notionStyleMarkdown(
            title: item.title,
            category: item.category,
            summary: item.summary,
            extraction: item.extraction
        )
        return await withCheckedContinuation { cont in
            PhotoLibraryService.shared.loadUIImage(for: item.asset, targetSize: CGSize(width: 1600, height: 1600)) { img in
                cont.resume(returning: (md, img))
            }
        }
    }

    func deleteFromLibrary(_ assets: [PHAsset]) async throws {
        try await PhotoLibraryService.shared.deleteAssets(assets)
        let ids = Set(assets.map(\.localIdentifier))
        items.removeAll { ids.contains($0.id) }
        ideas.removeAll { ids.contains($0.id) }
    }
}

