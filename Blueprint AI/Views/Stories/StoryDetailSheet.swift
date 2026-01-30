//
//  StoryDetailSheet.swift
//  Blueprint AI
//
//  Read-only detail sheet for viewing story information from sprint-status.yaml
//

import SwiftUI

struct StoryDetailSheet: View {
    @Environment(ManifestStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let story: Story

    var body: some View {
        VStack(spacing: 0) {
            // Header
            sheetHeader

            Divider()

            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingLG) {
                    // Title
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Title")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.textSecondary)

                        Text(story.title)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                    }

                    // Status, Points, Sprint Row
                    HStack(spacing: Theme.spacingLG) {
                        // Status
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("Status")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)

                            HStack(spacing: Theme.spacingXS) {
                                Circle()
                                    .fill(story.status.badgeColor)
                                    .frame(width: 8, height: 8)
                                Text(story.status.displayName)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Theme.textPrimary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // Points
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("Story Points")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)

                            Text("\(story.points)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // Sprint
                        if let sprint = story.sprint {
                            VStack(alignment: .leading, spacing: Theme.spacingSM) {
                                Text("Sprint")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Theme.textSecondary)

                                Text("Sprint \(sprint)")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Theme.textPrimary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    // Feature Link
                    if let featureID = story.featureLink,
                       let feature = store.feature(byID: featureID) {
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("Linked Feature")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)

                            Text(feature.title)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Theme.primary)
                        }
                    }

                    // Description
                    if !story.description.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("Description")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)

                            Text(story.description)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }

                    // Acceptance Criteria
                    if let criteria = story.acceptanceCriteria, !criteria.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("Acceptance Criteria")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)

                            VStack(alignment: .leading, spacing: Theme.spacingXS) {
                                ForEach(criteria, id: \.self) { criterion in
                                    HStack(alignment: .top, spacing: Theme.spacingSM) {
                                        Image(systemName: "checkmark.circle")
                                            .font(.system(size: 12))
                                            .foregroundStyle(Theme.success)
                                        Text(criterion)
                                            .font(.system(size: 13))
                                            .foregroundStyle(Theme.textPrimary)
                                    }
                                }
                            }
                        }
                    }

                    // Source File
                    if let sourceFile = story.sourceFile {
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("Source File")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)

                            Text(sourceFile)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
                .padding(Theme.spacingLG)
            }

            Divider()

            // Footer
            HStack {
                Spacer()

                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return)
            }
            .padding(Theme.spacingLG)
        }
        .frame(width: 480, height: 440)
        .background(Theme.contentBackground)
    }

    // MARK: - Header

    private var sheetHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Story Details")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text(story.id.uppercased())
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Theme.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(Theme.spacingLG)
    }
}

#Preview {
    let sampleStory = Story(
        id: "story_001",
        title: "Sample Story",
        status: .inProgress,
        featureLink: nil,
        points: 3,
        description: "This is a sample story description.",
        sourceFile: nil,
        sprint: 1
    )
    return StoryDetailSheet(story: sampleStory)
        .environment(ManifestStore())
}
