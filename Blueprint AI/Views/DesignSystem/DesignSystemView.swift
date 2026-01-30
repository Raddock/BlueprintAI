//
//  DesignSystemView.swift
//  Blueprint AI
//
//  Design system view - scans mockups folder for design files
//

import SwiftUI

struct DesignSystemView: View {
    @Environment(ManifestStore.self) private var store
    @State private var mockupFiles: [DesignSystemMockup] = []
    @State private var isScanning = false
    @State private var designFolderPath: String = "mockups"
    @State private var selectedFile: DesignSystemMockup?

    var body: some View {
        Group {
            if !store.hasProject {
                noProjectState
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.spacing2XL) {
                        header

                        // Folder selection
                        folderSelector

                        // Design Files Section
                        designFilesSection
                    }
                    .padding(Theme.spacing2XL)
                }
                .onAppear {
                    scanDesignFolder()
                }
            }
        }
        .background(Theme.contentBackground)
        .sheet(item: $selectedFile) { file in
            DesignFileDetailView(file: file)
        }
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

            Text("Open a project to view design files.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.spacingXS) {
                Text("Design System")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text("Mockups and design references for Claude Code")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            HStack(spacing: Theme.spacingMD) {
                Button {
                    scanDesignFolder()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                        .font(.system(size: 13))
                }
                .buttonStyle(.bordered)
                .tint(Theme.primary)

                Button {
                    openDesignFolder()
                } label: {
                    Label("Open Folder", systemImage: "folder")
                        .font(.system(size: 13))
                }
                .buttonStyle(.bordered)
                .tint(Theme.primary)
            }
        }
    }

    // MARK: - Folder Selector

    private var folderSelector: some View {
        VStack(alignment: .leading, spacing: Theme.spacingSM) {
            Text("DESIGN FOLDER")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)

            HStack {
                Image(systemName: "folder")
                    .foregroundStyle(Theme.primary)

                Text(designFolderPath)
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundStyle(Theme.textPrimary)

                Spacer()

                Button("Change...") {
                    selectDesignFolder()
                }
                .buttonStyle(.bordered)
                .tint(Theme.primary)
            }
            .padding(Theme.spacingMD)
            .background(Theme.surface)
            .cornerRadius(Theme.radiusSM)

            Text("Scans for PNG, JPG, PDF, HTML files in this folder relative to project root")
                .font(.system(size: 11))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    // MARK: - Design Files Section

    private var designFilesSection: some View {
        VStack(alignment: .leading, spacing: Theme.spacingMD) {
            HStack {
                Image(systemName: "photo.on.rectangle.angled")
                Text("Design Files")
                    .font(.system(size: 14, weight: .semibold))

                Spacer()

                Text("\(mockupFiles.count) file(s)")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textSecondary)
            }
            .foregroundStyle(Theme.textPrimary)

            if isScanning {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Scanning...")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.spacingLG)
            } else if mockupFiles.isEmpty {
                emptyFilesState
            } else {
                VStack(spacing: 0) {
                    // Column Headers
                    mockupTableHeader

                    Divider()
                        .padding(.vertical, Theme.spacingXS)

                    // File Rows
                    VStack(spacing: Theme.spacingXS) {
                        ForEach(mockupFiles) { file in
                            mockupFileRow(file)
                        }
                    }
                }
            }
        }
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
    }

    private var emptyFilesState: some View {
        VStack(spacing: Theme.spacingSM) {
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 32))
                .foregroundStyle(Theme.textSecondary)

            Text("No design files found")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textPrimary)

            Text("Add mockups, wireframes, or design references to the \(designFolderPath)/ folder")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.spacingLG)
    }

    private var mockupTableHeader: some View {
        HStack(spacing: Theme.spacingMD) {
            // File column (icon + name)
            Text("File")
                .frame(width: 28, alignment: .leading)
            Text("")
                .frame(maxWidth: .infinity, alignment: .leading)

            // Linked column
            Text("Linked")
                .frame(width: 60, alignment: .center)

            // Type column
            Text("Type")
                .frame(width: 50, alignment: .center)

            // Action column
            Text("Action")
                .frame(width: 100, alignment: .center)
        }
        .font(.system(size: 10, weight: .semibold))
        .foregroundStyle(Theme.textSecondary)
        .padding(.horizontal, Theme.spacingMD)
        .padding(.vertical, Theme.spacingXS)
    }

    private func mockupFileRow(_ file: DesignSystemMockup) -> some View {
        HStack(spacing: Theme.spacingMD) {
            // File Icon
            Image(systemName: file.fileType.icon)
                .font(.system(size: 18))
                .foregroundStyle(Theme.primary)
                .frame(width: 28)

            // File Info
            VStack(alignment: .leading, spacing: 2) {
                Text(file.name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                Text(file.description)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Linked Features
            Group {
                if !file.linkedFeatures.isEmpty {
                    Text("\(file.linkedFeatures.count) linked")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.primary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Theme.primaryLight)
                        .cornerRadius(Theme.radiusSM)
                } else {
                    Text("-")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .frame(width: 60, alignment: .center)

            // File Type Badge
            Text(file.fileType.label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(file.fileType == .html ? Theme.success : Theme.primary)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(file.fileType == .html ? Theme.successLight : Theme.primaryLight)
                .cornerRadius(Theme.radiusSM)
                .frame(width: 50, alignment: .center)

            // Action Buttons
            HStack(spacing: Theme.spacingSM) {
                Button {
                    selectedFile = file
                } label: {
                    Text("View")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.primary)

                Button {
                    openFile(file)
                } label: {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 12))
                }
                .buttonStyle(.bordered)
                .tint(Theme.primary)
                .help("Open in default app")
            }
            .frame(width: 100, alignment: .center)
        }
        .padding(.horizontal, Theme.spacingMD)
        .padding(.vertical, Theme.spacingSM)
        .background(Theme.contentBackground)
        .cornerRadius(Theme.radiusSM)
    }

    // MARK: - Actions

    private func scanDesignFolder() {
        guard let projectURL = store.projectURL else { return }

        isScanning = true
        let designPath = projectURL.appendingPathComponent(designFolderPath)
        let fileManager = FileManager.default

        guard fileManager.fileExists(atPath: designPath.path) else {
            mockupFiles = []
            isScanning = false
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let contents = try fileManager.contentsOfDirectory(at: designPath, includingPropertiesForKeys: [.contentModificationDateKey])
                var files: [DesignSystemMockup] = []

                for file in contents {
                    let ext = file.pathExtension.lowercased()
                    guard ["html", "htm", "png", "jpg", "jpeg", "pdf"].contains(ext) else { continue }

                    let name = file.lastPathComponent
                    let isHTML = ["html", "htm"].contains(ext)
                    let isImage = ["png", "jpg", "jpeg"].contains(ext)

                    // Find linked features by checking mockup paths in store.features
                    let linkedFeatureIDs = store.features.compactMap { feature -> String? in
                        let hasMatch = feature.mockups.contains { mockup in
                            mockup.path.contains(name)
                        }
                        return hasMatch ? feature.id : nil
                    }

                    files.append(DesignSystemMockup(
                        name: name,
                        description: descriptionForFile(name: name, isHTML: isHTML, isImage: isImage),
                        path: file.path,
                        url: file,
                        linkedFeatures: linkedFeatureIDs,
                        fileType: isHTML ? .html : (isImage ? .image : .other)
                    ))
                }

                DispatchQueue.main.async {
                    self.mockupFiles = files.sorted { $0.name < $1.name }
                    self.isScanning = false
                }
            } catch {
                print("Failed to scan design folder: \(error)")
                DispatchQueue.main.async {
                    self.mockupFiles = []
                    self.isScanning = false
                }
            }
        }
    }

    private func descriptionForFile(name: String, isHTML: Bool, isImage: Bool) -> String {
        if isHTML {
            return "HTML mockup/wireframe"
        } else if isImage {
            return "Image mockup"
        } else {
            return "Design reference"
        }
    }

    private func selectDesignFolder() {
        guard let projectURL = store.projectURL else { return }

        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = projectURL
        panel.message = "Select a folder containing design files"

        if panel.runModal() == .OK, let url = panel.url {
            // Make path relative to project
            if url.path.hasPrefix(projectURL.path) {
                let relativePath = String(url.path.dropFirst(projectURL.path.count + 1))
                designFolderPath = relativePath.isEmpty ? "." : relativePath
            } else {
                // Use absolute path if outside project
                designFolderPath = url.path
            }
            scanDesignFolder()
        }
    }

    private func openDesignFolder() {
        guard let projectURL = store.projectURL else { return }
        let designPath = projectURL.appendingPathComponent(designFolderPath)

        if FileManager.default.fileExists(atPath: designPath.path) {
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: designPath.path)
        } else {
            // Offer to create the folder
            try? FileManager.default.createDirectory(at: designPath, withIntermediateDirectories: true)
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: designPath.path)
        }
    }

    private func openFile(_ file: DesignSystemMockup) {
        // Open file in appropriate app based on type
        switch file.fileType {
        case .html:
            // Open HTML in default browser
            NSWorkspace.shared.open(file.url)
        case .image:
            // Open images in Preview
            NSWorkspace.shared.open(
                [file.url],
                withApplicationAt: URL(fileURLWithPath: "/System/Applications/Preview.app"),
                configuration: NSWorkspace.OpenConfiguration()
            ) { _, _ in }
        case .other:
            // Open in default app
            NSWorkspace.shared.open(file.url)
        }
    }
}

