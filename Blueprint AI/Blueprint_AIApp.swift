//
//  Blueprint_AIApp.swift
//  Blueprint AI
//
//  Created by Andrew Burwell on 1/29/26.
//

import SwiftUI

/// Blueprint AI - Visual planning for Claude Code projects
@main
struct Blueprint_AIApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1200, height: 800)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Project...") {
                    openProjectFolder()
                }
                .keyboardShortcut("o", modifiers: .command)
            }

            // Disable Close (Cmd+W) since we're a single-window app
            CommandGroup(replacing: .saveItem) { }
        }

        Settings {
            SettingsView()
        }
    }

    private func openProjectFolder() {
        // Ensure the main window is visible
        if let window = NSApp.windows.first(where: { $0.contentView != nil && !$0.title.contains("Settings") }) {
            window.makeKeyAndOrderFront(nil)
        } else {
            // If no window, activate the app to create one
            NSApp.activate(ignoringOtherApps: true)
        }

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
                // Load existing project
                NotificationCenter.default.post(
                    name: .openProject,
                    object: nil,
                    userInfo: ["url": url]
                )
            } else {
                // Show alert - folder doesn't have a project
                let alert = NSAlert()
                alert.messageText = "No Project Found"
                alert.informativeText = "The selected folder doesn't contain a blueprint.yaml file or BMAD documents."
                alert.alertStyle = .warning
                alert.addButton(withTitle: "OK")
                alert.runModal()
            }
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let openProject = Notification.Name("openProject")
}
