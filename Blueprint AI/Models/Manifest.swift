//
//  Manifest.swift
//  Blueprint AI
//
//  Complete manifest model for blueprint.yaml serialization
//

import Foundation

/// Complete project manifest for YAML serialization
struct Manifest: Codable {
    var manifestVersion: String
    var project: Project
    var sources: SourcePaths
    var features: [Feature]
    var research: [ResearchNote]
    var stories: [Story]
    var designSystem: DesignSystem
    var uiState: UIState

    enum CodingKeys: String, CodingKey {
        case manifestVersion = "manifest_version"
        case project, sources, features, research, stories
        case designSystem = "design_system"
        case uiState = "ui_state"
    }

    /// Creates a new empty manifest
    static func new(projectName: String, projectType: ProjectType = .desktopApp) -> Manifest {
        Manifest(
            manifestVersion: "1.0",
            project: .new(name: projectName, type: projectType),
            sources: .default,
            features: [],
            research: [],
            stories: [],
            designSystem: .default,
            uiState: .default
        )
    }
}

/// Source file path references
struct SourcePaths: Codable, Hashable {
    var projectRoot: String
    var claudeMd: String?
    var featuresMd: String?
    var uiConventionsMd: String?
    var architectureMd: String?
    var storiesFolder: String?
    var researchFolder: String?
    var mockupsFolder: String?

    enum CodingKeys: String, CodingKey {
        case projectRoot = "project_root"
        case claudeMd = "claude_md"
        case featuresMd = "features_md"
        case uiConventionsMd = "ui_conventions_md"
        case architectureMd = "architecture_md"
        case storiesFolder = "stories_folder"
        case researchFolder = "research_folder"
        case mockupsFolder = "mockups_folder"
    }

    static var `default`: SourcePaths {
        SourcePaths(
            projectRoot: "./",
            claudeMd: "./CLAUDE.md",
            featuresMd: "./FEATURES.md",
            uiConventionsMd: "./UI_CONVENTIONS.md",
            architectureMd: "./ARCHITECTURE.md",
            storiesFolder: "./docs/stories/",
            researchFolder: "./research/",
            mockupsFolder: "./mockups/"
        )
    }
}

/// UI state for persistence
struct UIState: Codable, Hashable {
    var currentView: String
    var selectedFeature: String?
    var kanbanScrollPosition: Int?
    var sidebarCollapsed: Bool

    enum CodingKeys: String, CodingKey {
        case currentView = "current_view"
        case selectedFeature = "selected_feature"
        case kanbanScrollPosition = "kanban_scroll_position"
        case sidebarCollapsed = "sidebar_collapsed"
    }

    static var `default`: UIState {
        UIState(
            currentView: "dashboard",
            selectedFeature: nil,
            kanbanScrollPosition: nil,
            sidebarCollapsed: false
        )
    }
}

// Chat-related types removed in pivot cleanup (EPIC-001)
