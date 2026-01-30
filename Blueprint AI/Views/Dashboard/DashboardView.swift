//
//  DashboardView.swift
//  Blueprint AI
//
//  Main dashboard with phase tracker, stats, and next actions
//

import SwiftUI

struct DashboardView: View {
    @Environment(ManifestStore.self) private var store
    @Binding var selectedNav: NavItem
    @State private var selectedDocument: URL?
    @State private var showDocumentPreview = false

    var body: some View {
        Group {
            if store.hasProject {
                projectDashboard
            } else {
                emptyState
            }
        }
        .background(Theme.contentBackground)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: Theme.spacingLG) {
            Spacer()

            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: 64))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))

            Text("No Project Open")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            Text("Open an existing project or create a new one to get started.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                openProjectFolder()
            } label: {
                Label("Open Project", systemImage: "folder")
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, Theme.spacingMD)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func openProjectFolder() {
        let panel = NSOpenPanel()
        panel.title = "Open Project Folder"
        panel.message = "Select a folder containing a blueprint.yaml file"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK, let url = panel.url {
            let manifestURL = url.appendingPathComponent("blueprint.yaml")
            let hasBMADDocs = BMADFileReader.shared.hasBMADDocuments(at: url)

            if FileManager.default.fileExists(atPath: manifestURL.path) || hasBMADDocs {
                NotificationCenter.default.post(
                    name: .openProject,
                    object: nil,
                    userInfo: ["url": url]
                )
            } else {
                // Show alert - no project found
                let alert = NSAlert()
                alert.messageText = "No Project Found"
                alert.informativeText = "The selected folder doesn't contain a blueprint.yaml file or BMAD documents."
                alert.alertStyle = .warning
                alert.addButton(withTitle: "OK")
                alert.runModal()
            }
        }
    }

    // MARK: - Project Dashboard

    private var projectDashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacing2XL) {
                // Header
                header

                // Phase Tracker
                phaseTracker

                // Stats Grid
                statsGrid

                // Sprint Metrics (if sprint data exists)
                if store.sprintStatus != nil {
                    sprintMetrics
                }

                // What's Next
                whatsNext
            }
            .padding(Theme.spacing2XL)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.spacingXS) {
                HStack(spacing: Theme.spacingSM) {
                    Text("Dashboard")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    // Refresh indicator
                    if store.isRefreshing {
                        ProgressView()
                            .scaleEffect(0.6)
                            .help("Refreshing project data...")
                    }
                }

                HStack(spacing: Theme.spacingMD) {
                    Text("\(store.project.name) — \(store.project.description.isEmpty ? store.project.type.displayName : store.project.description)")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)

                    // Last refreshed timestamp
                    if let lastRefreshed = store.lastRefreshed {
                        Text("•")
                            .foregroundStyle(Theme.textSecondary.opacity(0.5))
                        Text("Updated \(lastRefreshed.formatted(.relative(presentation: .named)))")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary.opacity(0.7))
                    }
                }
            }

            Spacer()

            HStack(spacing: Theme.spacingMD) {
                // Manual refresh button
                Button {
                    store.refresh()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                        .font(.system(size: 13))
                }
                .buttonStyle(.bordered)
                .disabled(store.isRefreshing)
                .help("Refresh project data from disk")

                Button {
                    selectedNav = .features
                } label: {
                    Label("New Feature", systemImage: "plus")
                        .font(.system(size: 13))
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    // MARK: - Phase Tracker

    private var phaseTracker: some View {
        VStack(alignment: .leading, spacing: Theme.spacingMD) {
            HStack {
                Text("BMAD WORKFLOW STATUS")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)

                Spacer()

                if let workflowStatus = store.workflowStatus {
                    Text("\(Int(workflowStatus.completionPercentage))% Complete")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            // Group workflows by phase
            if let workflowStatus = store.workflowStatus {
                VStack(spacing: Theme.spacingMD) {
                    ForEach(1...4, id: \.self) { phaseNum in
                        workflowPhaseRow(phaseNum: phaseNum, workflows: workflowStatus.phases(inPhase: phaseNum))
                    }
                }
            } else {
                // Fallback to simplified view
                HStack(spacing: Theme.spacingSM) {
                    ForEach(ProjectPhase.allCases, id: \.self) { phase in
                        simplifiedPhaseItem(phase)
                    }
                }
            }
        }
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        .sheet(isPresented: $showDocumentPreview) {
            if let url = selectedDocument {
                DocumentPreviewSheet(url: url)
            }
        }
    }

    private func workflowPhaseRow(phaseNum: Int, workflows: [WorkflowPhase]) -> some View {
        let phaseName = ["", "Analysis", "Planning", "Solutioning", "Implementation"][phaseNum]
        let allComplete = workflows.filter { !$0.isOptional && !$0.isSkipped }.allSatisfy { $0.isComplete }
        let anyComplete = workflows.contains { $0.isComplete }

        return VStack(alignment: .leading, spacing: Theme.spacingXS) {
            // Phase header
            HStack(spacing: Theme.spacingSM) {
                Circle()
                    .fill(allComplete ? Theme.success : (anyComplete ? Theme.primary : Theme.borderLight))
                    .frame(width: 8, height: 8)

                Text("Phase \(phaseNum): \(phaseName)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)

                Spacer()
            }

            // Workflow items
            HStack(spacing: Theme.spacingSM) {
                ForEach(workflows) { workflow in
                    workflowItem(workflow)
                }
            }
        }
    }

    private func workflowItem(_ workflow: WorkflowPhase) -> some View {
        let isClickable = workflow.isComplete && workflow.outputPath != nil

        return Button {
            if isClickable, let path = workflow.outputPath, let projectURL = store.projectURL {
                let docURL = projectURL.appendingPathComponent(path)
                selectedDocument = docURL
                showDocumentPreview = true
            }
        } label: {
            VStack(spacing: 4) {
                // Status indicator
                HStack(spacing: 4) {
                    Image(systemName: workflow.isComplete ? "checkmark.circle.fill" :
                            (workflow.isSkipped ? "minus.circle.fill" :
                             (workflow.isOptional ? "circle.dashed" : "circle")))
                        .font(.system(size: 10))
                        .foregroundStyle(workflow.isComplete ? Theme.success :
                                        (workflow.isSkipped ? Theme.textSecondary :
                                         (workflow.isOptional ? Theme.textSecondary : Theme.primary)))

                    Text(workflow.displayName)
                        .font(.system(size: 10))
                        .foregroundStyle(workflow.isComplete ? Theme.textPrimary : Theme.textSecondary)
                        .lineLimit(1)
                }

                // Click hint for completed items
                if isClickable {
                    Text("Click to view")
                        .font(.system(size: 8))
                        .foregroundStyle(Theme.primary.opacity(0.7))
                }
            }
            .padding(.horizontal, Theme.spacingSM)
            .padding(.vertical, Theme.spacingXS)
            .background(workflow.isComplete ? Theme.primary.opacity(0.1) : Color.clear)
            .cornerRadius(Theme.radiusSM)
        }
        .buttonStyle(.plain)
        .disabled(!isClickable)
        .help(workflow.isComplete ? "Click to view \(workflow.displayName)" : workflow.description)
    }

    private func simplifiedPhaseItem(_ phase: ProjectPhase) -> some View {
        let isCurrentPhase = store.project.phase == phase
        let isComplete = phase.index < store.project.phase.index

        return VStack(spacing: Theme.spacingSM) {
            RoundedRectangle(cornerRadius: 3)
                .fill(isComplete ? Theme.success : (isCurrentPhase ? Theme.primary : Theme.borderLight))
                .frame(height: 6)

            Text(phase.displayName)
                .font(.system(size: 11, weight: isCurrentPhase ? .semibold : .regular))
                .foregroundStyle(isCurrentPhase ? Theme.primary : Theme.textSecondary)

            Text(isComplete ? "Complete" : (isCurrentPhase ? "In Progress" : "Upcoming"))
                .font(.system(size: 10))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: Theme.spacingLG) {
            statCard(
                value: store.featureCount,
                label: "Features Defined",
                color: Theme.primary,
                icon: "diamond.fill"
            )
            statCard(
                value: store.mockupsCount,
                label: "Mockups Complete",
                color: Theme.success,
                icon: "photo.fill"
            )
            statCard(
                value: store.needsReviewCount,
                label: "Needs Review",
                color: Theme.warning,
                icon: "exclamationmark.circle.fill"
            )
            statCard(
                value: store.storiesNotStartedCount,
                label: "Stories To Do",
                color: Theme.purple,
                icon: "tray.full.fill"
            )
        }
    }

    private func statCard(value: Int, label: String, color: Color, icon: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingSM) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(color)

            Text("\(value)")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Theme.textPrimary)

            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    // MARK: - Sprint Metrics

    private var sprintMetrics: some View {
        VStack(alignment: .leading, spacing: Theme.spacingMD) {
            Text("SPRINT METRICS")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)

            HStack(spacing: Theme.spacingLG) {
                // Current Sprint Card
                if let sprint = store.sprintStatus?.activeSprint {
                    currentSprintCard(sprint)
                }

                // Velocity Chart
                velocityChart

                // Team Stats
                if let team = store.sprintStatus?.team {
                    teamStatsCard(team)
                }
            }
        }
    }

    private func currentSprintCard(_ sprint: Sprint) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingSM) {
            HStack {
                Image(systemName: "flag.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.primary)
                Text("Sprint \(sprint.sprintNumber)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
            }

            if let name = sprint.name {
                Text(name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
            }

            if let goal = sprint.goal {
                Text(goal)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
            }

            Divider()

            // Sprint progress
            HStack(spacing: Theme.spacingMD) {
                VStack(alignment: .leading) {
                    Text("\(sprint.completedPoints ?? 0)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.success)
                    Text("Completed")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textSecondary)
                }
                VStack(alignment: .leading) {
                    Text("\(sprint.committedPoints ?? 0)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Committed")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textSecondary)
                }
                VStack(alignment: .leading) {
                    Text("\(sprint.capacityPoints ?? 0)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                    Text("Capacity")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    private var velocityChart: some View {
        let velocityData = store.sprintStatus?.metrics?.velocityHistory ?? []
        let maxVelocity = velocityData.map { $0.completedPoints }.max() ?? 22
        let avgVelocity = store.sprintStatus?.metrics?.rollingAverageVelocity ?? 0

        return VStack(alignment: .leading, spacing: Theme.spacingSM) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.primary)
                Text("Velocity")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("Avg: \(String(format: "%.1f", avgVelocity)) pts")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
            }

            // Bar chart
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(velocityData, id: \.sprint) { entry in
                    VStack(spacing: 2) {
                        Text("\(entry.completedPoints)")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.textSecondary)

                        RoundedRectangle(cornerRadius: 3)
                            .fill(Theme.primary)
                            .frame(width: 24, height: max(4, CGFloat(entry.completedPoints) / CGFloat(maxVelocity) * 60))

                        Text("S\(entry.sprint)")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
            .frame(height: 100, alignment: .bottom)

            // Average line indicator
            HStack(spacing: 4) {
                Rectangle()
                    .fill(Theme.warning)
                    .frame(width: 16, height: 2)
                Text("Rolling Avg")
                    .font(.system(size: 9))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    private func teamStatsCard(_ team: TeamInfo) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingSM) {
            HStack {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.primary)
                Text("Team")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
            }

            VStack(alignment: .leading, spacing: Theme.spacingMD) {
                HStack {
                    Text("\(team.size)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(team.size == 1 ? "Developer" : "Developers")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }

                HStack {
                    Text("\(team.sprintLengthWeeks)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(team.sprintLengthWeeks == 1 ? "Week Sprint" : "Week Sprints")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }

                HStack {
                    Text("\(team.capacityPerSprint)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Points/Sprint")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    // MARK: - What's Next

    private var whatsNext: some View {
        VStack(alignment: .leading, spacing: Theme.spacingMD) {
            Text("What's Next")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            HStack(spacing: Theme.spacingLG) {
                ForEach(computeNextActions().prefix(3), id: \.title) { action in
                    actionCard(action)
                }
            }
        }
    }

    private func actionCard(_ action: NextAction) -> some View {
        Button {
            selectedNav = action.destination
        } label: {
            VStack(alignment: .leading, spacing: Theme.spacingSM) {
                Text(action.icon)
                    .font(.system(size: 24))

                Text(action.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text(action.description)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.spacingLG)
            .background(Theme.surface)
            .cornerRadius(Theme.radiusMD)
            .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }

    private func computeNextActions() -> [NextAction] {
        var actions: [NextAction] = []

        // Features without mockups
        let needsMockups = store.features.filter { $0.mockups.isEmpty && $0.status != .ready }
        if !needsMockups.isEmpty {
            actions.append(NextAction(
                icon: "🎨",
                title: "Complete Mockups",
                description: "\(needsMockups.count) features need mockups before architecture",
                destination: .features
            ))
        }

        // Draft features needing review
        if store.needsReviewCount > 0 {
            actions.append(NextAction(
                icon: "📋",
                title: "Review Research",
                description: "Link research notes to ROI Selection feature",
                destination: .research
            ))
        }

        // Ready for stories
        let readyFeatures = store.features.filter { $0.status == .ready }
        if !readyFeatures.isEmpty && store.stories.isEmpty {
            actions.append(NextAction(
                icon: "🧩",
                title: "Finalize Components",
                description: "Define button and input styles for Claude Code",
                destination: .designSystem
            ))
        }

        // Default actions if none computed
        if actions.isEmpty {
            actions = [
                NextAction(icon: "✨", title: "Add Features", description: "Define what your app will do", destination: .features),
                NextAction(icon: "📝", title: "Add Research", description: "Capture competitive analysis", destination: .research),
                NextAction(icon: "🎨", title: "Design System", description: "Define colors and typography", destination: .designSystem)
            ]
        }

        return actions
    }
}

/// A recommended next action
struct NextAction {
    let icon: String
    let title: String
    let description: String
    let destination: NavItem
}

#Preview {
    DashboardView(selectedNav: .constant(.dashboard))
        .environment(ManifestStore())
        .frame(width: 800, height: 600)
}
