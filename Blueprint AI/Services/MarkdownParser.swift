//
//  MarkdownParser.swift
//  Blueprint AI
//
//  Service for scanning and parsing markdown files
//

import Foundation

/// Service for parsing markdown files into structured data
final class MarkdownParser {
    /// Shared instance
    static let shared = MarkdownParser()

    private init() {}

    // MARK: - Known File Types

    /// Known markdown files to scan for
    enum KnownFile: String, CaseIterable {
        case claude = "CLAUDE.md"
        case features = "FEATURES.md"
        case uiConventions = "UI_CONVENTIONS.md"
        case architecture = "ARCHITECTURE.md"
        case stories = "STORIES.md"

        var description: String {
            switch self {
            case .claude: return "Project instructions for Claude Code"
            case .features: return "Feature definitions"
            case .uiConventions: return "UI design system"
            case .architecture: return "Technical architecture"
            case .stories: return "Implementation stories"
            }
        }
    }

    // MARK: - Scan Results

    /// Result of scanning a project folder
    struct ScanResult {
        var foundFiles: [FoundFile]
        var storyFiles: [FoundFile]
        var researchFiles: [FoundFile]
        var projectPath: URL

        var totalFiles: Int {
            foundFiles.count + storyFiles.count + researchFiles.count
        }
    }

    /// A found markdown file
    struct FoundFile: Identifiable {
        let id = UUID()
        let name: String
        let path: URL
        let type: FileType
        var isSelected: Bool = true

        enum FileType {
            case known(KnownFile)
            case story
            case research
        }
    }

    // MARK: - Scanning

    /// Scans a project folder for markdown files
    /// - Parameter projectPath: The root project folder
    /// - Returns: Scan results with found files
    func scan(projectPath: URL) -> ScanResult {
        var foundFiles: [FoundFile] = []
        var storyFiles: [FoundFile] = []
        var researchFiles: [FoundFile] = []

        let fileManager = FileManager.default

        // Scan for known files in root
        for knownFile in KnownFile.allCases {
            let filePath = projectPath.appendingPathComponent(knownFile.rawValue)
            if fileManager.fileExists(atPath: filePath.path) {
                foundFiles.append(FoundFile(
                    name: knownFile.rawValue,
                    path: filePath,
                    type: .known(knownFile)
                ))
            }
        }

        // Scan docs/stories/ for story files
        let storiesPath = projectPath.appendingPathComponent("docs/stories")
        if let storyContents = try? fileManager.contentsOfDirectory(at: storiesPath, includingPropertiesForKeys: nil) {
            for file in storyContents where file.pathExtension == "md" {
                storyFiles.append(FoundFile(
                    name: file.lastPathComponent,
                    path: file,
                    type: .story
                ))
            }
        }

        // Scan research/ folder
        let researchPath = projectPath.appendingPathComponent("research")
        if let researchContents = try? fileManager.contentsOfDirectory(at: researchPath, includingPropertiesForKeys: nil) {
            for file in researchContents where file.pathExtension == "md" {
                researchFiles.append(FoundFile(
                    name: file.lastPathComponent,
                    path: file,
                    type: .research
                ))
            }
        }

        return ScanResult(
            foundFiles: foundFiles,
            storyFiles: storyFiles,
            researchFiles: researchFiles,
            projectPath: projectPath
        )
    }

    // MARK: - Feature Parsing

    /// Parsed feature from markdown
    struct ParsedFeature {
        var title: String
        var status: String?
        var userStory: String?
        var criteria: [(text: String, done: Bool)]
        var sourceLine: Int
        var sourceFile: String
    }

    /// Parses features from FEATURES.md content
    /// - Parameters:
    ///   - content: The markdown content
    ///   - sourceFile: Path to the source file
    /// - Returns: Array of parsed features
    func parseFeatures(from content: String, sourceFile: String) -> [ParsedFeature] {
        var features: [ParsedFeature] = []
        let lines = content.components(separatedBy: .newlines)

        var currentFeature: ParsedFeature?
        var inCriteriaSection = false

        for (index, line) in lines.enumerated() {
            let lineNumber = index + 1
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)

            // Detect feature header: ## Feature: Title or ## Title
            if trimmedLine.hasPrefix("## ") {
                // Save previous feature
                if let feature = currentFeature {
                    features.append(feature)
                }

                var title = String(trimmedLine.dropFirst(3))
                if title.lowercased().hasPrefix("feature:") {
                    title = String(title.dropFirst(8)).trimmingCharacters(in: .whitespaces)
                }

                currentFeature = ParsedFeature(
                    title: title,
                    status: nil,
                    userStory: nil,
                    criteria: [],
                    sourceLine: lineNumber,
                    sourceFile: sourceFile
                )
                inCriteriaSection = false
            }
            // Detect status line
            else if trimmedLine.lowercased().hasPrefix("status:") {
                if currentFeature != nil {
                    let status = String(trimmedLine.dropFirst(7)).trimmingCharacters(in: .whitespaces)
                    currentFeature?.status = status
                }
            }
            // Detect user story (quoted or > block)
            else if trimmedLine.hasPrefix(">") || (trimmedLine.hasPrefix("\"") && trimmedLine.hasSuffix("\"")) {
                if currentFeature != nil {
                    var story = trimmedLine
                    if story.hasPrefix(">") {
                        story = String(story.dropFirst()).trimmingCharacters(in: .whitespaces)
                    }
                    if story.hasPrefix("\"") && story.hasSuffix("\"") {
                        story = String(story.dropFirst().dropLast())
                    }
                    if currentFeature?.userStory == nil {
                        currentFeature?.userStory = story
                    } else {
                        currentFeature?.userStory? += " " + story
                    }
                }
            }
            // Detect acceptance criteria section
            else if trimmedLine.lowercased().contains("acceptance criteria") {
                inCriteriaSection = true
            }
            // Detect criteria items
            else if trimmedLine.hasPrefix("- [") && currentFeature != nil {
                let done = trimmedLine.hasPrefix("- [x]") || trimmedLine.hasPrefix("- [X]")
                var text = trimmedLine
                if let range = text.range(of: "] ") {
                    text = String(text[range.upperBound...])
                }
                currentFeature?.criteria.append((text: text, done: done))
            }
        }

