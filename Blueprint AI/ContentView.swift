//
//  ContentView.swift
//  Blueprint AI
//
//  Created by Andrew Burwell on 1/29/26.
//

import SwiftUI

/// Main content view with three-column layout
struct ContentView: View {
    @State private var store = ManifestStore()
    @State private var selectedNav: NavItem = .dashboard
    @State private var showOnboarding: Bool = false
    @State private var fileWatcher = FileWatcher()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("recentProjects") private var recentProjectsData: Data = Data()
    @AppStorage("lastOpenedProjectPath") private var lastOpenedProjectPath: String = ""

    var body: some View {
        HStack(spacing: 0) {
            // Sidebar
            SidebarView(selection: $selectedNav)

            // Main Content
            mainContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .environment(store)
        .task {
            // Set up file watcher callback
            fileWatcher.onFilesChanged = { [store] in
                store.refresh()
            }
            // Try to restore the last opened project on launch
            await restoreLastProject()
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView { action in
                handleOnboardingAction(action)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .openProject)) { notification in
            if let url = notification.userInfo?["url"] as? URL {
                openProject(at: url)
            }
        }
    }

    private func handleOnboardingAction(_ action: OnboardingAction) {
        // Open the file picker to select a project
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
                openProject(at: url)
                hasCompletedOnboarding = true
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

    // MARK: - Main Content

    @ViewBuilder
    private var mainContent: some View {
        switch selectedNav {
        case .dashboard:
            DashboardView(selectedNav: $selectedNav)
        case .research:
            ResearchView()
        case .features:
            FeaturesView()
        case .architecture:
            ArchitectureView()
        case .designSystem:
            DesignSystemView()
        case .stories:
            StoriesView()
        }
    }

    // MARK: - Project Loading

    /// Restores the last opened project on app launch
    @MainActor
    private func restoreLastProject() async {
        print("[Blueprint AI] Attempting to restore last project...")

        // Try to restore using security-scoped bookmark (works across app launches)
        if let url = SecurityScopedBookmark.restore() {
            let manifestURL = url.appendingPathComponent("blueprint.yaml")

            print("[Blueprint AI] Restored bookmark, checking manifest at: \(manifestURL.path)")

            if FileManager.default.fileExists(atPath: manifestURL.path) {
                print("[Blueprint AI] Found manifest, opening project...")

                do {
                    try store.load(from: url)
                    lastOpenedProjectPath = url.path

                    // Start watching for file changes
                    fileWatcher.startWatching(url: url)

                    print("[Blueprint AI] Opened project: \(store.project.name)")

                    // Check for BMAD documents
                    let reader = BMADFileReader.shared
                    if reader.hasBMADDocuments(at: url) {
                        print("[Blueprint AI] Found BMAD documents in project")
                    }

                    selectedNav = .dashboard
                    return
                } catch {
                    print("[Blueprint AI] Failed to load project: \(error)")
                    url.stopAccessingSecurityScopedResource()
                }
            } else {
                print("[Blueprint AI] Manifest not found at restored location")
                url.stopAccessingSecurityScopedResource()
                SecurityScopedBookmark.clear()
                lastOpenedProjectPath = ""
            }
        } else {
            print("[Blueprint AI] No valid bookmark to restore")
        }

        // No saved project or it doesn't exist anymore
        if !hasCompletedOnboarding {
            print("[Blueprint AI] Showing onboarding")
            showOnboarding = true
        } else {
            // No project to restore - app will show empty state
            // User can open a project via File > Open Project
            print("[Blueprint AI] No project loaded - showing empty state")
        }
    }

    private func openProject(at url: URL) {
        // Start accessing security-scoped resource for sandboxed apps
        _ = url.startAccessingSecurityScopedResource()

        do {
            try store.load(from: url)
            addToRecentProjects(url)

            // Save security-scoped bookmark for persistent access across launches
            SecurityScopedBookmark.save(url: url)
            lastOpenedProjectPath = url.path

            // Start watching for file changes
            fileWatcher.startWatching(url: url)

            print("[Blueprint AI] Opened project: \(store.project.name)")

            // Check for BMAD documents
            let reader = BMADFileReader.shared
            if reader.hasBMADDocuments(at: url) {
                print("[Blueprint AI] Found BMAD documents in project")
            }

            selectedNav = .dashboard
        } catch {
            print("[Blueprint AI] Failed to open project: \(error)")
            // Stop access if load failed
            url.stopAccessingSecurityScopedResource()
        }
    }

    private func addToRecentProjects(_ url: URL) {
        var recentProjects = loadRecentProjects()

        // Remove if already exists
        recentProjects.removeAll { $0 == url }

        // Add to front
        recentProjects.insert(url, at: 0)

        // Keep only last 10
        if recentProjects.count > 10 {
            recentProjects = Array(recentProjects.prefix(10))
        }

        // Save
        saveRecentProjects(recentProjects)
    }

    private func loadRecentProjects() -> [URL] {
        guard !recentProjectsData.isEmpty else { return [] }
        do {
            let paths = try JSONDecoder().decode([String].self, from: recentProjectsData)
            return paths.compactMap { URL(fileURLWithPath: $0) }
        } catch {
            return []
        }
    }

    private func saveRecentProjects(_ urls: [URL]) {
        let paths = urls.map { $0.path }
        if let data = try? JSONEncoder().encode(paths) {
            recentProjectsData = data
        }
    }
}

#Preview {
    ContentView()
        .frame(width: 1400, height: 800)
}
