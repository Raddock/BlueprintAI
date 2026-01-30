//
//  DesignSystemParser.swift
//  Blueprint AI
//
//  Service for parsing design tokens from UI_CONVENTIONS.md files
//

import Foundation

/// Service for parsing design system information from markdown files
final class DesignSystemParser {
    /// Shared instance
    static let shared = DesignSystemParser()

    private init() {}

    // MARK: - Parsed Result

    /// Result of parsing a design system document
    struct ParsedDesignSystem {
        var colors: [ParsedColor]
        var typography: [ParsedTypography]
        var spacing: [ParsedSpacing]
        var borderRadius: [ParsedBorderRadius]
        var shadows: [ParsedShadow]
        var icons: [ParsedIcon]
        var sourceFile: String

        var isEmpty: Bool {
            colors.isEmpty && typography.isEmpty && spacing.isEmpty && borderRadius.isEmpty
        }
    }

    struct ParsedColor: Identifiable {
        let id = UUID()
        let name: String
        let hex: String
        let usage: String
        let category: String // e.g., "Dark Theme", "Semantic Colors", "Light Tints"
    }

    struct ParsedTypography: Identifiable {
        let id = UUID()
        let style: String
        let size: Int
        let weight: String
        let usage: String
    }

    struct ParsedSpacing: Identifiable {
        let id = UUID()
        let token: String
        let value: Int
        let usage: String
    }

    struct ParsedBorderRadius: Identifiable {
        let id = UUID()
        let token: String
        let value: Int
        let usage: String
    }

    struct ParsedShadow: Identifiable {
        let id = UUID()
        let token: String
        let usage: String
    }

    struct ParsedIcon: Identifiable {
        let id = UUID()
        let context: String
        let symbol: String
    }

    // MARK: - Parsing

    /// Parses design system from UI_CONVENTIONS.md content
    /// - Parameters:
    ///   - content: The markdown content
    ///   - sourceFile: Path to the source file
    /// - Returns: Parsed design system data
    func parse(from content: String, sourceFile: String) -> ParsedDesignSystem {
        var colors: [ParsedColor] = []
        var typography: [ParsedTypography] = []
        var spacing: [ParsedSpacing] = []
        var borderRadius: [ParsedBorderRadius] = []
        var shadows: [ParsedShadow] = []
        var icons: [ParsedIcon] = []

        let lines = content.components(separatedBy: .newlines)
        var currentSection = ""
        var currentSubsection = ""
        var inTable = false
        var tableHeaders: [String] = []

        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)

            // Detect main sections (## heading)
            if trimmedLine.hasPrefix("## ") {
                currentSection = String(trimmedLine.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                currentSubsection = ""
                inTable = false
                tableHeaders = []
                continue
            }

            // Detect subsections (### heading)
            if trimmedLine.hasPrefix("### ") {
                currentSubsection = String(trimmedLine.dropFirst(4)).trimmingCharacters(in: .whitespaces)
                inTable = false
                tableHeaders = []
                continue
            }

            // Detect table header row
            if trimmedLine.hasPrefix("|") && trimmedLine.contains("---") {
                inTable = true
                continue
            }

            // Parse table header
            if trimmedLine.hasPrefix("|") && !inTable && tableHeaders.isEmpty {
                tableHeaders = parseTableRow(trimmedLine)
                continue
            }

            // Parse table data row
            if trimmedLine.hasPrefix("|") && inTable {
                let values = parseTableRow(trimmedLine)
                guard values.count >= 2 else { continue }

                // Determine what type of data based on section
                switch currentSection.lowercased() {
                case let s where s.contains("color"):
                    if let color = parseColorRow(values: values, category: currentSubsection) {
                        colors.append(color)
                    }
                case let s where s.contains("typography"):
                    if let typo = parseTypographyRow(values: values) {
                        typography.append(typo)
                    }
                case let s where s.contains("spacing"):
                    if let sp = parseSpacingRow(values: values) {
                        spacing.append(sp)
                    }
                case let s where s.contains("border radius"):
                    if let br = parseBorderRadiusRow(values: values) {
                        borderRadius.append(br)
                    }
                case let s where s.contains("shadow"):
                    if let sh = parseShadowRow(values: values) {
                        shadows.append(sh)
                    }
                case let s where s.contains("icon"):
                    if let ic = parseIconRow(values: values) {
                        icons.append(ic)
                    }
                default:
                    break
                }
            }
        }

