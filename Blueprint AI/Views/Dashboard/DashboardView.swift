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
            Text("PROJECT PHASES")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)

            HStack(spacing: Theme.spacingSM) {
                ForEach(ProjectPhase.allCases, id: \.self) { phase in
                    phaseItem(phase)
                }
            }
        }
        .padding(Theme.spacingLG)
        .background(Theme.surface)
        .cornerRadius(Theme.radiusMD)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    private func phaseItem(_ phase: ProjectPhase) -> some View {
        let isCurrentPhase = store.project.phase == phase
        let isComplete = phase.index < store.project.phase.index

        return VStack(spacing: Theme.spacingSM) {
            // Phase bar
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
