//
//  Project.swift
//  Blueprint AI
//
//  Core project metadata model
//

import Foundation

/// Root project model containing metadata
struct Project: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var description: String
    var type: ProjectType
    var level: Int
    var phase: ProjectPhase
    var projectURL: URL?
    var createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, name, description, type, level, phase
        case projectURL = "project_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    /// Creates a new project with default values
    static func new(name: String, type: ProjectType = .macApp, level: Int = 2) -> Project {
        let now = Date()
        return Project(
            id: "proj_\(UUID().uuidString.prefix(8).lowercased())",
            name: name,
            description: "",
            type: type,
            level: level,
            phase: .discovery,
            projectURL: nil,
            createdAt: now,
            updatedAt: now
        )
    }

    /// Creates a project from a BMAD config
    static func fromBMAD(name: String, type: String, level: Int, url: URL) -> Project {
        let now = Date()
        let projectType = ProjectType(rawValue: type) ?? .macApp
        return Project(
            id: "proj_\(UUID().uuidString.prefix(8).lowercased())",
            name: name,
            description: "",
            type: projectType,
            level: level,
            phase: .stories, // BMAD projects are in implementation
            projectURL: url,
            createdAt: now,
            updatedAt: now
        )
    }
}

/// Type of project being planned
enum ProjectType: String, Codable, CaseIterable, Hashable {
    case desktopApp = "desktop-app"
    case macApp = "mac-app"
    case iosApp = "ios-app"
    case webApp = "web-app"
    case api = "api"
    case cli = "cli"
    case library = "library"

    var displayName: String {
        switch self {
        case .desktopApp: return "Desktop App"
        case .macApp: return "Mac App"
        case .iosApp: return "iOS App"
        case .webApp: return "Web App"
        case .api: return "API"
        case .cli: return "CLI"
        case .library: return "Library"
        }
    }

    /// Initialize from BMAD config string, with fallback
    init(from bmadType: String) {
        self = ProjectType(rawValue: bmadType) ?? .desktopApp
    }
}

/// Current phase of the project lifecycle
enum ProjectPhase: String, Codable, CaseIterable, Hashable {
    case discovery
    case requirements
    case design
    case architecture
    case stories

    var displayName: String {
        switch self {
        case .discovery: return "Discovery"
        case .requirements: return "Requirements"
        case .design: return "Design"
        case .architecture: return "Architecture"
        case .stories: return "Stories"
        }
    }

    /// Progress percentage (0.0 to 1.0)
    var progress: Double {
        switch self {
        case .discovery: return 0.0
        case .requirements: return 0.25
        case .design: return 0.50
        case .architecture: return 0.75
        case .stories: return 1.0
        }
    }

    /// Index for phase tracking (1-5)
    var index: Int {
        switch self {
        case .discovery: return 1
        case .requirements: return 2
        case .design: return 3
        case .architecture: return 4
        case .stories: return 5
        }
    }
}
