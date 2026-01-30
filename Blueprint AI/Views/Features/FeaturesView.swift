//
//  FeaturesView.swift
//  Blueprint AI
//
//  Features grid view with feature cards
//

import SwiftUI

struct FeaturesView: View {
    @Environment(ManifestStore.self) private var store
    @State private var showAddFeature = false
    @State private var selectedFeature: Feature? = nil
    @State private var filterStatus: FeatureStatus? = nil

    var body: some View {
        Group {
            if !store.hasProject {
                noProjectState
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.spacing2XL) {
                        header

                        if filteredFeatures.isEmpty {
                            emptyState
                        } else {
                            featuresGrid
                        }
                    }
                    .padding(Theme.spacing2XL)
                }
            }
        }
        .background(Theme.contentBackground)
        .sheet(isPresented: $showAddFeature) {
            FeatureDetailSheet(feature: nil, isNew: true)
                .environment(store)
        }
        .sheet(item: $selectedFeature) { feature in
            FeatureDetailSheet(feature: feature, isNew: false)
                .environment(store)
        }
    }

    // MARK: - No Project State

    private var noProjectState: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))

            Text("No Project Open")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            Text("Open a project to view and manage features.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var filteredFeatures: [Feature] {
        if let status = filterStatus {
            return store.features.filter { $0.status == status }
        }
        return store.features
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.spacingXS) {
                Text("Features")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text("Define what your app does for users")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            HStack(spacing: Theme.spacingMD) {
                // Filter
                Menu {
                    Button("All Features") { filterStatus = nil }
                    Divider()
                    ForEach(FeatureStatus.allCases, id: \.self) { status in
                        Button(status.displayName) { filterStatus = status }
                    }
                } label: {
                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 13))
                }
                .menuStyle(.borderlessButton)

                Button {
                    showAddFeature = true
                } label: {
                    Label("Add Feature", systemImage: "plus")
                        .font(.system(size: 13))
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    // MARK: - Features Grid

    private var featuresGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: Theme.spacingLG),
            GridItem(.flexible(), spacing: Theme.spacingLG)
        ], spacing: Theme.spacingLG) {
            ForEach(filteredFeatures) { feature in
                FeatureCardView(feature: feature) {
                    selectedFeature = feature
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "diamond")
                .font(.system(size: 48))
                .foregroundStyle(Theme.textSecondary)

            Text("No features yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            Text("Add your first feature to start planning")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)

            Button {
                showAddFeature = true
            } label: {
                Label("Add Feature", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
}

// MARK: - Feature Card

struct FeatureCardView: View {
    let feature: Feature
    let onTap: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Theme.spacingMD) {
                // Header
                HStack {
                    // Mockup thumbnail placeholder
                    RoundedRectangle(cornerRadius: Theme.radiusSM)
                        .fill(Theme.borderLight)
                        .frame(width: 60, height: 60)
                        .overlay {
                            if feature.mockups.isEmpty {
                                Image(systemName: "photo")
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }

                    VStack(alignment: .leading, spacing: Theme.spacingXS) {
                        Text(feature.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)

                        statusBadge
                    }

                    Spacer()
                }

                // User Story
                if !feature.userStory.isEmpty {
                    Text(feature.userStory)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                        .italic()
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                // Acceptance Criteria
                if !feature.acceptanceCriteria.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.spacingXS) {
                        ForEach(feature.acceptanceCriteria.prefix(3)) { criterion in
                            HStack(spacing: Theme.spacingSM) {
                                Image(systemName: criterion.done ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 12))
                                    .foregroundStyle(criterion.done ? Theme.success : Theme.textSecondary)

                                Text(criterion.text)
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.textSecondary)
                                    .lineLimit(1)
                            }
                        }

                        if feature.acceptanceCriteria.count > 3 {
                            Text("+\(feature.acceptanceCriteria.count - 3) more")
                                .font(.system(size: 10))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }

                // Footer
                HStack(spacing: Theme.spacingMD) {
                    Label("\(feature.researchLinks.count)", systemImage: "doc.text")
                    Label("\(feature.mockups.count)", systemImage: "photo")
                    Label("\(feature.storyLinks.count)", systemImage: "list.bullet")
                }
                .font(.system(size: 10))
                .foregroundStyle(Theme.textSecondary)
            }
            .padding(Theme.spacingLG)
            .background(Theme.surface)
            .cornerRadius(Theme.radiusMD)
            .shadow(color: .black.opacity(isHovered ? 0.12 : 0.05), radius: isHovered ? 8 : 2, y: isHovered ? 4 : 1)
            .scaleEffect(isHovered ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }

    private var statusBadge: some View {
        Text(feature.status.displayName)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(feature.status.foregroundColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(feature.status.backgroundColor)
            .cornerRadius(Theme.radiusSM)
    }
}

#Preview {
    FeaturesView()
        .environment(ManifestStore())
        .frame(width: 800, height: 600)
}
