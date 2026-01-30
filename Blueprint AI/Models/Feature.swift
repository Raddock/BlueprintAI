//
//  Feature.swift
//  Blueprint AI
//
//  Feature model with user stories and acceptance criteria
//

import Foundation

/// A feature representing a user-facing capability
struct Feature: Codable, Identifiable, Hashable {
    let id: String
    var title: String
    var description: String?
    var status: FeatureStatus
    var priority: Priority?
    var userStory: String
    var sourceFile: String?
    var sourceLine: Int?
    var acceptanceCriteria: [AcceptanceCriterion]
    var mockups: [Mockup]
    var researchLinks: [String]
    var storyLinks: [String]

    enum CodingKeys: String, CodingKey {
        case id, title, description, status, priority, mockups
        case userStory = "user_story"
        case sourceFile = "source_file"
        case sourceLine = "source_line"
        case acceptanceCriteria = "acceptance_criteria"
        case researchLinks = "research_links"
        case storyLinks = "story_links"
    }

    /// Creates a new feature with default values
    static func new(title: String, description: String? = nil, userStory: String = "", priority: Priority? = nil) -> Feature {
        Feature(
            id: generateID(),
            title: title,
            description: description,
            status: .draft,
            priority: priority,
            userStory: userStory,
            sourceFile: nil,
            sourceLine: nil,
            acceptanceCriteria: [],
            mockups: [],
            researchLinks: [],
            storyLinks: []
        )
    }

    /// Generates a unique feature ID
    private static var idCounter = 0
    static func generateID() -> String {
        idCounter += 1
        return "feat_\(String(format: "%03d", idCounter))"
    }

    /// Resets the ID counter (for testing or fresh projects)
    static func resetIDCounter(to value: Int = 0) {
        idCounter = value
    }

    /// Count of completed acceptance criteria
    var completedCriteriaCount: Int {
        acceptanceCriteria.filter { $0.done }.count
    }

    /// Whether all criteria are complete
    var allCriteriaComplete: Bool {
        !acceptanceCriteria.isEmpty && acceptanceCriteria.allSatisfy { $0.done }
    }
}

/// Status of a feature in the planning process
enum FeatureStatus: String, Codable, CaseIterable, Hashable {
    case draft
    case design
    case ready

    var displayName: String {
        switch self {
        case .draft: return "Draft"
        case .design: return "Design"
        case .ready: return "Ready"
        }
    }

    var colorName: String {
        switch self {
        case .draft: return "warning"
        case .design: return "purple"
        case .ready: return "success"
        }
    }
}

/// Priority level for features (MoSCoW method)
enum Priority: String, Codable, CaseIterable, Hashable {
    case mustHave = "must_have"
    case shouldHave = "should_have"
    case couldHave = "could_have"

    var displayName: String {
        switch self {
        case .mustHave: return "Must Have"
        case .shouldHave: return "Should Have"
        case .couldHave: return "Could Have"
        }
    }

    var colorName: String {
        switch self {
        case .mustHave: return "error"
        case .shouldHave: return "warning"
        case .couldHave: return "success"
        }
    }

    var shortName: String {
        switch self {
        case .mustHave: return "Must"
        case .shouldHave: return "Should"
        case .couldHave: return "Could"
        }
    }
}

/// An acceptance criterion for a feature
struct AcceptanceCriterion: Codable, Identifiable, Hashable {
    let id: String
    var text: String
    var done: Bool

    enum CodingKeys: String, CodingKey {
        case id, text, done
    }

    /// Creates a new acceptance criterion
    static func new(text: String) -> AcceptanceCriterion {
        AcceptanceCriterion(
            id: "ac_\(UUID().uuidString.prefix(8).lowercased())",
            text: text,
            done: false
        )
    }
}

/// A mockup image linked to a feature
struct Mockup: Codable, Identifiable, Hashable {
    var id: String { path }
    let path: String
    var label: String

    enum CodingKeys: String, CodingKey {
        case path, label
    }
}
