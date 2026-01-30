//
//  BMADFileReader.swift
//  Blueprint AI
//
//  Service for reading BMAD workflow documents
//

import Foundation
import Yams

/// Service for reading BMAD workflow documents from a project folder
final class BMADFileReader {
    // MARK: - Singleton

    static let shared = BMADFileReader()

    private init() {}

    // MARK: - Config-Based Loading (Preferred)

    /// Reads the BMAD config file (bmad/config.yaml)
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: BMADConfig if found and valid, otherwise default config
    func readConfig(from projectURL: URL) -> BMADConfig {
        let configURL = projectURL
            .appendingPathComponent("bmad")
            .appendingPathComponent("config.yaml")

        guard FileManager.default.fileExists(atPath: configURL.path) else {
            print("[BMADFileReader] No bmad/config.yaml found, using defaults")
            return .default
        }

        do {
            let yamlString = try String(contentsOf: configURL, encoding: .utf8)
            let decoder = YAMLDecoder()
            return try decoder.decode(BMADConfig.self, from: yamlString)
        } catch {
            print("[BMADFileReader] Failed to read config: \(error)")
            return .default
        }
    }

    /// Loads all BMAD project data using config-based paths
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: BMADProjectData containing config, workflow status, and sprint status
    func loadProjectData(from projectURL: URL) -> BMADProjectData {
        let config = readConfig(from: projectURL)

        // Read workflow status using config path
        let workflowStatus = readWorkflowStatus(from: projectURL, config: config)

        // Read sprint status using config path
        let sprintStatus = readSprintStatus(from: projectURL, config: config)

        return BMADProjectData(
            config: config,
            workflowStatus: workflowStatus,
            sprintStatus: sprintStatus
        )
    }

    /// Reads the BMAD workflow status file using config-based path
    /// - Parameters:
    ///   - projectURL: URL to the project folder
    ///   - config: BMAD config with path settings
    /// - Returns: WorkflowStatus if found and valid
    func readWorkflowStatus(from projectURL: URL, config: BMADConfig) -> WorkflowStatus? {
        let statusURL = config.workflowStatusPath(relativeTo: projectURL)

        guard FileManager.default.fileExists(atPath: statusURL.path) else {
            print("[BMADFileReader] Workflow status not found at: \(statusURL.path)")
            return nil
        }

        do {
            let yamlString = try String(contentsOf: statusURL, encoding: .utf8)
            let decoder = YAMLDecoder()
            return try decoder.decode(WorkflowStatus.self, from: yamlString)
        } catch {
            print("[BMADFileReader] Failed to read workflow status: \(error)")
            return nil
        }
    }

    /// Reads the sprint status file using config-based path
    /// - Parameters:
    ///   - projectURL: URL to the project folder
    ///   - config: BMAD config with path settings
    /// - Returns: SprintStatus if found and valid
    func readSprintStatus(from projectURL: URL, config: BMADConfig) -> SprintStatus? {
        let statusURL = config.sprintStatusPath(relativeTo: projectURL)

        guard FileManager.default.fileExists(atPath: statusURL.path) else {
            print("[BMADFileReader] Sprint status not found at: \(statusURL.path)")
            return nil
        }

        do {
            let yamlString = try String(contentsOf: statusURL, encoding: .utf8)
            let decoder = YAMLDecoder()
            return try decoder.decode(SprintStatus.self, from: yamlString)
        } catch {
            print("[BMADFileReader] Failed to read sprint status: \(error)")
            return nil
        }
    }

    // MARK: - Legacy Methods (Fallback with hardcoded paths)

    /// Reads the BMAD workflow status file (legacy - uses hardcoded path)
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: WorkflowStatus if found and valid
    func readWorkflowStatus(from projectURL: URL) -> WorkflowStatus? {
        let config = readConfig(from: projectURL)
        return readWorkflowStatus(from: projectURL, config: config)
    }

    /// Reads the sprint status file (legacy - uses hardcoded path)
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: SprintStatus if found and valid
    func readSprintStatus(from projectURL: URL) -> SprintStatus? {
        let config = readConfig(from: projectURL)
        return readSprintStatus(from: projectURL, config: config)
    }

    // MARK: - BMAD Project Detection

    /// Checks if a folder is a valid BMAD project
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: True if bmad/config.yaml exists or BMAD documents are found
    func isBMADProject(at projectURL: URL) -> Bool {
        // Primary check: bmad/config.yaml exists
        let configURL = projectURL
            .appendingPathComponent("bmad")
            .appendingPathComponent("config.yaml")
        if FileManager.default.fileExists(atPath: configURL.path) {
            return true
        }

        // Fallback: check for BMAD documents
        return hasBMADDocuments(at: projectURL)
    }

