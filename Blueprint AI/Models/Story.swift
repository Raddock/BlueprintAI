//
//  Story.swift
//  Blueprint AI
//
//  Story model for implementation tasks
//

import Foundation
import UniformTypeIdentifiers
import CoreTransferable

/// A story representing an implementable task for Claude Code
///
/// Stories are "complete knowledge packages" - they contain everything
/// Claude Code needs to implement a task without additional context.
/// This follows the BMAD methodology's "sharding" approach.
struct Story: Codable, Identifiable, Hashable, Transferable {
    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }

    let id: String
    var title: String
    var status: StoryStatus
    var featureLink: String?
    var epic: String?
    var points: Int
    var description: String
    var sourceFile: String?
    var sprint: Int?
    var dependencies: [String]?

    // MARK: - BMAD Knowledge Package Fields

    /// Reference to PRD requirement (e.g., "FR-012", "NFR-003")
    var prdReference: String?

    /// Acceptance criteria - specific, testable conditions for "done"
    var acceptanceCriteria: [String]?

    /// Architectural context - relevant decisions from architecture docs
    var architectureContext: String?

    /// Implementation notes - specific approaches, patterns to use
    var implementationNotes: String?

    /// Reasoning - the "why" behind this story's approach
    var reasoning: String?

    /// Testing criteria - what tests to write, coverage requirements
    var testingCriteria: [String]?

    /// Files to modify - existing files that need changes
    var filesToModify: [String]?

    /// Files to create - new files to be created
    var filesToCreate: [String]?

    enum CodingKeys: String, CodingKey {
        case id, title, status, epic, points, description, sprint, dependencies, reasoning
        case featureLink = "feature_link"
        case sourceFile = "source_file"
        case prdReference = "prd_reference"
        case acceptanceCriteria = "acceptance_criteria"
        case architectureContext = "architecture_context"
        case implementationNotes = "implementation_notes"
        case testingCriteria = "testing_criteria"
        case filesToModify = "files_to_modify"
        case filesToCreate = "files_to_create"
    }

    /// Creates a new story with default values
    static func new(title: String, featureLink: String? = nil, epic: String? = nil, points: Int = 3) -> Story {
        Story(
            id: generateID(),
            title: title,
            status: .notStarted,
            featureLink: featureLink,
            epic: epic,
            points: points,
            description: "",
            sourceFile: nil,
            sprint: nil,
            dependencies: nil,
            prdReference: nil,
            acceptanceCriteria: nil,
            architectureContext: nil,
            implementationNotes: nil,
            reasoning: nil,
            testingCriteria: nil,
            filesToModify: nil,
            filesToCreate: nil
        )
    }

    /// Generates a unique story ID
    private static var idCounter = 0
    static func generateID() -> String {
        idCounter += 1
        return "story_\(String(format: "%03d", idCounter))"
    }

    /// Resets the ID counter (for testing or fresh projects)
    static func resetIDCounter(to value: Int = 0) {
        idCounter = value
    }
}

// Note: StoryStatus enum is now defined in SprintStatus.swift
// Story uses the same StoryStatus enum for consistency with BMAD tracking

