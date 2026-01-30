//
//  ResearchNote.swift
//  Blueprint AI
//
//  Research note model for capturing project research
//

import Foundation

/// A research note capturing project research and insights
struct ResearchNote: Codable, Identifiable, Hashable {
    let id: String
    var title: String
    var createdAt: Date
    var tags: [String]
    var contentType: ContentType
    var content: String?
    var filePath: String?
    var featureLinks: [String]

    enum CodingKeys: String, CodingKey {
        case id, title, tags, content
        case createdAt = "created_at"
        case contentType = "content_type"
        case filePath = "file_path"
        case featureLinks = "feature_links"
    }

    /// Creates a new inline research note
    static func new(title: String, content: String = "", tags: [String] = []) -> ResearchNote {
        ResearchNote(
            id: generateID(),
            title: title,
            createdAt: Date(),
            tags: tags,
            contentType: .inline,
            content: content,
            filePath: nil,
            featureLinks: []
        )
    }

    /// Creates a new file-based research note
    static func newFromFile(title: String, filePath: String, tags: [String] = []) -> ResearchNote {
        ResearchNote(
            id: generateID(),
            title: title,
            createdAt: Date(),
            tags: tags,
            contentType: .file,
            content: nil,
            filePath: filePath,
            featureLinks: []
        )
    }

    /// Generates a unique research note ID
    private static var idCounter = 0
    static func generateID() -> String {
        idCounter += 1
        return "research_\(String(format: "%03d", idCounter))"
    }

    /// Resets the ID counter (for testing or fresh projects)
    static func resetIDCounter(to value: Int = 0) {
        idCounter = value
    }

    /// Content excerpt for display (first 100 characters)
    var excerpt: String {
        guard let content = content else { return "" }
        if content.count <= 100 {
            return content
        }
        return String(content.prefix(100)) + "..."
    }
}

/// Type of content storage for research notes
enum ContentType: String, Codable, Hashable {
    case inline
    case file
}

/// Common tags for research notes
enum ResearchTag: String, CaseIterable {
    case competitive
    case technical
    case uiReference = "ui-reference"
    case methodology
    case workflow
    case api
    case sdk

    var displayName: String {
        switch self {
        case .competitive: return "Competitive"
        case .technical: return "Technical"
        case .uiReference: return "UI Reference"
        case .methodology: return "Methodology"
        case .workflow: return "Workflow"
        case .api: return "API"
        case .sdk: return "SDK"
        }
    }
}
