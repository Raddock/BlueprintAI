//
//  Theme.swift
//  Blueprint AI
//
//  Color and styling constants matching the design system
//

import SwiftUI

/// App-wide color constants
enum Theme {
    // MARK: - Sidebar Colors (Dark)
    static let sidebarBackground = Color(hex: "#1C1C1E")
    static let sidebarHover = Color(hex: "#2C2C2E")
    static let sidebarSelected = Color(hex: "#0A84FF").opacity(0.15)
    static let sidebarText = Color.white
    static let sidebarTextSecondary = Color.white.opacity(0.6)

    // MARK: - Content Colors (Light)
    static let contentBackground = Color(hex: "#F5F5F7")
    static let surface = Color.white
    static let border = Color(hex: "#D2D2D7")
    static let borderLight = Color(hex: "#E5E5EA")

    // MARK: - Chat Panel Colors (Dark)
    static let chatBackground = Color(hex: "#1C1C1E")
    static let chatSurface = Color(hex: "#2C2C2E")
    static let chatBorder = Color(hex: "#3A3A3C")
    static let chatInput = Color(hex: "#3A3A3C")

    // MARK: - Semantic Colors
    static let primary = Color(hex: "#0A84FF")
    static let success = Color(hex: "#34C759")
    static let warning = Color(hex: "#FF9500")
    static let danger = Color(hex: "#FF3B30")
    static let purple = Color(hex: "#AF52DE")

    // MARK: - Light Tints
    static let primaryLight = Color(hex: "#E8F4FF")
    static let successLight = Color(hex: "#E8F9ED")
    static let warningLight = Color(hex: "#FFF5E6")
    static let dangerLight = Color(hex: "#FFE5E4")
    static let purpleLight = Color(hex: "#F5E6FB")

    // MARK: - Text Colors
    static let textPrimary = Color(hex: "#1C1C1E")
    static let textSecondary = Color(hex: "#8E8E93")

    // MARK: - Dimensions
    static let sidebarWidth: CGFloat = 220
    static let chatPanelWidth: CGFloat = 420
    static let chatPanelCollapsedWidth: CGFloat = 48

    // MARK: - Spacing
    static let spacingXS: CGFloat = 4
    static let spacingSM: CGFloat = 8
    static let spacingMD: CGFloat = 12
    static let spacingLG: CGFloat = 16
    static let spacingXL: CGFloat = 20
    static let spacing2XL: CGFloat = 24
    static let spacing3XL: CGFloat = 32

    // MARK: - Border Radius
    static let radiusSM: CGFloat = 6
    static let radiusMD: CGFloat = 10
    static let radiusLG: CGFloat = 14
}

// MARK: - Status Badge Colors

extension FeatureStatus {
    var backgroundColor: Color {
        switch self {
        case .draft: return Theme.warningLight
        case .design: return Theme.purpleLight
        case .ready: return Theme.successLight
        }
    }

    var foregroundColor: Color {
        switch self {
        case .draft: return Theme.warning
        case .design: return Theme.purple
        case .ready: return Theme.success
        }
    }
}

extension StoryStatus {
    var badgeColor: Color {
        switch self {
        case .notStarted: return Theme.textSecondary
        case .inProgress: return Theme.warning
        case .devComplete: return Theme.primary
        case .codeReview: return Theme.purple
        case .done: return Theme.success
        }
    }
}
