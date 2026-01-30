//
//  ClaudeCodeService.swift
//  Blueprint AI
//
//  Service for detecting and launching Claude Code
//

import Foundation
import AppKit

/// Service for Claude Code integration
final class ClaudeCodeService {
    /// Shared instance
    static let shared = ClaudeCodeService()

    /// Known installation paths for Claude Code
    private let knownPaths = [
        "/usr/local/bin/claude",
        "/opt/homebrew/bin/claude",
        NSString("~/.local/bin/claude").expandingTildeInPath
    ]

    /// Supported terminal applications
    enum TerminalApp: String, CaseIterable, Identifiable {
        case terminal = "Terminal"
        case iterm = "iTerm"
        case warp = "Warp"

        var id: String { rawValue }

        var bundleIdentifier: String {
            switch self {
            case .terminal: return "com.apple.Terminal"
            case .iterm: return "com.googlecode.iterm2"
            case .warp: return "dev.warp.Warp-Stable"
            }
        }

        var isInstalled: Bool {
            NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) != nil
        }
    }

    private init() {}

    // MARK: - Detection

    /// Current installation status
    var installationStatus: ClaudeCodeStatus {
        detect()
    }

    /// Detects Claude Code installation
    func detect() -> ClaudeCodeStatus {
        for path in knownPaths {
            if FileManager.default.fileExists(atPath: path) {
                if let version = getVersion(at: path) {
                    return .installed(path: path, version: version)
                }
                return .installed(path: path, version: "unknown")
            }
        }

        // Check if it's in PATH
        if let pathResult = runShellCommand("which claude") {
            let path = pathResult.trimmingCharacters(in: .whitespacesAndNewlines)
            if !path.isEmpty && FileManager.default.fileExists(atPath: path) {
                if let version = getVersion(at: path) {
                    return .installed(path: path, version: version)
                }
                return .installed(path: path, version: "unknown")
            }
        }

        return .notFound
    }

    /// Gets the version of Claude Code at a path
    private func getVersion(at path: String) -> String? {
        guard let output = runShellCommand("\(path) --version") else {
            return nil
        }
        // Parse version from output like "claude 1.0.23"
        let components = output.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: " ")
        if components.count >= 2 {
            return String(components[1])
        }
        return output.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Runs a shell command and returns the output
    private func runShellCommand(_ command: String) -> String? {
        let task = Process()
        let pipe = Pipe()

        task.standardOutput = pipe
        task.standardError = pipe
        task.arguments = ["-c", command]
        task.executableURL = URL(fileURLWithPath: "/bin/zsh")

        do {
            try task.run()
            task.waitUntilExit()

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            return String(data: data, encoding: .utf8)
        } catch {
            return nil
        }
    }

    // MARK: - Launch

    /// Opens a project in Claude Code
    /// - Parameters:
    ///   - projectPath: Path to the project folder
    ///   - terminalApp: Terminal application to use
    func openInClaudeCode(projectPath: URL, terminalApp: TerminalApp = .terminal) {
        let command = "cd '\(projectPath.path)' && claude"

        switch terminalApp {
        case .terminal:
            openInTerminalApp(command: command)
        case .iterm:
            openInITerm(command: command)
        case .warp:
            openInWarp(command: command)
        }
    }

    /// Opens a folder in Finder
    func openInFinder(projectPath: URL) {
        NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: projectPath.path)
    }

    // MARK: - Terminal Launchers

    private func openInTerminalApp(command: String) {
        let script = """
        tell application "Terminal"
            activate
            do script "\(command)"
        end tell
        """

        if let appleScript = NSAppleScript(source: script) {
            var error: NSDictionary?
            appleScript.executeAndReturnError(&error)
        }
    }

    private func openInITerm(command: String) {
        let script = """
        tell application "iTerm"
            activate
            tell current window
                create tab with default profile
                tell current session
                    write text "\(command)"
                end tell
            end tell
        end tell
        """

        if let appleScript = NSAppleScript(source: script) {
            var error: NSDictionary?
            appleScript.executeAndReturnError(&error)
        }
    }

    private func openInWarp(command: String) {
        let script = """
        tell application "Warp"
            activate
            tell application "System Events"
                keystroke "t" using command down
                delay 0.5
                keystroke "\(command)"
                keystroke return
            end tell
        end tell
        """

        if let appleScript = NSAppleScript(source: script) {
            var error: NSDictionary?
            appleScript.executeAndReturnError(&error)
        }
    }

    // MARK: - Installation

    /// Opens the Claude Code installation page
    func openInstallationPage() {
        if let url = URL(string: "https://claude.ai/claude-code") {
            NSWorkspace.shared.open(url)
        }
    }

    /// Available terminal apps that are installed
    var availableTerminals: [TerminalApp] {
        TerminalApp.allCases.filter { $0.isInstalled }
    }
}

// MARK: - Status

enum ClaudeCodeStatus {
    case notFound
    case installed(path: String, version: String)

    var isInstalled: Bool {
        if case .installed = self { return true }
        return false
    }

    var displayText: String {
        switch self {
        case .notFound:
            return "Not installed"
        case .installed(let path, let version):
            return "v\(version) at \(path)"
        }
    }
}
