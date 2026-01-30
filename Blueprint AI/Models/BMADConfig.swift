//
//  BMADConfig.swift
//  Blueprint AI
//
//  BMAD project configuration model for bmad/config.yaml
//

import Foundation

/// BMAD project configuration from bmad/config.yaml
struct BMADConfig: Codable {
    var projectName: String
    var projectType: String
    var projectLevel: Int
    var outputFolder: String
    var bmm: BMMConfig?
    var paths: PathConfig?

    enum CodingKeys: String, CodingKey {
        case projectName = "project_name"
        case projectType = "project_type"
        case projectLevel = "project_level"
        case outputFolder = "output_folder"
        case bmm, paths
    }

    /// Default configuration for projects without config.yaml
    static var `default`: BMADConfig {
        BMADConfig(
            projectName: "Untitled",
            projectType: "unknown",
            projectLevel: 2,
            outputFolder: "docs",
            bmm: .default,
            paths: .default
        )
    }

    /// Resolved path to workflow status file
    func workflowStatusPath(relativeTo projectURL: URL) -> URL {
        if let path = bmm?.workflowStatusFile {
            return projectURL.appendingPathComponent(path)
        }
        return projectURL.appendingPathComponent("docs/bmm-workflow-status.yaml")
    }

    /// Resolved path to sprint status file
    func sprintStatusPath(relativeTo projectURL: URL) -> URL {
        if let path = bmm?.sprintStatusFile {
            return projectURL.appendingPathComponent(path)
        }
        return projectURL.appendingPathComponent("docs/sprint-status.yaml")
    }

    /// Resolved path to docs folder
    func docsPath(relativeTo projectURL: URL) -> URL {
        let folder = paths?.docs ?? outputFolder
        return projectURL.appendingPathComponent(folder)
    }

    /// Resolved path to stories folder
    func storiesPath(relativeTo projectURL: URL) -> URL {
        if let stories = paths?.stories {
            return projectURL.appendingPathComponent(stories)
        }
        return docsPath(relativeTo: projectURL).appendingPathComponent("stories")
    }
}

/// BMM (BMAD Module Management) configuration
struct BMMConfig: Codable {
    var workflowStatusFile: String?
    var sprintStatusFile: String?

    enum CodingKeys: String, CodingKey {
        case workflowStatusFile = "workflow_status_file"
        case sprintStatusFile = "sprint_status_file"
    }

    static var `default`: BMMConfig {
        BMMConfig(
            workflowStatusFile: "docs/bmm-workflow-status.yaml",
            sprintStatusFile: "docs/sprint-status.yaml"
        )
    }
}

/// Path configuration for BMAD project
struct PathConfig: Codable {
    var docs: String?
    var stories: String?
    var tests: String?

    static var `default`: PathConfig {
        PathConfig(
            docs: "docs",
            stories: "docs/stories",
            tests: "tests"
        )
    }
}

/// Result of loading BMAD project data
struct BMADProjectData {
    var config: BMADConfig
    var workflowStatus: WorkflowStatus?
    var sprintStatus: SprintStatus?

    /// Whether the project has completed sprint planning
    var hasSprintPlanning: Bool {
        sprintStatus != nil
    }

    /// Current workflow phase based on workflow status
    var currentPhase: Int {
        workflowStatus?.currentPhaseNumber ?? 1
    }

    /// Phase display name
    var currentPhaseName: String {
        switch currentPhase {
        case 1: return "Analysis"
        case 2: return "Planning"
        case 3: return "Solutioning"
        case 4: return "Implementation"
        default: return "Unknown"
        }
    }

    /// All completed workflow steps (those with file paths)
    var completedSteps: [WorkflowPhase] {
        workflowStatus?.phases.filter { $0.isComplete } ?? []
    }

    /// All stories from sprint status
    var allStories: [StoryReference] {
        sprintStatus?.allStories ?? []
    }
}
