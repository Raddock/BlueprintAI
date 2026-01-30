//
//  SidebarView.swift
//  Blueprint AI
//
//  Navigation sidebar with project info and nav items
//

import SwiftUI

/// Navigation items for the sidebar
enum NavItem: String, CaseIterable, Identifiable {
    case dashboard
    case research
    case features
    case architecture
    case designSystem
    case stories

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .research: return "Research"
        case .features: return "Features"
        case .architecture: return "Architecture"
        case .designSystem: return "Design System"
        case .stories: return "Stories"
        }
    }

    var icon: String {
        switch self {
        case .dashboard: return "square.grid.2x2"
        case .research: return "doc.text.magnifyingglass"
        case .features: return "diamond"
        case .architecture: return "cpu"
        case .designSystem: return "paintpalette"
        case .stories: return "list.bullet.rectangle"
        }
    }

    var section: NavSection {
        switch self {
        case .dashboard, .research, .features:
            return .planning
        case .architecture:
            return .architecture
        case .designSystem:
            return .designSystem
        case .stories:
            return .implementation
        }
    }
}

/// Sidebar navigation sections
enum NavSection: String, CaseIterable {
    case planning = "PLANNING"
    case architecture = "ARCHITECTURE"
    case designSystem = "DESIGN SYSTEM"
    case implementation = "IMPLEMENTATION"

    var items: [NavItem] {
        NavItem.allCases.filter { $0.section == self }
    }
}

/// Main sidebar view
struct SidebarView: View {
    @Binding var selection: NavItem
    @Environment(ManifestStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // App Header
            appHeader

            Divider()
                .background(Theme.chatBorder)

            // Project Info
            projectInfo

            Divider()
                .background(Theme.chatBorder)
                .padding(.vertical, Theme.spacingSM)

            // Navigation
            navigationList

            Spacer()
        }
        .frame(width: Theme.sidebarWidth)
        .background(Theme.sidebarBackground)
    }

    // MARK: - App Header

    private var appHeader: some View {
        HStack(spacing: Theme.spacingSM) {
            Image(systemName: "building.columns.fill")
                .font(.system(size: 20))
                .foregroundStyle(Theme.primary)

            Text("Blueprint AI")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.sidebarText)
        }
        .padding(.horizontal, Theme.spacingLG)
        .padding(.vertical, Theme.spacingMD)
    }

    // MARK: - Project Info

    private var projectInfo: some View {
        VStack(alignment: .leading, spacing: Theme.spacingXS) {
            Text(store.project.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.sidebarText)

            Text("\(store.project.type.displayName) · \(store.project.phase.displayName) Phase")
                .font(.system(size: 11))
                .foregroundStyle(Theme.sidebarTextSecondary)
        }
        .padding(.horizontal, Theme.spacingLG)
        .padding(.vertical, Theme.spacingMD)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    // MARK: - Navigation List

    private var navigationList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingLG) {
                ForEach(NavSection.allCases, id: \.self) { section in
                    navSection(section)
                }
            }
            .padding(.horizontal, Theme.spacingSM)
            .padding(.vertical, Theme.spacingMD)
        }
    }

    private func navSection(_ section: NavSection) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingXS) {
            // Section Header
            Text(section.rawValue)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.sidebarTextSecondary)
                .padding(.horizontal, Theme.spacingSM)
                .padding(.bottom, Theme.spacingXS)

            // Section Items
            ForEach(section.items) { item in
                navButton(item)
            }
        }
    }

    private func navButton(_ item: NavItem) -> some View {
        let isSelected = selection == item

        return Button {
            selection = item
        } label: {
            HStack(spacing: Theme.spacingSM) {
                Image(systemName: item.icon)
                    .font(.system(size: 14))
                    .frame(width: 20)

                Text(item.title)
                    .font(.system(size: 13))

                Spacer()

                // Badge for counts
                if let badge = badgeCount(for: item), badge > 0 {
                    Text("\(badge)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(isSelected ? Theme.primary : Theme.sidebarTextSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(isSelected ? Theme.primary.opacity(0.2) : Theme.sidebarHover)
                        )
                }
            }
            .foregroundStyle(isSelected ? Theme.primary : Theme.sidebarText)
            .padding(.horizontal, Theme.spacingSM)
            .padding(.vertical, Theme.spacingSM)
            .background(
                RoundedRectangle(cornerRadius: Theme.radiusSM)
                    .fill(isSelected ? Theme.sidebarSelected : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

    private func badgeCount(for item: NavItem) -> Int? {
        switch item {
        case .research: return store.research.count
        case .features: return store.features.count
        case .stories: return store.stories.count
        default: return nil
        }
    }
}

#Preview {
    SidebarView(selection: .constant(.dashboard))
        .environment(ManifestStore())
        .frame(height: 600)
}
