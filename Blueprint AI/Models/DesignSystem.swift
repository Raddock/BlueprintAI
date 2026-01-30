//
//  DesignSystem.swift
//  Blueprint AI
//
//  Design system model for visual conventions
//

import Foundation
import SwiftUI

/// Design system containing visual conventions for the project
struct DesignSystem: Codable, Hashable {
    var colors: [DesignColor]
    var typography: [TypographyStyle]
    var spacing: SpacingSystem
    var borderRadius: BorderRadiusSystem
    var components: [ComponentStyle]?

    enum CodingKeys: String, CodingKey {
        case colors, typography, spacing, components
        case borderRadius = "border_radius"
    }

    /// Creates a default design system
    static var `default`: DesignSystem {
        DesignSystem(
            colors: [
                DesignColor(name: "Primary", hex: "#0A84FF", usage: "Actions, links"),
                DesignColor(name: "Success", hex: "#34C759", usage: "Complete states"),
                DesignColor(name: "Warning", hex: "#FF9500", usage: "Draft, attention"),
                DesignColor(name: "Background", hex: "#1C1C1E", usage: "App background"),
                DesignColor(name: "Surface", hex: "#2C2C2E", usage: "Cards, panels")
            ],
            typography: [
                TypographyStyle(name: "Display", size: 24, weight: "semibold", usage: "Page titles"),
                TypographyStyle(name: "Title", size: 16, weight: "semibold", usage: "Section headers"),
                TypographyStyle(name: "Body", size: 14, weight: "regular", usage: "Main content"),
                TypographyStyle(name: "Caption", size: 12, weight: "regular", usage: "Secondary info")
            ],
            spacing: SpacingSystem(baseUnit: 4, scale: [4, 8, 12, 16, 20, 24, 32]),
            borderRadius: BorderRadiusSystem(small: 6, medium: 10, large: 14),
            components: nil
        )
    }
}

/// A named color in the design system
struct DesignColor: Codable, Identifiable, Hashable {
    var id: String { name }
    var name: String
    var hex: String
    var usage: String?

    /// SwiftUI Color from hex value
    var color: Color {
        Color(hex: hex)
    }
}

/// A typography style definition
struct TypographyStyle: Codable, Identifiable, Hashable {
    var id: String { name }
    var name: String
    var size: Int
    var weight: String
    var usage: String?
    var font: String?

    /// SwiftUI Font from style
    var swiftUIFont: Font {
        let fontWeight: Font.Weight = switch weight {
        case "bold": .bold
        case "semibold": .semibold
        case "medium": .medium
        case "light": .light
        default: .regular
        }

        if let fontName = font {
            return .custom(fontName, size: CGFloat(size)).weight(fontWeight)
        }
        return .system(size: CGFloat(size), weight: fontWeight)
    }
}

/// Spacing scale system
struct SpacingSystem: Codable, Hashable {
    var baseUnit: Int
    var scale: [Int]

    enum CodingKeys: String, CodingKey {
        case baseUnit = "base_unit"
        case scale
    }
}

/// Border radius system
struct BorderRadiusSystem: Codable, Hashable {
    var small: Int
    var medium: Int
    var large: Int
}

/// A component style definition
struct ComponentStyle: Codable, Identifiable, Hashable {
    var id: String { name }
    var name: String
    var description: String?
    var properties: [String: String]?
}

// MARK: - Color Extension

extension Color {
    /// Creates a Color from a hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b, a: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (r, g, b, a) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17, 255)
        case 6: // RGB (24-bit)
            (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        case 8: // ARGB (32-bit)
            (r, g, b, a) = (int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF, int >> 24)
        default:
            (r, g, b, a) = (0, 0, 0, 255)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