    /// Lists all BMAD documents in the docs folder
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: Array of BMADDocument metadata
    func listDocuments(from projectURL: URL) -> [BMADDocument] {
        let docsURL = projectURL.appendingPathComponent("docs")

        guard FileManager.default.fileExists(atPath: docsURL.path) else {
            return []
        }

        do {
            let contents = try FileManager.default.contentsOfDirectory(
                at: docsURL,
                includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey],
                options: [.skipsHiddenFiles]
            )

            return contents.compactMap { url -> BMADDocument? in
                guard url.pathExtension == "md" else { return nil }
                return BMADDocument(from: url)
            }
            .sorted { $0.modifiedAt > $1.modifiedAt }
        } catch {
            print("[BMADFileReader] Failed to list documents: \(error)")
            return []
        }
    }

    /// Reads the content of a markdown document
    /// - Parameter url: URL to the markdown file
    /// - Returns: String content if readable
    func readDocument(at url: URL) -> String? {
        do {
            return try String(contentsOf: url, encoding: .utf8)
        } catch {
            print("[BMADFileReader] Failed to read document: \(error)")
            return nil
        }
    }

    /// Lists all story files in the stories folder
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: Array of story file URLs
    func listStoryFiles(from projectURL: URL) -> [URL] {
        let storiesURL = projectURL
            .appendingPathComponent("docs")
            .appendingPathComponent("stories")

        guard FileManager.default.fileExists(atPath: storiesURL.path) else {
            return []
        }

        do {
            let contents = try FileManager.default.contentsOfDirectory(
                at: storiesURL,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            )

            return contents
                .filter { $0.pathExtension == "md" }
                .sorted { $0.lastPathComponent < $1.lastPathComponent }
        } catch {
            print("[BMADFileReader] Failed to list story files: \(error)")
            return []
        }
    }

    /// Lists all mockup images in the mockups folder
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: Array of MockupFile metadata
    func listMockups(from projectURL: URL) -> [MockupFile] {
        let mockupsURL = projectURL.appendingPathComponent("mockups")

        guard FileManager.default.fileExists(atPath: mockupsURL.path) else {
            return []
        }

        do {
            let contents = try FileManager.default.contentsOfDirectory(
                at: mockupsURL,
                includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey],
                options: [.skipsHiddenFiles]
            )

            let supportedExtensions = MockupType.supportedExtensions

            return contents.compactMap { url -> MockupFile? in
                guard supportedExtensions.contains(url.pathExtension.lowercased()) else {
                    return nil
                }
                return MockupFile(url: url)
            }
            .sorted { ($0.modifiedDate ?? .distantPast) > ($1.modifiedDate ?? .distantPast) }
        } catch {
            print("[BMADFileReader] Failed to list mockups: \(error)")
            return []
        }
    }

    /// Lists all research files in the docs/research folder and research-related BMAD docs
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: Array of ResearchFile metadata
    func listResearchFiles(from projectURL: URL) -> [ResearchFile] {
        var files: [ResearchFile] = []
        let fileManager = FileManager.default

        // 1. Scan docs/research/ folder for .md files
        let researchURL = projectURL
            .appendingPathComponent("docs")
            .appendingPathComponent("research")

        if fileManager.fileExists(atPath: researchURL.path) {
            do {
                let contents = try fileManager.contentsOfDirectory(
                    at: researchURL,
                    includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey],
                    options: [.skipsHiddenFiles]
                )

                for url in contents where url.pathExtension == "md" {
                    if let file = ResearchFile(from: url, type: .researchNote) {
                        files.append(file)
                    }
                }
            } catch {
                print("[BMADFileReader] Failed to list research folder: \(error)")
            }
        }

        // 2. Also include product-brief and PRD files as research sources
        let docsURL = projectURL.appendingPathComponent("docs")
        if fileManager.fileExists(atPath: docsURL.path) {
            do {
                let contents = try fileManager.contentsOfDirectory(
                    at: docsURL,
                    includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey],
                    options: [.skipsHiddenFiles]
                )

                for url in contents where url.pathExtension == "md" {
                    let filename = url.lastPathComponent.lowercased()

                    if filename.contains("product-brief") {
                        if let file = ResearchFile(from: url, type: .productBrief) {
                            files.append(file)
                        }
                    } else if filename.contains("prd") {
                        if let file = ResearchFile(from: url, type: .prd) {
                            files.append(file)
                        }
                    }
                }
            } catch {
                print("[BMADFileReader] Failed to list docs for research: \(error)")
            }
        }

        return files.sorted { $0.modifiedAt > $1.modifiedAt }
    }

    /// Checks if a project folder has BMAD documents
    /// - Parameter projectURL: URL to the project folder
    /// - Returns: True if any BMAD documents are found
    func hasBMADDocuments(at projectURL: URL) -> Bool {
        // Check for workflow status
        let workflowStatusURL = projectURL
            .appendingPathComponent("docs")
            .appendingPathComponent("bmm-workflow-status.yaml")
        if FileManager.default.fileExists(atPath: workflowStatusURL.path) {
            return true
        }

        // Check for sprint status
        let sprintStatusURL = projectURL
            .appendingPathComponent("docs")
            .appendingPathComponent("sprint-status.yaml")
        if FileManager.default.fileExists(atPath: sprintStatusURL.path) {
            return true
        }

        // Check for any docs
        let docsURL = projectURL.appendingPathComponent("docs")
        if let contents = try? FileManager.default.contentsOfDirectory(atPath: docsURL.path) {
            return contents.contains { $0.hasSuffix(".md") }
        }

        return false
    }
}