        // Don't forget the last feature
        if let feature = currentFeature {
            features.append(feature)
        }

        return features
    }

    // MARK: - Story Parsing

    /// Parsed story from markdown
    struct ParsedStory {
        var id: String
        var title: String
        var featureLink: String?
        var description: String?
        var points: Int?
        var criteria: [(text: String, done: Bool)]
        var sourceFile: String
    }

    /// Parses a story from markdown content
    /// - Parameters:
    ///   - content: The markdown content
    ///   - sourceFile: Path to the source file
    /// - Returns: Parsed story or nil if invalid
    func parseStory(from content: String, sourceFile: String) -> ParsedStory? {
        let lines = content.components(separatedBy: .newlines)

        var id: String?
        var title: String?
        var featureLink: String?
        var description: String?
        var points: Int?
        var criteria: [(text: String, done: Bool)] = []

        var currentSection: String?
        var descriptionLines: [String] = []

        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)

            // Parse header: # STORY-XXX: Title or # S-XXX: Title
            if trimmedLine.hasPrefix("# ") {
                let headerContent = String(trimmedLine.dropFirst(2))
                if let colonRange = headerContent.range(of: ":") {
                    id = String(headerContent[..<colonRange.lowerBound]).trimmingCharacters(in: .whitespaces)
                    title = String(headerContent[colonRange.upperBound...]).trimmingCharacters(in: .whitespaces)
                } else {
                    title = headerContent
                }
            }
            // Detect sections
            else if trimmedLine.hasPrefix("## ") {
                // Save description if we were in description section
                if currentSection?.lowercased() == "description" && !descriptionLines.isEmpty {
                    description = descriptionLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                }
                descriptionLines = []

                currentSection = String(trimmedLine.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            }
            // Parse feature link
            else if currentSection?.lowercased() == "feature" {
                if !trimmedLine.isEmpty {
                    featureLink = trimmedLine
                }
            }
            // Parse points
            else if currentSection?.lowercased() == "points" {
                if let p = Int(trimmedLine.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) {
                    points = p
                }
            }
            // Collect description
            else if currentSection?.lowercased() == "description" {
                descriptionLines.append(line)
            }
            // Parse acceptance criteria
            else if currentSection?.lowercased().contains("acceptance") ?? false {
                if trimmedLine.hasPrefix("- [") {
                    let done = trimmedLine.hasPrefix("- [x]") || trimmedLine.hasPrefix("- [X]")
                    var text = trimmedLine
                    if let range = text.range(of: "] ") {
                        text = String(text[range.upperBound...])
                    }
                    criteria.append((text: text, done: done))
                }
            }
        }

        // Final description save
        if currentSection?.lowercased() == "description" && description == nil && !descriptionLines.isEmpty {
            description = descriptionLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        }

        guard let storyTitle = title else { return nil }

        return ParsedStory(
            id: id ?? "story_\(UUID().uuidString.prefix(8))",
            title: storyTitle,
            featureLink: featureLink,
            description: description,
            points: points,
            criteria: criteria,
            sourceFile: sourceFile
        )
    }

    // MARK: - Conversion to Models

    /// Converts parsed features to Feature models
    func convertToFeatures(_ parsed: [ParsedFeature]) -> [Feature] {
        return parsed.enumerated().map { index, pf in
            let status: FeatureStatus
            switch pf.status?.lowercased() {
            case "draft": status = .draft
            case "design": status = .design
            case "ready": status = .ready
            default: status = .draft
            }

            return Feature(
                id: "feat_\(String(format: "%03d", index + 1))",
                title: pf.title,
                status: status,
                userStory: pf.userStory ?? "",
                sourceFile: pf.sourceFile,
                sourceLine: pf.sourceLine,
                acceptanceCriteria: pf.criteria.enumerated().map { ci, c in
                    AcceptanceCriterion(
                        id: "ac_\(String(format: "%03d", index + 1))_\(String(format: "%02d", ci + 1))",
                        text: c.text,
                        done: c.done
                    )
                },
                mockups: [],
                researchLinks: [],
                storyLinks: []
            )
        }
    }

    /// Converts parsed stories to Story models
    func convertToStories(_ parsed: [ParsedStory]) -> [Story] {
        return parsed.map { ps in
            Story(
                id: ps.id,
                title: ps.title,
                status: .notStarted,
                featureLink: ps.featureLink,
                points: ps.points ?? 3,
                description: ps.description ?? "",
                sourceFile: ps.sourceFile,
                sprint: nil,
                dependencies: nil,
                prdReference: nil,
                acceptanceCriteria: ps.criteria.isEmpty ? nil : ps.criteria.map { $0.text },
                architectureContext: nil,
                implementationNotes: nil,
                reasoning: nil,
                testingCriteria: nil,
                filesToModify: nil,
                filesToCreate: nil
            )
        }
    }
}
