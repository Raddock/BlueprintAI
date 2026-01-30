//
//  SettingsView.swift
//  Blueprint AI
//
//  Main settings window with tabbed navigation
//

import SwiftUI

/// Settings tab items
enum SettingsTab: String, CaseIterable, Identifiable {
    case general
    case claudeCode
    case defaults
    case appearance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: return "General"
        case .claudeCode: return "Claude Code"
        case .defaults: return "Defaults"
        case .appearance: return "Appearance"
        }
    }

    var icon: String {
        switch self {
        case .general: return "gear"
        case .claudeCode: return "terminal.fill"
        case .defaults: return "doc.text.fill"
        case .appearance: return "paintbrush.fill"
        }
    }
}

/// Main settings view
struct SettingsView: View {
    @State private var selectedTab: SettingsTab = .general

    var body: some View {
        HSplitView {
            // Sidebar
            settingsSidebar
                .frame(minWidth: 180, idealWidth: 200, maxWidth: 220)

            // Content
            settingsContent
                .frame(minWidth: 400, idealWidth: 500)
        }
        .frame(minWidth: 650, minHeight: 450)
    }

    // MARK: - Sidebar

    private var settingsSidebar: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(SettingsTab.allCases) { tab in
                settingsTabButton(tab)
            }

            Spacer()
        }
        .padding(.vertical, Theme.spacingMD)
        .padding(.horizontal, Theme.spacingSM)
        .background(Theme.sidebarBackground.opacity(0.5))
    }

    private func settingsTabButton(_ tab: SettingsTab) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            selectedTab = tab
        } label: {
            HStack(spacing: Theme.spacingSM) {
                Image(systemName: tab.icon)
                    .font(.system(size: 14))
                    .frame(width: 20)

                Text(tab.title)
                    .font(.system(size: 13))

                Spacer()
            }
            .foregroundStyle(isSelected ? Theme.primary : Theme.sidebarText)
            .padding(.horizontal, Theme.spacingSM)
            .padding(.vertical, Theme.spacingSM)
            .background(
                RoundedRectangle(cornerRadius: Theme.radiusSM)
                    .fill(isSelected ? Theme.primary.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Content

    @ViewBuilder
    private var settingsContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacing2XL) {
                switch selectedTab {
                case .general:
                    GeneralSettingsView()
                case .claudeCode:
                    ClaudeCodeSettingsView()
                case .defaults:
                    DefaultsSettingsView()
                case .appearance:
                    AppearanceSettingsView()
                }
            }
            .padding(Theme.spacing2XL)
        }
        .background(Theme.contentBackground)
    }
}

// MARK: - General Settings

struct GeneralSettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingLG) {
            Text("General")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            GroupBox {
                VStack(alignment: .leading, spacing: Theme.spacingMD) {
                    Text("Blueprint AI stores your planning documents and settings locally.")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textPrimary)

                    Divider()

                    HStack {
                        Text("Version")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text("1.0.0")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(Theme.spacingSM)
            }
        }
    }
}

// MARK: - Claude Code Settings

struct ClaudeCodeSettingsView: View {
    @State private var installationStatus: ClaudeCodeStatus = .notFound
    @State private var isDetecting: Bool = true
    @State private var afterExportAction: AfterExportAction = .openInClaudeCode
    @State private var selectedTerminal: ClaudeCodeService.TerminalApp = .terminal
    @AppStorage("preferredTerminalApp") private var savedTerminal: String = "Terminal"
    @AppStorage("afterExportAction") private var savedExportAction: String = "openInClaudeCode"

