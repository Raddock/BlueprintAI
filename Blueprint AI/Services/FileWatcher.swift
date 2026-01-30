//
//  FileWatcher.swift
//  Blueprint AI
//
//  Monitors project folder for file changes and triggers refresh
//

import Foundation

/// Service for watching project folder for file changes
final class FileWatcher {
    /// Callback when files change
    var onFilesChanged: (() -> Void)?

    /// Currently watched directory
    private(set) var watchedURL: URL?

    /// File descriptor for watched directory
    private var fileDescriptor: Int32 = -1

    /// Dispatch source for monitoring
    private var dispatchSource: DispatchSourceFileSystemObject?

    /// Debounce timer to avoid rapid refreshes
    private var debounceTimer: Timer?

    /// Debounce interval in seconds
    private let debounceInterval: TimeInterval = 1.0

    /// Whether watching is active
    var isWatching: Bool {
        dispatchSource != nil
    }

    // MARK: - Start/Stop Watching

    /// Starts watching a directory for changes
    /// - Parameter url: Directory URL to watch
    func startWatching(url: URL) {
        // Stop any existing watch
        stopWatching()

        watchedURL = url

        // Open file descriptor for directory
        fileDescriptor = open(url.path, O_EVTONLY)
        guard fileDescriptor >= 0 else {
            print("[FileWatcher] Failed to open directory: \(url.path)")
            return
        }

        // Create dispatch source for file system events
        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fileDescriptor,
            eventMask: [.write, .delete, .rename, .extend],
            queue: DispatchQueue.main
        )

        source.setEventHandler { [weak self] in
            self?.handleFileChange()
        }

        source.setCancelHandler { [weak self] in
            if let fd = self?.fileDescriptor, fd >= 0 {
                close(fd)
            }
            self?.fileDescriptor = -1
        }

        dispatchSource = source
        source.resume()

        print("[FileWatcher] Started watching: \(url.path)")
    }

    /// Stops watching for changes
    func stopWatching() {
        debounceTimer?.invalidate()
        debounceTimer = nil

        dispatchSource?.cancel()
        dispatchSource = nil

        watchedURL = nil

        print("[FileWatcher] Stopped watching")
    }

    // MARK: - Private

    private func handleFileChange() {
        // Debounce rapid changes
        debounceTimer?.invalidate()
        debounceTimer = Timer.scheduledTimer(withTimeInterval: debounceInterval, repeats: false) { [weak self] _ in
            print("[FileWatcher] Files changed, triggering refresh")
            self?.onFilesChanged?()
        }
    }

    deinit {
        stopWatching()
    }
}
