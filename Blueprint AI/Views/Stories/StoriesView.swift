//
//  StoriesView.swift
//  Blueprint AI
//
//  Read-only Kanban board view for BMAD stories from sprint-status.yaml
//

import SwiftUI

struct StoriesView: View {
    @Environment(ManifestStore.self) private var store
    @State private var selectedStory: Story? = nil
    @State private var selectedEpic: String? = nil

    /// All unique epics from stories
    private var availableEpics: [String] {
        let epics = Set(store.stories.compactMap { $0.epic })
        return Array(epics).sorted()
    }

    /// Stories filtered by selected epic
    private var filteredStories: [Story] {
        guard let epic = selectedEpic else { return store.stories }
        return store.stories.filter { $0.epic == epic }
    }

    /// Epic completion stats
    private func epicStats(for epic: String) -> (done: Int, total: Int, points: Int) {
        let epicStories = store.stories.filter { $0.epic == epic }
        let done = epicStories.filter { $0.status == .done }.count
        let points = epicStories.reduce(0) { $0 + $1.points }
        return (done, epicStories.count, points)
    }

    var body: some View {
        Group {
            if !store.hasProject {
                noProjectState
            } else if !store.hasSprintPlanning {
                noSprintPlanningState
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    header
                        .padding(Theme.spacing2XL)

                    kanbanBoard
                }
            }
        }
        .background(Theme.contentBackground)
        .sheet(item: $selectedStory) { story in
            StoryDetailSheet(story: story)
                .environment(store)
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

            Text("Open a project to view stories from sprint-status.yaml.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - No Sprint Planning State

    private var noSprintPlanningState: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 48))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))

            Text("Sprint Planning Not Complete")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            VStack(spacing: Theme.spacingSM) {
                Text("This project is in the \(store.currentPhaseName) phase.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)

                Text("Stories will appear after running /sprint-planning in Claude Code.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
            }
            .multilineTextAlignment(.center)

            // Show workflow progress
            if let workflowStatus = store.workflowStatus {
                VStack(alignment: .leading, spacing: Theme.spacingMD) {
                    Text("WORKFLOW PROGRESS")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)

                    ForEach(workflowStatus.phases.prefix(6)) { phase in
                        HStack(spacing: Theme.spacingSM) {
                            Image(systemName: phase.isComplete ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 12))
                                .foregroundStyle(phase.isComplete ? Theme.success : Theme.textSecondary.opacity(0.5))

                            Text(phase.displayName)
                                .font(.system(size: 12))
                                .foregroundStyle(phase.isComplete ? Theme.textPrimary : Theme.textSecondary)

                            Spacer()

                            if phase.isComplete {
                                Text("Done")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Theme.success)
                            } else if phase.isOptional {
                                Text("Optional")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Theme.textSecondary.opacity(0.5))
                            }
                        }
                    }
                }
                .padding(Theme.spacingLG)
                .background(Theme.surface)
                .cornerRadius(Theme.radiusMD)
                .frame(maxWidth: 300)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: Theme.spacingMD) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.spacingXS) {
                    Text("Stories")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    Text("Story progress from sprint-status.yaml")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                // Epic filter
                HStack(spacing: Theme.spacingSM) {
                    Text("Filter:")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)

                    Picker("Epic", selection: $selectedEpic) {
                        Text("All Epics").tag(nil as String?)
                        Divider()
                        ForEach(availableEpics, id: \.self) { epic in
                            Text(epic).tag(epic as String?)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(width: 180)
                }

                Divider()
                    .frame(height: 20)

                // Story count summary
                HStack(spacing: Theme.spacingMD) {
                    Text("\(filteredStories.count) stories")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)

                    Text("•")
                        .foregroundStyle(Theme.textSecondary.opacity(0.5))

                    let totalPoints = filteredStories.reduce(0) { $0 + $1.points }
                    let completedPoints = filteredStories.filter { $0.status == .done }.reduce(0) { $0 + $1.points }
                    Text("\(completedPoints)/\(totalPoints) pts")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.primary)
                }
            }

            // Epic progress bar (when filtered)
            if let epic = selectedEpic {
                let stats = epicStats(for: epic)
                let progress = stats.total > 0 ? Double(stats.done) / Double(stats.total) : 0

                HStack(spacing: Theme.spacingMD) {
                    Text(epic)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Theme.borderLight)
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 3)
                                .fill(Theme.success)
                                .frame(width: geometry.size.width * progress, height: 6)
                        }
                    }
                    .frame(height: 6)

                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)

                    Text("(\(stats.done)/\(stats.total) stories • \(stats.points) pts)")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textSecondary)

                    Spacer()

                    Button {
                        selectedEpic = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .buttonStyle(.plain)
                    .help("Clear filter")
                }
                .padding(Theme.spacingSM)
                .background(Theme.primary.opacity(0.1))
                .cornerRadius(Theme.radiusSM)
            }
        }
    }

    // MARK: - Kanban Board

    private var kanbanBoard: some View {
        HStack(alignment: .top, spacing: Theme.spacingLG) {
            ForEach(StoryStatus.allCases, id: \.self) { status in
                kanbanColumn(status)
            }
        }
        .padding(.horizontal, Theme.spacing2XL)
        .padding(.bottom, Theme.spacing2XL)
    }

    private func kanbanColumn(_ status: StoryStatus) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingMD) {
            // Column Header
            HStack {
                Circle()
                    .fill(status.badgeColor)
                    .frame(width: 8, height: 8)

                Text(status.displayName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text("\(storiesForStatus(status).count)")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Theme.borderLight)
                    .cornerRadius(4)

                Spacer()
            }

            // Stories (read-only, no drag-and-drop)
            ScrollView {
                LazyVStack(spacing: Theme.spacingSM) {
                    ForEach(storiesForStatus(status)) { story in
                        StoryCardView(story: story) {
                            selectedStory = story
                        }
                    }
                }
                .padding(.vertical, Theme.spacingXS)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.spacingMD)
        .background(Theme.surface.opacity(0.5))
        .cornerRadius(Theme.radiusMD)
    }

    private func storiesForStatus(_ status: StoryStatus) -> [Story] {
        filteredStories.filter { $0.status == status }
    }
}

// MARK: - Story Card

struct StoryCardView: View {
    let story: Story
    let onTap: () -> Void
    @Environment(ManifestStore.self) private var store
    @State private var isHovered = false

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Theme.spacingSM) {
                // ID Badge
                Text(story.id.uppercased())
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(story.status.badgeColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(story.status.badgeColor.opacity(0.15))
                    .cornerRadius(4)

                // Title
                Text(story.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                // Feature Link
                if let featureID = story.featureLink,
                   let feature = store.feature(byID: featureID) {
                    Text(feature.title)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.primary)
                        .lineLimit(1)
                }

                // Points
                HStack {
                    Spacer()
                    Text("\(story.points) pts")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.borderLight)
                        .cornerRadius(4)
                }
            }
            .padding(Theme.spacingMD)
            .background(Theme.surface)
            .cornerRadius(Theme.radiusSM)
            .shadow(color: .black.opacity(isHovered ? 0.1 : 0.03), radius: isHovered ? 4 : 1, y: isHovered ? 2 : 1)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

#Preview {
    StoriesView()
        .environment(ManifestStore())
        .frame(width: 1000, height: 600)
}
