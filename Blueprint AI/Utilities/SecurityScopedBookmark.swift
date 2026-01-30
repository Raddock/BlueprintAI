//
//  SecurityScopedBookmark.swift
//  Blueprint AI
//
//  Utility for persisting folder access across app launches in sandboxed apps
//

import Foundation

/// Handles security-scoped bookmarks for persistent folder access
enum SecurityScopedBookmark {

    private static let bookmarkKey = "projectFolderBookmark"

    // MARK: - Save Bookmark

    /// Creates and saves a security-scoped bookmark for a URL
    /// - Parameter url: URL from NSOpenPanel or document picker
    /// - Returns: True if bookmark was saved successfully
    @discardableResult
    static func save(url: URL) -> Bool {
        do {
            // Create security-scoped bookmark data
            let bookmarkData = try url.bookmarkData(
                options: .withSecurityScope,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )

            // Save to UserDefaults
            UserDefaults.standard.set(bookmarkData, forKey: bookmarkKey)
            print("[Blueprint AI] Saved security-scoped bookmark for: \(url.path)")
            return true
        } catch {
            print("[Blueprint AI] Failed to create bookmark: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Restore Bookmark

    /// Restores a URL from a saved security-scoped bookmark
    /// - Returns: The restored URL if successful, nil otherwise
    static func restore() -> URL? {
        guard let bookmarkData = UserDefaults.standard.data(forKey: bookmarkKey) else {
            print("[Blueprint AI] No saved bookmark found")
            return nil
        }

        do {
            var isStale = false
            let url = try URL(
                resolvingBookmarkData: bookmarkData,
                options: .withSecurityScope,
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            )

            if isStale {
                // Bookmark is stale, try to refresh it
                print("[Blueprint AI] Bookmark is stale, refreshing...")
                if save(url: url) {
                    print("[Blueprint AI] Refreshed stale bookmark")
                }
            }

            // Start accessing the security-scoped resource
            if url.startAccessingSecurityScopedResource() {
                print("[Blueprint AI] Restored access to: \(url.path)")
                return url
            } else {
                print("[Blueprint AI] Failed to start accessing security-scoped resource")
                return nil
            }
        } catch {
            print("[Blueprint AI] Failed to resolve bookmark: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Clear Bookmark

    /// Removes the saved bookmark
    static func clear() {
        UserDefaults.standard.removeObject(forKey: bookmarkKey)
        print("[Blueprint AI] Cleared saved bookmark")
    }

    // MARK: - Check if Bookmark Exists

    /// Checks if a bookmark has been saved
    static var hasBookmark: Bool {
        UserDefaults.standard.data(forKey: bookmarkKey) != nil
    }
}
