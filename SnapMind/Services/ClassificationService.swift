import Foundation
import UIKit
import Vision

/// OCR + heuristic classification. BRD allows on-device first; this matches MVP without cloud keys.
final class ClassificationService: Sendable {
    static let shared = ClassificationService()

    private init() {}

    func classify(image: UIImage) async -> (ScreenshotCategory, Double, String, String, KnowledgeExtraction, String) {
        let text = await recognizeText(in: image) ?? ""
        let normalized = text.lowercased()

        let category = classifyCategory(from: normalized)
        let confidence = confidenceScore(for: category, text: normalized)
        let title = makeTitle(from: text)
        let summary = makeSummary(category: category, text: text)
        let extraction = extractKnowledge(category: category, text: text)

        return (category, confidence, title, summary, extraction, text)
    }

    /// Re-run summary + extraction when the user overrides category.
    func rebuild(for category: ScreenshotCategory, ocrText: String) -> (String, KnowledgeExtraction) {
        let summary = makeSummary(category: category, text: ocrText)
        let extraction = extractKnowledge(category: category, text: ocrText)
        return (summary, extraction)
    }

    private func recognizeText(in image: UIImage) async -> String? {
        guard let cg = image.cgImage else { return nil }
        return await withCheckedContinuation { cont in
            let request = VNRecognizeTextRequest { request, error in
                guard error == nil,
                      let observations = request.results as? [VNRecognizedTextObservation] else {
                    cont.resume(returning: nil)
                    return
                }
                let lines = observations.compactMap { $0.topCandidates(1).first?.string }
                cont.resume(returning: lines.joined(separator: "\n"))
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            let handler = VNImageRequestHandler(cgImage: cg, options: [:])
            do {
                try handler.perform([request])
            } catch {
                cont.resume(returning: nil)
            }
        }
    }

    private func classifyCategory(from text: String) -> ScreenshotCategory {
        if text.isEmpty { return .other }

        let learnHits = countHits(text, keywords: [
            "article", "research", "study", "tutorial", "guide", "explained", "definition",
            "according", "abstract", "hypothesis", "analysis", "wikipedia", "medium.com",
            "how it works", "learn", "course", "lesson"
        ])
        let inspireHits = countHits(text, keywords: [
            "quote", "aesthetic", "mood", "palette", "inspiration", "design", "creative",
            "beautiful", "art", "photography", "typography", "layout"
        ])
        let doHits = countHits(text, keywords: [
            "recipe", "ingredients", "cook", "workout", "sets", "reps", "visit", "book",
            "deadline", "reminder", "todo", "steps", "ingredient", "minutes", "oven",
            "address", "directions", "schedule", "appointment"
        ])

        let scores: [(ScreenshotCategory, Int)] = [
            (.learn, learnHits),
            (.inspire, inspireHits),
            (.todo, doHits)
        ]
        let best = scores.max(by: { $0.1 < $1.1 })!
        if best.1 == 0 {
            // Long text tends to be reading material
            if text.count > 400 { return .learn }
            return .other
        }
        return best.0
    }

    private func countHits(_ text: String, keywords: [String]) -> Int {
        keywords.reduce(0) { partial, word in
            partial + (text.contains(word) ? 1 : 0)
        }
    }

    private func confidenceScore(for category: ScreenshotCategory, text: String) -> Double {
        var base = 0.55
        if !text.isEmpty { base += 0.1 }
        switch category {
        case .learn: base += min(0.25, Double(countHits(text, keywords: ["article", "research", "tutorial"])) * 0.08)
        case .inspire: base += min(0.2, Double(countHits(text, keywords: ["quote", "design", "aesthetic"])) * 0.1)
        case .todo: base += min(0.25, Double(countHits(text, keywords: ["recipe", "workout", "visit"])) * 0.09)
        case .other: base = 0.45
        }
        return min(0.95, base)
    }

    private func makeTitle(from text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "Screenshot" }
        let firstLine = trimmed.split(separator: "\n", maxSplits: 1).first.map(String.init) ?? trimmed
        let short = firstLine.trimmingCharacters(in: .whitespacesAndNewlines)
        if short.count <= 60 { return short }
        let idx = short.index(short.startIndex, offsetBy: 57)
        return String(short[..<idx]) + "…"
    }

    private func makeSummary(category: ScreenshotCategory, text: String) -> String {
        if text.isEmpty { return "No readable text — review visually." }
        let snippet = String(text.prefix(220))
        switch category {
        case .learn:
            return "Learning capture — \(snippet)…"
        case .inspire:
            return "Inspiration — \(snippet)…"
        case .todo:
            return "Action item — \(snippet)…"
        case .other:
            return "Uncategorized — \(snippet)…"
        }
    }

    private func extractKnowledge(category: ScreenshotCategory, text: String) -> KnowledgeExtraction {
        let sentences = text
            .split(whereSeparator: { ".!?\n".contains($0) })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count > 12 }
        let takeaways = Array(sentences.prefix(3)).map(String.init)

        let tagCandidates = ["learning", "idea", "action", "visual", "read-later", "reference"]
        var tags: [String] = []
        switch category {
        case .learn: tags = ["learning", "read-later"]
        case .inspire: tags = ["inspiration", "creative"]
        case .todo: tags = ["action", "todo"]
        case .other: tags = ["misc"]
        }
        tags.append(contentsOf: tagCandidates.filter { _ in tags.count < 5 })

        switch category {
        case .learn:
            return KnowledgeExtraction(
                keyTakeaways: takeaways.isEmpty ? ["Review screenshot for key ideas."] : takeaways,
                tags: tags,
                theme: nil,
                mood: nil,
                actionSummary: nil,
                suggestedDeadline: nil
            )
        case .inspire:
            return KnowledgeExtraction(
                keyTakeaways: takeaways.isEmpty ? ["Capture the mood or concept in your own words."] : takeaways,
                tags: tags,
                theme: "Creative reference",
                mood: "Curated",
                actionSummary: nil,
                suggestedDeadline: nil
            )
        case .todo:
            return KnowledgeExtraction(
                keyTakeaways: takeaways.isEmpty ? ["Define the next concrete step."] : takeaways,
                tags: tags,
                theme: nil,
                mood: nil,
                actionSummary: sentences.first.map(String.init) ?? "Follow up on this capture.",
                suggestedDeadline: "This week"
            )
        case .other:
            return KnowledgeExtraction(
                keyTakeaways: ["Optional — keep or dismiss."],
                tags: ["misc"],
                theme: nil,
                mood: nil,
                actionSummary: nil,
                suggestedDeadline: nil
            )
        }
    }
}
