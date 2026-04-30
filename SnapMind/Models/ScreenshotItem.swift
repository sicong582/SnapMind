import Foundation
import Photos

struct ScreenshotItem: Identifiable, Equatable {
    let id: String
    let asset: PHAsset
    /// Raw OCR text used for classification and overrides.
    var ocrText: String
    var category: ScreenshotCategory
    var confidence: Double
    var title: String
    var summary: String
    var extraction: KnowledgeExtraction
    var reviewState: ReviewState

    enum ReviewState: String, Codable, Hashable {
        case pending
        case kept
        case dismissed
    }

    static func == (lhs: ScreenshotItem, rhs: ScreenshotItem) -> Bool {
        lhs.id == rhs.id
            && lhs.ocrText == rhs.ocrText
            && lhs.category == rhs.category
            && lhs.confidence == rhs.confidence
            && lhs.title == rhs.title
            && lhs.summary == rhs.summary
            && lhs.extraction == rhs.extraction
            && lhs.reviewState == rhs.reviewState
    }
}

struct KnowledgeExtraction: Equatable, Codable {
    var keyTakeaways: [String]
    var tags: [String]
    var theme: String?
    var mood: String?
    var actionSummary: String?
    var suggestedDeadline: String?
}