    private let service = ClaudeCodeService.shared

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingLG) {
            Text("Claude Code")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            GroupBox {
                VStack(alignment: .leading, spacing: Theme.spacingLG) {
                    // Installation Status
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Installation Status")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        HStack {
                            if isDetecting {
                                ProgressView()
                                    .scaleEffect(0.7)
                                Text("Detecting...")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.textSecondary)
                            } else {
                                Circle()
                                    .fill(installationStatus.isInstalled ? Theme.success : Theme.warning)
                                    .frame(width: 8, height: 8)

                                Text(installationStatus.displayText)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.textPrimary)
                            }

                            Spacer()

                            Button("Detect") {
                                detectClaudeCode()
                            }
                            .buttonStyle(.bordered)
                            .disabled(isDetecting)

                            if !installationStatus.isInstalled && !isDetecting {
                                Button("Install") {
                                    service.openInstallationPage()
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }

                    Divider()

                    // After Export Action
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("After Export")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        Picker("", selection: $afterExportAction) {
                            Text("Open project in Claude Code").tag(AfterExportAction.openInClaudeCode)
                            Text("Open project folder in Finder").tag(AfterExportAction.openFolder)
                            Text("Do nothing").tag(AfterExportAction.doNothing)
                        }
                        .labelsHidden()
                        .pickerStyle(.radioGroup)
                        .foregroundStyle(Theme.textPrimary)
                        .disabled(!installationStatus.isInstalled && afterExportAction == .openInClaudeCode)
                        .onChange(of: afterExportAction) {
                            savedExportAction = afterExportAction.rawValue
                        }

                        if !installationStatus.isInstalled {
                            Text("Install Claude Code to enable automatic launching")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.warning)
                        }
                    }

                    Divider()

                    // Terminal App
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Terminal Application")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        let availableTerminals = service.availableTerminals

                        if availableTerminals.isEmpty {
                            Text("No terminal applications detected")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textSecondary)
                        } else {
                            Picker("", selection: $selectedTerminal) {
                                ForEach(availableTerminals) { terminal in
                                    Text(terminal.rawValue).tag(terminal)
                                }
                            }
                            .labelsHidden()
                            .onChange(of: selectedTerminal) {
                                savedTerminal = selectedTerminal.rawValue
                            }

                            Text("Used when opening projects in Claude Code")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
                .padding(Theme.spacingSM)
            }
        }
        .onAppear {
            loadSavedSettings()
            detectClaudeCode()
        }
    }

    private func loadSavedSettings() {
        if let action = AfterExportAction(rawValue: savedExportAction) {
            afterExportAction = action
        }
        if let terminal = ClaudeCodeService.TerminalApp(rawValue: savedTerminal) {
            selectedTerminal = terminal
        }
    }

    private func detectClaudeCode() {
        isDetecting = true
        // Run detection on background thread to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async {
            let status = service.detect()
            DispatchQueue.main.async {
                installationStatus = status
                isDetecting = false

                // If Claude Code not installed and action is to open in Claude Code, switch to folder
                if !status.isInstalled && afterExportAction == .openInClaudeCode {
                    afterExportAction = .openFolder
                }
            }
        }
    }
}

enum AfterExportAction: String {
    case openInClaudeCode
    case openFolder
    case doNothing
}

// MARK: - Defaults Settings

struct DefaultsSettingsView: View {
    @State private var defaultProjectType: ProjectType = .macApp
    @State private var outputFolder = "docs"
    @State private var storiesFolder = "docs/stories"
    @State private var mockupsFolder = "mockups"

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingLG) {
            Text("Project Defaults")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            GroupBox {
                VStack(alignment: .leading, spacing: Theme.spacingLG) {
                    // Default Project Type
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Default Project Type")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        Picker("", selection: $defaultProjectType) {
                            ForEach(ProjectType.allCases, id: \.self) { type in
                                Text(type.displayName).tag(type)
                            }
                        }
                        .labelsHidden()
                    }

                    Divider()

                    // Output Folder
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Output Folder Name")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        TextField("docs", text: $outputFolder)
                            .textFieldStyle(.roundedBorder)

                        Text("Where BMAD planning documents are saved")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textSecondary)
                    }

                    Divider()

                    // Stories Folder
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Stories Folder Name")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        TextField("docs/stories", text: $storiesFolder)
                            .textFieldStyle(.roundedBorder)

                        Text("Where individual story files are exported")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textSecondary)
                    }

                    Divider()

                    // Mockups Folder
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Mockups Folder Name")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        TextField("mockups", text: $mockupsFolder)
                            .textFieldStyle(.roundedBorder)

                        Text("Where mockup images are stored and scanned")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(Theme.spacingSM)
            }
        }
    }
}

// MARK: - Appearance Settings

struct AppearanceSettingsView: View {
    @State private var theme: AppTheme = .dark
    @State private var showBadgeCounts = true
    @State private var fontSize = 14

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingLG) {
            Text("Appearance")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            GroupBox {
                VStack(alignment: .leading, spacing: Theme.spacingLG) {
                    // Theme
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Theme")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        Picker("", selection: $theme) {
                            Text("System").tag(AppTheme.system)
                            Text("Dark").tag(AppTheme.dark)
                            Text("Light").tag(AppTheme.light)
                        }
                        .labelsHidden()
                        .pickerStyle(.radioGroup)
                        .foregroundStyle(Theme.textPrimary)
                    }

                    Divider()

                    // Sidebar
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Sidebar")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        Toggle("Show badge counts", isOn: $showBadgeCounts)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textPrimary)
                    }

                    Divider()

                    // Editor
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Editor")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        HStack {
                            Text("Font size:")
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textPrimary)

                            Stepper("\(fontSize) px", value: $fontSize, in: 10...24)
                                .font(.system(size: 13))
                        }
                    }
                }
                .padding(Theme.spacingSM)
            }
        }
    }
}

enum AppTheme: String {
    case system
    case dark
    case light
}

#Preview {
    SettingsView()
}
