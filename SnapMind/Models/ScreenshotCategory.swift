import Foundation

enum ScreenshotCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case learn = "Learn"
    case inspire = "Inspire"
    case todo = "Do"
    case other = "Other"

    var id: String { rawValue }

    var detailDescription: String {
        switch self {
        case .learn:
            return "Articles, explainers, how-tos, research"
        case .inspire:
            return "Quotes, aesthetics, design references"
        case .todo:
            return "Recipes, plans, places to visit, actionable items"
        case .other:
            return "Non-essential or unclear"
        }
    }

    var systemImage: String {
        switch self {
        case .learn: return "book.closed.fill"
        case .inspire: return "sparkles"
        case .todo: return "checklist"
        case .other: return "tray"
        }
    }

    /// Icons for clay-style tiles (rounded, friendly silhouettes).
    var roundedIconName: String {
        switch self {
        case .learn: return "book.circle.fill"
        case .inspire: return "sparkles"
        case .todo: return "checkmark.circle.fill"
        case .other: return "tray.circle.fill"
        }
    }

    /// Bundled 3D category art in Assets.xcassets (`Other` falls back to SF Symbol).
    var categoryAssetImageName: String? {
        switch self {
        case .learn: return "CategoryLearn"
        case .inspire: return "CategoryInspire"
        case .todo: return "CategoryTodo"
        case .other: return nil
        }
    }

    /// BRD v0.1 — three high-value buckets + Other.
    var brdBucketTitle: String {
        switch self {
        case .learn: return "Things to learn"
        case .inspire: return "Inspiration & ideas"
        case .todo: return "Things to do"
        case .other: return "Other"
        }
    }
}
