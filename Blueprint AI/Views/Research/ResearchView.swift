//
//  ResearchView.swift
//  Blueprint AI
//
//  Research notes list view - scans docs/research/ folder and BMAD docs
//

import SwiftUI

struct ResearchView: View {
    @Environment(ManifestStore.self) private var store
    @State private var researchFiles: [ResearchFile] = []
    @State private var isScanning = false
    @State private var selectedFile: ResearchFile?
    @State private var filterType: ResearchFileType?

    private let reader = BMADFileReader.shared

    var body: some View {
        Group {
            if !store.hasProject {
                noProjectState
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.spacing2XL) {
                        header
                        filterBar

                        if isScanning {
                            scanningState
                        } else if filteredFiles.isEmpty {
                            emptyState
                        } else {
                            filesList
                        }
                    }
                    .padding(Theme.spacing2XL)
                }
                .onAppear {
                    scanResearchFiles()
                }
            }
        }
        .background(Theme.contentBackground)
        .sheet(item: $selectedFile) { file in
            ResearchDetailView(file: file)
        }
    }

    // MARK: - Computed Properties

    private var filteredFiles: [ResearchFile] {
        if let type = filterType {
            return researchFiles.filter { $0.type == type }
        }
        return researchFiles
    }

    private var availableTypes: [ResearchFileType] {
        Array(Set(researchFiles.map { $0.type })).sorted { $0.displayName < $1.displayName }
    }

    // MARK: - No Project State

    private var noProjectState: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))

            Text("No Project Open")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            Text("Open a project to view research notes.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Scanning State

    private var scanningState: some View {
        VStack(spacing: Theme.spacingMD) {
            ProgressView()
            Text("Scanning for research files...")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.spacingXS) {
                Text("Research")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text("Notes and planning documents for your project")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            HStack(spacing: Theme.spacingMD) {
                Button {
                    scanResearchFiles()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                        .font(.system(size: 13))
                }
                .buttonStyle(.bordered)

                Button {
                    openResearchFolder()
                } label: {
                    Label("Open Folder", systemImage: "folder")
                        .font(.system(size: 13))
                }
                .buttonStyle(.bordered)
            }
        }
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        HStack(spacing: Theme.spacingSM) {
            Text("FILTER BY TYPE")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)

            Button {
                filterType = nil
            } label: {
                Text("All")
                    .font(.system(size: 11))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(filterType == nil ? Theme.primary : Theme.borderLight)
                    .foregroundStyle(filterType == nil ? .white : Theme.textSecondary)
                    .cornerRadius(Theme.radiusSM)
            }
            .buttonStyle(.plain)

            ForEach(availableTypes, id: \.self) { type in
                Button {
                    filterType = type
                } label: {
                    Text(type.displayName)
                        .font(.system(size: 11))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(filterType == type ? Theme.primary : Theme.borderLight)
                        .foregroundStyle(filterType == type ? .white : Theme.textSecondary)
                        .cornerRadius(Theme.radiusSM)
                }
                .buttonStyle(.plain)
            }

            Spacer()

            Text("\(filteredFiles.count) file(s)")
                .font(.system(size: 11))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    // MARK: - Files List

    private var filesList: some View {
        VStack(spacing: Theme.spacingMD) {
            ForEach(filteredFiles) { file in
                ResearchFileRow(file: file) {
                    selectedFile = file
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(Theme.textSecondary)

            Text("No research files found")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            Text("Add markdown files to docs/research/ folder,\nor create product briefs and PRDs with BMAD.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                createResearchFolder()
            } label: {
                Label("Create Research Folder", systemImage: "folder.badge.plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }

    // MARK: - Actions

    private func scanResearchFiles() {
        guard let projectURL = store.projectURL else { return }

        isScanning = true

        DispatchQueue.global(qos: .userInitiated).async {
            let files = reader.listResearchFiles(from: projectURL)

            DispatchQueue.main.async {
                self.researchFiles = files
                self.isScanning = false
            }
        }
    }

    private func openResearchFolder() {
        guard let projectURL = store.projectURL else { return }

        let researchURL = projectURL
            .appendingPathComponent("docs")
            .appendingPathComponent("research")

        if FileManager.default.fileExists(atPath: researchURL.path) {
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: researchURL.path)
        } else {
            // Fall back to docs folder
            let docsURL = projectURL.appendingPathComponent("docs")
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: docsURL.path)
        }
    }

    private func createResearchFolder() {
        guard let projectURL = store.projectURL else { return }

        let researchURL = projectURL
            .appendingPathComponent("docs")
            .appendingPathComponent("research")

        do {
            try FileManager.default.createDirectory(at: researchURL, withIntermediateDirectories: true)
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: researchURL.path)
        } catch {
            print("[ResearchView] Failed to create research folder: \(error)")
        }
    }
}

// MARK: - Research File Row

struct ResearchFileRow: View {
    let file: ResearchFile
    let onTap: () -> Void

    @State private var excerpt: String = ""

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Theme.spacingMD) {
                HStack {
                    VStack(alignment: .leading, spacing: Theme.spacingXS) {
                        Text(file.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)

                        Text(file.modifiedAt, style: .date)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }

                    Spacer()

                    // Type badge
                    HStack(spacing: Theme.spacingXS) {
                        Image(systemName: file.type.icon)
                            .font(.system(size: 10))
                        Text(file.type.displayName)
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(Theme.primary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.primaryLight)
                    .cornerRadius(Theme.radiusSM)
                }

                if !excerpt.isEmpty {
                    Text(excerpt)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(3)
                }

                // File path hint
                Text(file.filename)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(Theme.textSecondary.opacity(0.7))
            }
            .padding(Theme.spacingLG)
            .background(Theme.surface)
            .cornerRadius(Theme.radiusMD)
            .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
        .onAppear {
            // Load excerpt in background
            DispatchQueue.global(qos: .userInitiated).async {
                let text = file.readExcerpt()
                DispatchQueue.main.async {
                    excerpt = text
                }
            }
        }
    }
}

// MARK: - Research Detail View

struct ResearchDetailView: View {
    let file: ResearchFile
    @Environment(\.dismiss) private var dismiss
    @State private var content: String = ""
    @State private var isLoading = true
    @State private var showRawMarkdown = false
    @State private var parsedSections: [DocumentSection] = []

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: Theme.spacingXS) {
                    Text(file.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    HStack(spacing: Theme.spacingMD) {
                        HStack(spacing: Theme.spacingXS) {
                            Image(systemName: file.type.icon)
                            Text(file.type.displayName)
                        }
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.primary)

                        Text("Modified \(file.modifiedAt, style: .date)")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }

                Spacer()

                HStack(spacing: Theme.spacingMD) {
                    // View mode toggle
                    Picker("View", selection: $showRawMarkdown) {
                        Image(systemName: "doc.richtext").tag(false)
                        Image(systemName: "doc.text").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 80)
                    .help(showRawMarkdown ? "Raw Markdown" : "Formatted View")

                    Button {
                        NSWorkspace.shared.open(file.url)
                    } label: {
                        Label("Open in Editor", systemImage: "square.and.pencil")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.bordered)

                    Button("Done") {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(Theme.spacingLG)
            .background(Theme.surface)

            Divider()

            // Content
            if isLoading {
                VStack {
                    ProgressView()
                    Text("Loading...")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if showRawMarkdown {
                // Raw markdown view
                ScrollView {
                    Text(content)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(Theme.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Theme.spacingLG)
                        .textSelection(.enabled)
                }
            } else {
                // Formatted view
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.spacingLG) {
                        ForEach(parsedSections) { section in
                            documentSectionView(section)
                        }
                    }
                    .padding(Theme.spacingLG)
                }
            }
        }
        .frame(width: 800, height: 600)
        .background(Theme.contentBackground)
        .onAppear {
            loadContent()
        }
    }

    @ViewBuilder
    private func documentSectionView(_ section: DocumentSection) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingSM) {
            // Section header
            if !section.title.isEmpty {
                Text(section.title)
                    .font(.system(size: section.level == 1 ? 20 : (section.level == 2 ? 16 : 14), weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
            }

            // Section content
            if !section.content.isEmpty {
                Text(section.content)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textPrimary)
                    .textSelection(.enabled)
            }

            // Code blocks
            ForEach(section.codeBlocks.indices, id: \.self) { index in
                Text(section.codeBlocks[index])
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(Theme.spacingMD)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.borderLight)
                    .cornerRadius(Theme.radiusSM)
                    .textSelection(.enabled)
            }

            // List items
            ForEach(section.listItems.indices, id: \.self) { index in
                HStack(alignment: .top, spacing: Theme.spacingSM) {
                    Text("•")
                        .foregroundStyle(Theme.primary)
                    Text(section.listItems[index])
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func loadContent() {
        DispatchQueue.global(qos: .userInitiated).async {
            let text = file.readContent() ?? "Failed to load file content."
            let sections = parseMarkdownDocument(text)
            DispatchQueue.main.async {
                content = text
                parsedSections = sections
                isLoading = false
            }
        }
    }

    private func parseMarkdownDocument(_ text: String) -> [DocumentSection] {
        var sections: [DocumentSection] = []
        var currentSection = DocumentSection(title: "", content: "", level: 0)
        var contentLines: [String] = []
        var codeBlocks: [String] = []
        var listItems: [String] = []
        var inCodeBlock = false
        var codeBlockLines: [String] = []

        let lines = text.components(separatedBy: .newlines)

        for line in lines {
            // Handle code blocks
            if line.hasPrefix("```") {
                if inCodeBlock {
                    codeBlocks.append(codeBlockLines.joined(separator: "\n"))
                    codeBlockLines = []
                    inCodeBlock = false
                } else {
                    inCodeBlock = true
                }
                continue
            }

            if inCodeBlock {
                codeBlockLines.append(line)
                continue
            }

            // Handle headers
            if line.hasPrefix("# ") {
                // Save current section
                saveCurrentSection()
                currentSection = DocumentSection(title: String(line.dropFirst(2)), content: "", level: 1)
                contentLines = []
                codeBlocks = []
                listItems = []
            } else if line.hasPrefix("## ") {
                saveCurrentSection()
                currentSection = DocumentSection(title: String(line.dropFirst(3)), content: "", level: 2)
                contentLines = []
                codeBlocks = []
                listItems = []
            } else if line.hasPrefix("### ") {
                saveCurrentSection()
                currentSection = DocumentSection(title: String(line.dropFirst(4)), content: "", level: 3)
                contentLines = []
                codeBlocks = []
                listItems = []
            } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
                // List item
                listItems.append(String(line.dropFirst(2)))
            } else if !line.hasPrefix("---") {
                // Regular content
                contentLines.append(line)
            }
        }

        // Save last section
        saveCurrentSection()

        func saveCurrentSection() {
            var section = currentSection
            section.content = contentLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            section.codeBlocks = codeBlocks
            section.listItems = listItems
            if !section.title.isEmpty || !section.content.isEmpty || !section.codeBlocks.isEmpty || !section.listItems.isEmpty {
                sections.append(section)
            }
        }

        return sections
    }
}

// MARK: - Document Section

struct DocumentSection: Identifiable {
    let id = UUID()
    var title: String
    var content: String
    var level: Int
    var codeBlocks: [String] = []
    var listItems: [String] = []
}

#Preview {
    ResearchView()
        .environment(ManifestStore())
        .frame(width: 800, height: 600)
}
