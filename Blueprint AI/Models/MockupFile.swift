//
//  MockupFile.swift
//  Blueprint AI
//
//  Mockup file model for mockup scanning
//

import Foundation
import AppKit

/// A mockup file in the mockups folder
struct MockupFile: Identifiable, Hashable {
    var id: String { url.path }
    var url: URL
    var name: String
    var type: MockupType
    var thumbnail: NSImage?
    var modifiedDate: Date?
    var fileSize: Int64?

    init(url: URL, thumbnail: NSImage? = nil) {
        self.url = url
        self.name = url.deletingPathExtension().lastPathComponent
        self.type = MockupType(from: url.pathExtension)
        self.thumbnail = thumbnail

        // Get file attributes
        if let attrs = try? FileManager.default.attributesOfItem(atPath: url.path) {
            self.modifiedDate = attrs[.modificationDate] as? Date
            self.fileSize = attrs[.size] as? Int64
        }
    }

    /// Formatted file size string
    var formattedSize: String {
        guard let size = fileSize else { return "" }
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }

    /// SF Symbol name for file type
    var systemImage: String {
        type.systemImage
    }

    // MARK: - Hashable

    func hash(into hasher: inout Hasher) {
        hasher.combine(url)
    }

    static func == (lhs: MockupFile, rhs: MockupFile) -> Bool {
        lhs.url == rhs.url
    }
}

/// Type of mockup file
enum MockupType: String, CaseIterable {
    case html
    case png
    case jpg
    case gif
    case webp
    case pdf
    case unknown

    init(from pathExtension: String) {
        switch pathExtension.lowercased() {
        case "html", "htm":
            self = .html
        case "png":
            self = .png
        case "jpg", "jpeg":
            self = .jpg
        case "gif":
            self = .gif
        case "webp":
            self = .webp
        case "pdf":
            self = .pdf
        default:
            self = .unknown
        }
    }

    /// Whether this type is an image
    var isImage: Bool {
        switch self {
        case .png, .jpg, .gif, .webp:
            return true
        default:
            return false
        }
    }

    /// Whether this type can show a thumbnail
    var canShowThumbnail: Bool {
        switch self {
        case .png, .jpg, .gif, .webp, .pdf:
            return true
        default:
            return false
        }
    }

    /// SF Symbol for this file type
    var systemImage: String {
        switch self {
        case .html:
            return "globe"
        case .png, .jpg, .gif, .webp:
            return "photo"
        case .pdf:
            return "doc.richtext"
        case .unknown:
            return "doc"
        }
    }

    /// Display name
    var displayName: String {
        switch self {
        case .html: return "HTML"
        case .png: return "PNG"
        case .jpg: return "JPEG"
        case .gif: return "GIF"
        case .webp: return "WebP"
        case .pdf: return "PDF"
        case .unknown: return "File"
        }
    }

    /// Supported file extensions for filtering
    static var supportedExtensions: [String] {
        ["html", "htm", "png", "jpg", "jpeg", "gif", "webp", "pdf"]
    }
}
