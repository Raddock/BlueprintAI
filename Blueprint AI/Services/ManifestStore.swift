//
//  ManifestStore.swift
//  Blueprint AI
//
//  Read-only store for loading BMAD project files using bmad/config.yaml paths
//  This app is a viewer - it does NOT modify any project files
//

import Foundation
import Yams
import Observation

/// Read-only store for loading and viewing BMAD project data
/// Uses bmad/config.yaml to determine correct file paths
@Observable
final class ManifestStore {
    // MARK: - Properties

    /// Current project metadata
    var project: Project

    /// BMAD project configuration (from bmad/config.yaml)
    var bmadConfig: BMADConfig?

    /// BMAD workflow status (from bmm-workflow-status.yaml)
    var workflowStatus: WorkflowStatus?

    /// BMAD sprint status (from sprint-status.yaml)
    var sprintStatus: SprintStatus?

    /// All features in the project (from FEATURES.md)
    var features: [Feature]

    /// All stories in the project (from sprint-status.yaml)
    var stories: [Story]

    /// All research notes (loaded dynamically by ResearchView)
    var research: [ResearchNote]

    /// Design system configuration (loaded dynamically by DesignSystemView)
    var designSystem: DesignSystem

    /// UI state
    var uiState: UIState

    /// Source file paths
    var sources: SourcePaths

    // MARK: - State

    /// URL of the current project folder
    private(set) var projectURL: URL?

    /// Whether a project is currently loaded
    var hasProject: Bool { projectURL != nil }

    /// Loading error if any
    private(set) var lastError: Error?

    /// Timestamp of last data refresh
    private(set) var lastRefreshed: Date?

    /// Whether a refresh is in progress
    private(set) var isRefreshing: Bool = false

    // MARK: - Computed Properties (Workflow Phase)

    /// Current workflow phase number (1-4)
    var currentPhase: Int {
        workflowStatus?.currentPhaseNumber ?? 1
    }

    /// Current phase display name
    var currentPhaseName: String {
        switch currentPhase {
        case 1: return "Analysis"
        case 2: return "Planning"
        case 3: return "Solutioning"
        case 4: return "Implementation"
        default: return "Unknown"
        }
    }

    /// Whether sprint planning has been completed
    var hasSprintPlanning: Bool {
        sprintStatus != nil
    }

    /// Workflow completion percentage
    var workflowCompletionPercentage: Double {
        workflowStatus?.completionPercentage ?? 0
    }

    /// All completed workflow steps
    var completedWorkflowSteps: [WorkflowPhase] {
        workflowStatus?.phases.filter { $0.isComplete } ?? []
    }

    // MARK: - Initialization

    init() {
        // Initialize with empty/default values
        self.project = .new(name: "Untitled")
        self.features = []
        self.stories = []
        self.research = []
        self.designSystem = .default
        self.uiState = .default
        self.sources = .default
    }

    // MARK: - Load

    /// Loads a project from the given folder URL
    /// Reads from BMAD files using paths from bmad/config.yaml
    /// - Parameter url: URL to the project folder
    /// - Throws: Error if loading fails
    func load(from url: URL) throws {
        let reader = BMADFileReader.shared

        // Set project URL first
        self.projectURL = url
        let projectName = url.lastPathComponent

        // Load BMAD project data (config, workflow, sprint)
        let projectData = reader.loadProjectData(from: url)

        // Store BMAD data
        self.bmadConfig = projectData.config
        self.workflowStatus = projectData.workflowStatus
        self.sprintStatus = projectData.sprintStatus

        // Create project from config or defaults
        self.project = Project(
            id: "proj_\(projectName.lowercased().replacingOccurrences(of: " ", with: "_"))",
            name: projectData.config.projectName,
            description: "",
            type: ProjectType.from(bmadType: projectData.config.projectType),
            level: projectData.config.projectLevel,
            phase: ProjectPhase.from(workflowPhase: projectData.currentPhase),
            createdAt: Date(),
            updatedAt: Date()
        )

        // Load stories from sprint status if available
        if let sprintStatus = projectData.sprintStatus {
            self.stories = sprintStatus.allStories.map { ref in
                Story(
                    id: ref.id,
                    title: ref.title,
                    status: ref.status,
                    featureLink: nil,
                    epic: ref.epic,
                    points: ref.points ?? 1,
                    description: "",
                    sourceFile: nil,
                    sprint: nil
                )
            }
        } else {
            // No sprint status yet - project is in earlier phase
            self.stories = []
        }

        // Load features from FEATURES.md or PRD if available
        self.features = loadFeaturesFromBMAD(projectURL: url, config: projectData.config)

        // Research and design system are loaded dynamically by their views
        self.research = []
        self.designSystem = .default
        self.uiState = .default
        self.sources = .default

        self.lastError = nil
        self.lastRefreshed = Date()

        // Log project status
        print("[ManifestStore] Loaded project: \(projectData.config.projectName)")
        print("[ManifestStore] Phase: \(projectData.currentPhaseName) (\(projectData.currentPhase)/4)")
        print("[ManifestStore] Has sprint planning: \(projectData.hasSprintPlanning)")
        print("[ManifestStore] Stories: \(stories.count)")
        print("[ManifestStore] Features: \(features.count)")
    }

