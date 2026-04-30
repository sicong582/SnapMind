import Foundation

enum ExportFormatting {
    static func notionStyleMarkdown(
        title: String,
        category: ScreenshotCategory,
        summary: String,
        extraction: KnowledgeExtraction,
        sourceNote: String = "Exported from SnapMind"
    ) -> String {
        var md = "# \(title)\n\n"
        md += "**Category:** \(category.rawValue)\n\n"
        md += "## Summary\n\(summary)\n\n"
        if !extraction.keyTakeaways.isEmpty {
            md += "## Key takeaways\n"
            for line in extraction.keyTakeaways {
                md += "- \(line)\n"
            }
            md += "\n"
        }
        if !extraction.tags.isEmpty {
            md += "**Tags:** \(extraction.tags.joined(separator: ", "))\n\n"
        }
        if let theme = extraction.theme {
            md += "**Theme:** \(theme)\n\n"
        }
        if let mood = extraction.mood {
            md += "**Mood:** \(mood)\n\n"
        }
        if let action = extraction.actionSummary {
            md += "## Action\n\(action)\n\n"
        }
        if let deadline = extraction.suggestedDeadline {
            md += "**Suggested deadline:** \(deadline)\n\n"
        }
        md += "---\n_\(sourceNote)_\n"
        return md
    }
}
