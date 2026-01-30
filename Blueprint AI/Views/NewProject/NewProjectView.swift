//
//  NewProjectView.swift
//  Blueprint AI
//
//  Open project dialog for selecting a BMAD project folder
//  (Read-only - does not create any files)
//

import SwiftUI

/// Sheet for opening an existing BMAD project folder
struct NewProjectView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(ManifestStore.self) private var store

    @State private var selectedFolder: URL?
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var projectPreview: ProjectPreview?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header

            Divider()

            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingLG) {
                    // Instructions
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Select a BMAD project folder")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        Text("Blueprint AI will read BMAD files like sprint-status.yaml, FEATURES.md, and docs/research/ to display your project's planning status.")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }

                    // Location
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Project Folder")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        HStack {
                            if let folder = selectedFolder {
                                Text(folder.path)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.textSecondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            } else {
                                Text("Choose a folder...")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.textSecondary.opacity(0.6))
                            }

                            Spacer()

                            Button("Browse...") {
                                selectFolder()
                            }
                            .buttonStyle(.bordered)
                            .tint(Theme.primary)
                        }
                        .padding(Theme.spacingSM)
                        .background(Theme.surface)
                        .cornerRadius(Theme.radiusSM)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.radiusSM)
                                .stroke(Theme.border, lineWidth: 1)
                        )
                    }

                    // Project Preview
                    if let preview = projectPreview {
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("PROJECT PREVIEW")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)

                            VStack(alignment: .leading, spacing: Theme.spacingMD) {
                                HStack {
                                    Text("Name:")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.textSecondary)
                                    Text(preview.name)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(Theme.textPrimary)
                                }

                                HStack {
                                    Text("Stories:")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.textSecondary)
                                    Text("\(preview.storyCount)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(Theme.textPrimary)
                                }

                                HStack {
                                    Text("Features:")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.textSecondary)
                                    Text("\(preview.featureCount)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(Theme.textPrimary)
                                }

                                if preview.hasBMADDocs {
                                    HStack(spacing: Theme.spacingXS) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Theme.success)
                                        Text("BMAD documents found")
                                            .font(.system(size: 12))
                                            .foregroundStyle(Theme.success)
                                    }
                                }
                            }
                            .padding(Theme.spacingMD)
                            .background(Theme.surface)
                            .cornerRadius(Theme.radiusSM)
                        }
                    }

                    // Error message
                    if let error = errorMessage {
                        HStack(spacing: Theme.spacingSM) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(Theme.danger)
                            Text(error)
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.danger)
                        }
                        .padding(Theme.spacingSM)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.dangerLight)
                        .cornerRadius(Theme.radiusSM)
                    }
                }
                .padding(Theme.spacingLG)
            }

            Divider()

            // Footer
            footer
        }
        .frame(width: 480, height: 440)
        .background(Theme.contentBackground)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Open Project")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text("View a BMAD project (read-only)")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            Image(systemName: "folder.badge.gearshape")
                .font(.system(size: 28))
                .foregroundStyle(Theme.primary)
        }
        .padding(Theme.spacingLG)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            Spacer()

            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(.bordered)
            .keyboardShortcut(.escape)

            Button("Open Project") {
                openProject()
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedFolder == nil || isLoading)
            .keyboardShortcut(.return)
        }
        .padding(Theme.spacingLG)
    }

    // MARK: - Actions

    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.title = "Select BMAD Project Folder"
        panel.message = "Choose a folder containing BMAD documents (sprint-status.yaml, etc.)"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = false
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK, let url = panel.url {
            selectedFolder = url
            errorMessage = nil
            loadPreview(from: url)
        }
    }

    private func loadPreview(from url: URL) {
        let reader = BMADFileReader.shared

        let name = url.lastPathComponent
        let hasBMADDocs = reader.hasBMADDocuments(at: url)

        var storyCount = 0
        if let sprintStatus = reader.readSprintStatus(from: url) {
            storyCount = sprintStatus.allStories.count
        }

        let featureCount = reader.listDocuments(from: url)
            .filter { $0.documentType == .prd || $0.filename.lowercased().contains("feature") }
            .count

        projectPreview = ProjectPreview(
            name: name,
            storyCount: storyCount,
            featureCount: featureCount,
            hasBMADDocs: hasBMADDocs
        )
    }

    private func openProject() {
        guard let folder = selectedFolder else { return }

        isLoading = true
        errorMessage = nil

        do {
            try store.load(from: folder)
            dismiss()
        } catch {
            errorMessage = "Failed to open project: \(error.localizedDescription)"
            isLoading = false
        }
    }
}

// MARK: - Project Preview Model

private struct ProjectPreview {
    let name: String
    let storyCount: Int
    let featureCount: Int
    let hasBMADDocs: Bool
}

#Preview {
    NewProjectView()
        .environment(ManifestStore())
}
