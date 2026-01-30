//
//  ArchitectureView.swift
//  Blueprint AI
//
//  View for displaying architecture documents
//

import SwiftUI

struct ArchitectureView: View {
    @Environment(ManifestStore.self) private var store
    @State private var architectureContent: String = ""
    @State private var isLoading = true
    @State private var sections: [ArchitectureSection] = []

    var body: some View {
        Group {
            if !store.hasProject {
                noProjectState
            } else if isLoading {
                loadingState
            } else if sections.isEmpty {
                noArchitectureState
            } else {
                architectureContent(sections)
            }
        }
        .background(Theme.contentBackground)
        .task {
            await loadArchitecture()
        }
        .onChange(of: store.projectURL) { _, _ in
            Task {
                await loadArchitecture()
            }
        }
    }

    // MARK: - States

    private var noProjectState: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))

            Text("No Project Open")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            Text("Open a project to view its architecture document.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var loadingState: some View {
        VStack {
            ProgressView("Loading architecture...")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var noArchitectureState: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "cpu")
                .font(.system(size: 48))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))

            Text("No Architecture Document")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            VStack(spacing: Theme.spacingSM) {
                Text("This project doesn't have an architecture document yet.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)

                Text("Run /architecture in Claude Code to create one.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
            }
            .multilineTextAlignment(.center)

            // Show current workflow status
            if let workflowStatus = store.workflowStatus,
               let archPhase = workflowStatus.phase(named: "architecture") {
                HStack(spacing: Theme.spacingSM) {
                    Image(systemName: archPhase.isComplete ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(archPhase.isComplete ? Theme.success : Theme.textSecondary)
                    Text("Architecture: \(archPhase.isComplete ? "Complete" : "Not started")")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                .padding(Theme.spacingSM)
                .background(Theme.surface)
                .cornerRadius(Theme.radiusSM)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Content

    @ViewBuilder
    private func architectureContent(_ sections: [ArchitectureSection]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacing2XL) {
                // Header
                header

                // Sections
                ForEach(sections) { section in
                    sectionView(section)
                }
            }
            .padding(Theme.spacing2XL)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.spacingXS) {
            Text("Architecture")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            if let workflowStatus = store.workflowStatus,
               let archPhase = workflowStatus.phase(named: "architecture"),
               archPhase.isComplete {
                HStack(spacing: Theme.spacingSM) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.success)
                    Text("Architecture complete")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)

                    if let path = archPhase.outputPath {
                        Text("•")
                            .foregroundStyle(Theme.textSecondary.opacity(0.5))
                        Text(path)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
    }

    private func sectionView(_ section: ArchitectureSection) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingMD) {
            // Section header
            HStack {
                Text(section.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Spacer()

                if section.isCollapsible {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            // Section content
            Text(section.content)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textPrimary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Code blocks if any
            if !section.codeBlocks.isEmpty {
                ForEach(section.codeBlocks, id: \.self) { code in
                    Text(code)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(Theme.spacingMD)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.borderLight)
                        .cornerRadius(Theme.radiusSM)
                        .textSelection(.enabled)
                }
            }
        }
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    // MARK: - Loading

    private func loadArchitecture() async {
        isLoading = true
        sections = []

        guard let projectURL = store.projectURL else {
            isLoading = false
            return
        }

        // Find architecture document
        let docsURL = projectURL.appendingPathComponent("docs")
        let fm = FileManager.default

        do {
            let files = try fm.contentsOfDirectory(at: docsURL, includingPropertiesForKeys: nil)
            let archFile = files.first { $0.lastPathComponent.hasPrefix("architecture-") && $0.pathExtension == "md" }

            if let archFile = archFile {
                let content = try String(contentsOf: archFile, encoding: .utf8)
                sections = parseArchitectureDocument(content)
            }
        } catch {
            print("[ArchitectureView] Error loading architecture: \(error)")
        }

        isLoading = false
    }

    private func parseArchitectureDocument(_ content: String) -> [ArchitectureSection] {
        var sections: [ArchitectureSection] = []
        var currentSection: ArchitectureSection?
        var currentContent: [String] = []
        var currentCodeBlocks: [String] = []
        var inCodeBlock = false
        var codeBlockContent: [String] = []

        let lines = content.components(separatedBy: .newlines)

        for line in lines {
            // Handle code blocks
            if line.hasPrefix("```") {
                if inCodeBlock {
                    // End of code block
                    currentCodeBlocks.append(codeBlockContent.joined(separator: "\n"))
                    codeBlockContent = []
                    inCodeBlock = false
                } else {
                    // Start of code block
                    inCodeBlock = true
                }
                continue
            }

            if inCodeBlock {
                codeBlockContent.append(line)
                continue
            }

            // Handle section headers (## level)
            if line.hasPrefix("## ") {
                // Save previous section
                if let section = currentSection {
                    var updatedSection = section
                    updatedSection.content = currentContent.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                    updatedSection.codeBlocks = currentCodeBlocks
                    if !updatedSection.content.isEmpty || !updatedSection.codeBlocks.isEmpty {
                        sections.append(updatedSection)
                    }
                }

                // Start new section
                let title = String(line.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                currentSection = ArchitectureSection(title: title, content: "", codeBlocks: [])
                currentContent = []
                currentCodeBlocks = []
            } else if currentSection != nil {
                // Skip H1 headers and horizontal rules
                if !line.hasPrefix("# ") && !line.hasPrefix("---") {
                    currentContent.append(line)
                }
            }
        }

        // Don't forget last section
        if let section = currentSection {
            var updatedSection = section
            updatedSection.content = currentContent.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            updatedSection.codeBlocks = currentCodeBlocks
            if !updatedSection.content.isEmpty || !updatedSection.codeBlocks.isEmpty {
                sections.append(updatedSection)
            }
        }

        return sections
    }
}

// MARK: - Supporting Types

struct ArchitectureSection: Identifiable {
    let id = UUID()
    var title: String
    var content: String
    var codeBlocks: [String]
    var isCollapsible: Bool = false
}

#Preview {
    ArchitectureView()
        .environment(ManifestStore())
        .frame(width: 800, height: 600)
}
