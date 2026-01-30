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
    @State private var sprintPlanDetails: StoryPlanDetails?
    @State private var isLoading = false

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

                    // Status, Points, Sprint, Epic Row
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.spacingMD) {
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

                        // Points
                        VStack(alignment: .leading, spacing: Theme.spacingSM) {
                            Text("Points")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)

                            Text("\(story.points)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                        }

                        // Epic
                        if let epic = story.epic {
                            VStack(alignment: .leading, spacing: Theme.spacingSM) {
                                Text("Epic")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Theme.textSecondary)

                                Text(epic)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Theme.purple)
                            }
                        }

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
                        }
                    }

                    // Feature Link
                    if let featureID = story.featureLink,
                       let feature = store.feature(byID: featureID) {
                        detailSection(title: "Linked Feature") {
                            Text(feature.title)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Theme.primary)
                        }
                    }

                    // User Story (from sprint plan)
                    if let userStory = sprintPlanDetails?.userStory {
                        detailSection(title: "User Story") {
                            Text(userStory)
                                .font(.system(size: 13, design: .serif))
                                .italic()
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }

                    // Description
                    if !story.description.isEmpty {
                        detailSection(title: "Description") {
                            Text(story.description)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }

                    // Acceptance Criteria
                    if let criteria = story.acceptanceCriteria ?? sprintPlanDetails?.acceptanceCriteria, !criteria.isEmpty {
                        detailSection(title: "Acceptance Criteria") {
                            VStack(alignment: .leading, spacing: Theme.spacingXS) {
                                ForEach(criteria, id: \.self) { criterion in
                                    HStack(alignment: .top, spacing: Theme.spacingSM) {
                                        Image(systemName: story.status == .done ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 12))
                                            .foregroundStyle(story.status == .done ? Theme.success : Theme.textSecondary)
                                        Text(criterion)
                                            .font(.system(size: 13))
                                            .foregroundStyle(Theme.textPrimary)
                                    }
                                }
                            }
                        }
                    }

                    // Technical Notes (from sprint plan)
                    if let techNotes = sprintPlanDetails?.technicalNotes {
                        detailSection(title: "Technical Notes") {
                            Text(techNotes)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(Theme.textPrimary)
                                .padding(Theme.spacingSM)
                                .background(Theme.borderLight)
                                .cornerRadius(Theme.radiusSM)
                        }
                    }

                    // Implementation Notes
                    if let implNotes = story.implementationNotes ?? sprintPlanDetails?.implementationNotes {
                        detailSection(title: "Implementation Notes") {
                            Text(implNotes)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }

                    // Dependencies (from sprint plan)
                    if let deps = sprintPlanDetails?.dependencies, !deps.isEmpty {
                        detailSection(title: "Dependencies") {
                            Text(deps)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }

                    // Files to Modify
                    if let files = story.filesToModify, !files.isEmpty {
                        detailSection(title: "Files to Modify") {
                            VStack(alignment: .leading, spacing: 2) {
                                ForEach(files, id: \.self) { file in
                                    Text(file)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundStyle(Theme.textSecondary)
                                }
                            }
                        }
                    }

                    // Files to Create
                    if let files = story.filesToCreate, !files.isEmpty {
                        detailSection(title: "Files to Create") {
                            VStack(alignment: .leading, spacing: 2) {
                                ForEach(files, id: \.self) { file in
                                    Text(file)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundStyle(Theme.success)
                                }
                            }
                        }
                    }

                    // Source File
                    if let sourceFile = story.sourceFile {
                        detailSection(title: "Source File") {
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
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("Loading details...")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return)
            }
            .padding(Theme.spacingLG)
        }
        .frame(width: 560, height: 520)
        .background(Theme.contentBackground)
        .task {
            await loadSprintPlanDetails()
        }
    }

    // MARK: - Detail Section

    @ViewBuilder
    private func detailSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingSM) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
            content()
        }
    }

    // MARK: - Load Sprint Plan Details

    private func loadSprintPlanDetails() async {
        guard let projectURL = store.projectURL,
              let sprintPlanPath = store.sprintStatus?.sprintPlanPath else { return }

        isLoading = true
        let planURL = projectURL.appendingPathComponent(sprintPlanPath)

        do {
            let content = try String(contentsOf: planURL, encoding: .utf8)
            let details = parseStoryFromSprintPlan(content: content, storyID: story.id)
            await MainActor.run {
                sprintPlanDetails = details
                isLoading = false
            }
        } catch {
            print("[StoryDetailSheet] Failed to load sprint plan: \(error)")
            await MainActor.run {
                isLoading = false
            }
        }
    }

    private func parseStoryFromSprintPlan(content: String, storyID: String) -> StoryPlanDetails? {
        // Find the story section in the sprint plan
        let lines = content.components(separatedBy: .newlines)
        var inStorySection = false
        var userStory: String?
        var acceptanceCriteria: [String] = []
        var technicalNotes: String?
        var dependencies: String?
        var implementationNotes: String?
        var inAcceptanceCriteria = false
        var inTechnicalNotes = false

        for line in lines {
            // Look for story header (#### STORY-XXX: Title)
            if line.contains(storyID) && line.hasPrefix("####") {
                inStorySection = true
                continue
            }

            // End of story section (next #### or ---)
            if inStorySection && (line.hasPrefix("####") || line.hasPrefix("---")) && !line.contains(storyID) {
                break
            }

            if inStorySection {
                // Parse user story
                if line.hasPrefix("As a") || line.hasPrefix("As an") {
                    userStory = line
                } else if line.contains("I want") {
                    userStory = (userStory ?? "") + "\n" + line
                } else if line.contains("So that") {
                    userStory = (userStory ?? "") + "\n" + line
                }

                // Parse acceptance criteria
                if line.contains("**Acceptance Criteria:**") {
                    inAcceptanceCriteria = true
                    inTechnicalNotes = false
                    continue
                }
                if line.contains("**Technical Notes:**") {
                    inAcceptanceCriteria = false
                    inTechnicalNotes = true
                    continue
                }
                if line.contains("**Dependencies:**") {
                    inAcceptanceCriteria = false
                    inTechnicalNotes = false
                    // Get next non-empty line as dependency
                    continue
                }

                if inAcceptanceCriteria && (line.hasPrefix("- [ ]") || line.hasPrefix("- [x]")) {
                    let criterion = line
                        .replacingOccurrences(of: "- [ ]", with: "")
                        .replacingOccurrences(of: "- [x]", with: "")
                        .trimmingCharacters(in: .whitespaces)
                    acceptanceCriteria.append(criterion)
                }

                if inTechnicalNotes && !line.hasPrefix("**") && !line.isEmpty {
                    technicalNotes = (technicalNotes ?? "") + line + "\n"
                }

                if line.hasPrefix("**Dependencies:**") {
                    // Next line contains dependencies
                } else if dependencies == nil && line.trimmingCharacters(in: .whitespaces).hasPrefix("STORY-") {
                    dependencies = line.trimmingCharacters(in: .whitespaces)
                }
            }
        }

        if userStory != nil || !acceptanceCriteria.isEmpty || technicalNotes != nil {
            return StoryPlanDetails(
                userStory: userStory,
                acceptanceCriteria: acceptanceCriteria.isEmpty ? nil : acceptanceCriteria,
                technicalNotes: technicalNotes?.trimmingCharacters(in: .whitespacesAndNewlines),
                dependencies: dependencies,
                implementationNotes: implementationNotes
            )
        }

        return nil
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

// MARK: - Story Plan Details

struct StoryPlanDetails {
    var userStory: String?
    var acceptanceCriteria: [String]?
    var technicalNotes: String?
    var dependencies: String?
    var implementationNotes: String?
}

#Preview {
    let sampleStory = Story(
        id: "STORY-001",
        title: "Sample Story",
        status: .inProgress,
        featureLink: nil,
        epic: "EPIC-001",
        points: 3,
        description: "This is a sample story description.",
        sourceFile: nil,
        sprint: 1
    )
    return StoryDetailSheet(story: sampleStory)
        .environment(ManifestStore())
}