    /// Loads features from BMAD documents (FEATURES.md or PRD)
    private func loadFeaturesFromBMAD(projectURL: URL, config: BMADConfig) -> [Feature] {
        let parser = MarkdownParser.shared
        let docsURL = config.docsPath(relativeTo: projectURL)

        // Try FEATURES.md in root first
        let featuresPath = projectURL.appendingPathComponent("FEATURES.md")
        if FileManager.default.fileExists(atPath: featuresPath.path),
           let content = try? String(contentsOf: featuresPath, encoding: .utf8) {
            let parsed = parser.parseFeatures(from: content, sourceFile: featuresPath.path)
            return parser.convertToFeatures(parsed)
        }

        // Try FEATURES.md in docs folder
        let docsFeaturesPath = docsURL.appendingPathComponent("FEATURES.md")
        if FileManager.default.fileExists(atPath: docsFeaturesPath.path),
           let content = try? String(contentsOf: docsFeaturesPath, encoding: .utf8) {
            let parsed = parser.parseFeatures(from: content, sourceFile: docsFeaturesPath.path)
            return parser.convertToFeatures(parsed)
        }

        return []
    }

    // MARK: - Refresh

    /// Refreshes project data from disk
    /// Call this when files may have changed externally
    func refresh() {
        guard let url = projectURL else {
            print("[ManifestStore] No project to refresh")
            return
        }

        isRefreshing = true
        print("[ManifestStore] Refreshing project data...")

        do {
            try load(from: url)
            print("[ManifestStore] Refresh complete")
        } catch {
            print("[ManifestStore] Refresh failed: \(error)")
            lastError = error
        }

        isRefreshing = false
    }

    // MARK: - Project Management

    /// Resets to empty state (no project loaded)
    func resetToEmpty() {
        self.project = .new(name: "Untitled")
        self.bmadConfig = nil
        self.workflowStatus = nil
        self.sprintStatus = nil
        self.features = []
        self.stories = []
        self.research = []
        self.designSystem = .default
        self.uiState = .default
        self.sources = .default
    }

    /// Closes the current project
    func closeProject() {
        projectURL = nil
        resetToEmpty()
    }

    // MARK: - Lookup Methods (Read-Only)

    /// Finds a feature by ID
    func feature(byID id: String) -> Feature? {
        features.first { $0.id == id }
    }

    /// Finds a story by ID
    func story(byID id: String) -> Story? {
        stories.first { $0.id == id }
    }

    /// Stories filtered by status
    func stories(withStatus status: StoryStatus) -> [Story] {
        stories.filter { $0.status == status }
    }

    /// Get workflow phase by name
    func workflowPhase(named name: String) -> WorkflowPhase? {
        workflowStatus?.phase(named: name)
    }

    // MARK: - Computed Properties

    /// Total count of features
    var featureCount: Int { features.count }

    /// Count of features with mockups
    var mockupsCount: Int {
        features.reduce(0) { $0 + $1.mockups.count }
    }

    /// Count of features in draft status
    var needsReviewCount: Int {
        features.filter { $0.status == .draft }.count
    }

    /// Count of stories not yet started
    var storiesNotStartedCount: Int {
        stories.filter { $0.status == .notStarted }.count
    }

    /// Total story points
    var totalStoryPoints: Int {
        stories.reduce(0) { $0 + $1.points }
    }

    /// Completed story points
    var completedStoryPoints: Int {
        stories.filter { $0.status == .done }.reduce(0) { $0 + $1.points }
    }
}

// MARK: - ProjectType Extension

extension ProjectType {
    /// Creates ProjectType from BMAD project type string
    static func from(bmadType: String) -> ProjectType {
        switch bmadType.lowercased() {
        case "desktop-app", "macos-app", "mac-app":
            return .macApp
        case "ios-app", "mobile-app":
            return .iosApp
        case "web-app", "webapp":
            return .webApp
        case "api", "backend", "service":
            return .api
        case "cli", "command-line":
            return .cli
        case "library", "framework", "package":
            return .library
        default:
            return .macApp
        }
    }
}

// MARK: - ProjectPhase Extension

extension ProjectPhase {
    /// Creates ProjectPhase from BMAD workflow phase number
    static func from(workflowPhase: Int) -> ProjectPhase {
        switch workflowPhase {
        case 1: return .discovery
        case 2: return .requirements
        case 3: return .architecture
        case 4: return .stories  // Implementation phase maps to stories
        default: return .discovery
        }
    }
}

// MARK: - Errors

enum ManifestStoreError: LocalizedError {
    case noProjectLoaded
    case invalidManifest
    case fileNotFound(String)
    case notBMADProject

    var errorDescription: String? {
        switch self {
        case .noProjectLoaded:
            return "No project is currently loaded."
        case .invalidManifest:
            return "The manifest file is invalid or corrupted."
        case .fileNotFound(let path):
            return "File not found: \(path)"
        case .notBMADProject:
            return "This folder does not appear to be a BMAD project. No bmad/config.yaml found."
        }
    }
}