// MARK: - Supporting Types

/// Metadata for a BMAD document
struct BMADDocument: Identifiable, Hashable {
    let id: String
    let url: URL
    let filename: String
    let documentType: BMADDocumentType
    let modifiedAt: Date
    let fileSize: Int

    init?(from url: URL) {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let modDate = attributes[.modificationDate] as? Date,
              let size = attributes[.size] as? Int else {
            return nil
        }

        self.id = url.path
        self.url = url
        self.filename = url.lastPathComponent
        self.documentType = BMADDocumentType.from(filename: url.lastPathComponent)
        self.modifiedAt = modDate
        self.fileSize = size
    }
}

/// Types of BMAD documents
enum BMADDocumentType: String, CaseIterable {
    case productBrief = "product-brief"
    case prd = "prd"
    case techSpec = "tech-spec"
    case architecture = "architecture"
    case sprintPlan = "sprint-plan"
    case story = "story"
    case other = "other"

    var displayName: String {
        switch self {
        case .productBrief: return "Product Brief"
        case .prd: return "PRD"
        case .techSpec: return "Tech Spec"
        case .architecture: return "Architecture"
        case .sprintPlan: return "Sprint Plan"
        case .story: return "Story"
        case .other: return "Document"
        }
    }

    var icon: String {
        switch self {
        case .productBrief: return "doc.text.fill"
        case .prd: return "list.bullet.clipboard.fill"
        case .techSpec: return "cpu.fill"
        case .architecture: return "building.columns.fill"
        case .sprintPlan: return "calendar.badge.clock"
        case .story: return "rectangle.stack.fill"
        case .other: return "doc.fill"
        }
    }

    static func from(filename: String) -> BMADDocumentType {
        let lowercased = filename.lowercased()

        if lowercased.contains("product-brief") { return .productBrief }
        if lowercased.contains("prd") { return .prd }
        if lowercased.contains("tech-spec") { return .techSpec }
        if lowercased.contains("architecture") { return .architecture }
        if lowercased.contains("sprint-plan") { return .sprintPlan }
        if lowercased.hasPrefix("story-") { return .story }

        return .other
    }
}

/// Types of research files
enum ResearchFileType: String {
    case researchNote = "research"
    case productBrief = "product-brief"
    case prd = "prd"

    var displayName: String {
        switch self {
        case .researchNote: return "Research Note"
        case .productBrief: return "Product Brief"
        case .prd: return "PRD"
        }
    }

    var icon: String {
        switch self {
        case .researchNote: return "doc.text.magnifyingglass"
        case .productBrief: return "doc.text.fill"
        case .prd: return "list.bullet.clipboard.fill"
        }
    }
}

/// Metadata for a research file
struct ResearchFile: Identifiable, Hashable {
    let id: String
    let url: URL
    let filename: String
    let title: String
    let type: ResearchFileType
    let modifiedAt: Date
    let fileSize: Int

    init?(from url: URL, type: ResearchFileType) {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let modDate = attributes[.modificationDate] as? Date,
              let size = attributes[.size] as? Int else {
            return nil
        }

        self.id = url.path
        self.url = url
        self.filename = url.lastPathComponent

        // Extract title from filename (remove extension, replace dashes/underscores)
        let baseName = url.deletingPathExtension().lastPathComponent
        self.title = baseName
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "_", with: " ")
            .capitalized

        self.type = type
        self.modifiedAt = modDate
        self.fileSize = size
    }

    /// Reads the content of the file
    func readContent() -> String? {
        try? String(contentsOf: url, encoding: .utf8)
    }

    /// Extracts an excerpt from the file content
    func readExcerpt(maxLength: Int = 200) -> String {
        guard let content = readContent() else { return "" }

        // Skip YAML frontmatter if present
        var text = content
        if text.hasPrefix("---") {
            if let endRange = text.range(of: "---", range: text.index(text.startIndex, offsetBy: 3)..<text.endIndex) {
                text = String(text[endRange.upperBound...])
            }
        }

        // Skip leading whitespace and # headers
        let lines = text.components(separatedBy: .newlines)
        var excerptLines: [String] = []
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
            excerptLines.append(trimmed)
            if excerptLines.joined(separator: " ").count > maxLength { break }
        }

        let excerpt = excerptLines.joined(separator: " ")
        if excerpt.count > maxLength {
            return String(excerpt.prefix(maxLength)) + "..."
        }
        return excerpt
    }
}