        return ParsedDesignSystem(
            colors: colors,
            typography: typography,
            spacing: spacing,
            borderRadius: borderRadius,
            shadows: shadows,
            icons: icons,
            sourceFile: sourceFile
        )
    }

    // MARK: - Table Parsing Helpers

    private func parseTableRow(_ line: String) -> [String] {
        let cells = line.split(separator: "|", omittingEmptySubsequences: false)
        return cells.compactMap { cell in
            let trimmed = cell.trimmingCharacters(in: .whitespaces)
            return trimmed.isEmpty ? nil : trimmed
        }
    }

    private func parseColorRow(values: [String], category: String) -> ParsedColor? {
        guard values.count >= 2 else { return nil }

        let name = values[0]
        var hex = values[1]
        let usage = values.count > 2 ? values[2] : ""

        // Extract hex from backticks if present
        if hex.contains("`") {
            hex = hex.replacingOccurrences(of: "`", with: "")
        }

        // Validate hex format
        guard hex.hasPrefix("#") else { return nil }

        return ParsedColor(
            name: name,
            hex: hex,
            usage: usage,
            category: category.isEmpty ? "Colors" : category
        )
    }

    private func parseTypographyRow(values: [String]) -> ParsedTypography? {
        guard values.count >= 4 else { return nil }

        let style = values[0]
        var sizeStr = values[1]
        let weight = values[2]
        let usage = values[3]

        // Extract number from "24px" format
        sizeStr = sizeStr.replacingOccurrences(of: "px", with: "")
        guard let size = Int(sizeStr) else { return nil }

        return ParsedTypography(
            style: style,
            size: size,
            weight: weight,
            usage: usage
        )
    }

    private func parseSpacingRow(values: [String]) -> ParsedSpacing? {
        guard values.count >= 3 else { return nil }

        let token = values[0].replacingOccurrences(of: "`", with: "")
        var valueStr = values[1]
        let usage = values[2]

        // Extract number from "4px" format
        valueStr = valueStr.replacingOccurrences(of: "px", with: "")
        guard let value = Int(valueStr) else { return nil }

        return ParsedSpacing(
            token: token,
            value: value,
            usage: usage
        )
    }

    private func parseBorderRadiusRow(values: [String]) -> ParsedBorderRadius? {
        guard values.count >= 3 else { return nil }

        let token = values[0].replacingOccurrences(of: "`", with: "")
        var valueStr = values[1]
        let usage = values[2]

        // Extract number from "6px" format
        valueStr = valueStr.replacingOccurrences(of: "px", with: "")
        guard let value = Int(valueStr) else { return nil }

        return ParsedBorderRadius(
            token: token,
            value: value,
            usage: usage
        )
    }

    private func parseShadowRow(values: [String]) -> ParsedShadow? {
        guard values.count >= 2 else { return nil }

        let token = values[0].replacingOccurrences(of: "`", with: "")
        let usage = values[1]

        return ParsedShadow(
            token: token,
            usage: usage
        )
    }

    private func parseIconRow(values: [String]) -> ParsedIcon? {
        guard values.count >= 2 else { return nil }

        let context = values[0]
        let symbol = values[1].replacingOccurrences(of: "`", with: "")

        return ParsedIcon(
            context: context,
            symbol: symbol
        )
    }

    // MARK: - File Discovery

    /// Finds UI conventions file in a project
    /// - Parameter projectURL: Project root URL
    /// - Returns: URL to UI_CONVENTIONS.md if found
    func findUIConventionsFile(in projectURL: URL) -> URL? {
        let fileManager = FileManager.default

        // Check root first
        let rootPath = projectURL.appendingPathComponent("UI_CONVENTIONS.md")
        if fileManager.fileExists(atPath: rootPath.path) {
            return rootPath
        }

        // Check docs folder
        let docsPath = projectURL.appendingPathComponent("docs/UI_CONVENTIONS.md")
        if fileManager.fileExists(atPath: docsPath.path) {
            return docsPath
        }

        // Check for alternative names
        let alternativeNames = ["ui-conventions.md", "design-system.md", "DESIGN_SYSTEM.md"]
        for name in alternativeNames {
            let path = projectURL.appendingPathComponent(name)
            if fileManager.fileExists(atPath: path.path) {
                return path
            }
            let docsVariant = projectURL.appendingPathComponent("docs/\(name)")
            if fileManager.fileExists(atPath: docsVariant.path) {
                return docsVariant
            }
        }

        return nil
    }

    /// Loads and parses design system from a project
    /// - Parameter projectURL: Project root URL
    /// - Returns: Parsed design system or nil if not found
    func loadDesignSystem(from projectURL: URL) -> ParsedDesignSystem? {
        guard let fileURL = findUIConventionsFile(in: projectURL) else {
            return nil
        }

        guard let content = try? String(contentsOf: fileURL, encoding: .utf8) else {
            return nil
        }

        return parse(from: content, sourceFile: fileURL.path)
    }

    // MARK: - Conversion to Model

    /// Converts parsed design system to DesignSystem model
    func convertToDesignSystem(_ parsed: ParsedDesignSystem) -> DesignSystem {
        DesignSystem(
            colors: parsed.colors.map { color in
                DesignColor(
                    name: color.name,
                    hex: color.hex,
                    usage: color.usage.isEmpty ? nil : color.usage
                )
            },
            typography: parsed.typography.map { typo in
                TypographyStyle(
                    name: typo.style,
                    size: typo.size,
                    weight: typo.weight.lowercased(),
                    usage: typo.usage.isEmpty ? nil : typo.usage
                )
            },
            spacing: SpacingSystem(
                baseUnit: 4,
                scale: parsed.spacing.map { $0.value }
            ),
            borderRadius: BorderRadiusSystem(
                small: parsed.borderRadius.first { $0.token.contains("sm") }?.value ?? 6,
                medium: parsed.borderRadius.first { $0.token.contains("md") }?.value ?? 10,
                large: parsed.borderRadius.first { $0.token.contains("lg") }?.value ?? 14
            ),
            components: nil
        )
    }
}