// MARK: - Design File Detail View

struct DesignFileDetailView: View {
    let file: DesignSystemMockup
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: Theme.spacingXS) {
                    Text(file.name)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    HStack(spacing: Theme.spacingMD) {
                        HStack(spacing: Theme.spacingXS) {
                            Image(systemName: file.fileType.icon)
                            Text(file.fileType.label)
                        }
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.primary)

                        if !file.linkedFeatures.isEmpty {
                            Text("\(file.linkedFeatures.count) linked feature(s)")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }

                Spacer()

                HStack(spacing: Theme.spacingMD) {
                    Button {
                        NSWorkspace.shared.open(file.url)
                    } label: {
                        Label("Open in App", systemImage: "arrow.up.right.square")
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
            if file.fileType == .image {
                // Show image preview
                if let nsImage = NSImage(contentsOf: file.url) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.05))
                } else {
                    errorState
                }
            } else if file.fileType == .html {
                // Show HTML content as text
                HTMLPreviewView(url: file.url)
            } else {
                // Show file info
                VStack(spacing: Theme.spacingMD) {
                    Image(systemName: file.fileType.icon)
                        .font(.system(size: 48))
                        .foregroundStyle(Theme.textSecondary)

                    Text("Preview not available")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)

                    Text("Click 'Open in App' to view this file")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(width: 800, height: 600)
        .background(Theme.contentBackground)
    }

    private var errorState: some View {
        VStack(spacing: Theme.spacingMD) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundStyle(Theme.warning)

            Text("Could not load preview")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - HTML Preview View

struct HTMLPreviewView: View {
    let url: URL
    @State private var content: String = ""

    var body: some View {
        ScrollView {
            Text(content)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(Theme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Theme.spacingLG)
                .textSelection(.enabled)
        }
        .onAppear {
            if let text = try? String(contentsOf: url, encoding: .utf8) {
                content = text
            } else {
                content = "Failed to load file content."
            }
        }
    }
}

// MARK: - Mockup File Model

struct DesignSystemMockup: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let path: String
    let url: URL
    let linkedFeatures: [String]
    let fileType: DesignSystemMockupType
}

enum DesignSystemMockupType {
    case html
    case image
    case other

    var icon: String {
        switch self {
        case .html: return "doc.richtext"
        case .image: return "photo"
        case .other: return "doc"
        }
    }

    var label: String {
        switch self {
        case .html: return "HTML"
        case .image: return "Image"
        case .other: return "File"
        }
    }
}

#Preview {
    DesignSystemView()
        .environment(ManifestStore())
        .frame(width: 900, height: 700)
}
