//
//  FeatureDetailSheet.swift
//  Blueprint AI
//
//  Detail sheet for viewing and editing a feature
//

import SwiftUI

struct FeatureDetailSheet: View {
    @Environment(ManifestStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let feature: Feature?
    let isNew: Bool

    @State private var title: String = ""
    @State private var userStory: String = ""
    @State private var status: FeatureStatus = .draft
    @State private var acceptanceCriteria: [AcceptanceCriterion] = []
    @State private var newCriterionText: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Header
            sheetHeader

            Divider()

            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingLG) {
                    // Title
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Title")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        TextField("Feature title", text: $title)
                            .textFieldStyle(.roundedBorder)
                    }

                    // Status
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Status")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        Picker("", selection: $status) {
                            ForEach(FeatureStatus.allCases, id: \.self) { s in
                                Text(s.displayName).tag(s)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                    }

                    // User Story
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("User Story")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        TextEditor(text: $userStory)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textPrimary)
                            .frame(height: 80)
                            .scrollContentBackground(.hidden)
                            .padding(Theme.spacingSM)
                            .background(Theme.surface)
                            .cornerRadius(Theme.radiusSM)
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.radiusSM)
                                    .stroke(Theme.border, lineWidth: 1)
                            )

                        Text("Format: As a [user], I want [action] so that [benefit]")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textSecondary)
                    }

                    // Acceptance Criteria
                    VStack(alignment: .leading, spacing: Theme.spacingSM) {
                        Text("Acceptance Criteria")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        VStack(spacing: Theme.spacingXS) {
                            ForEach(Array(acceptanceCriteria.enumerated()), id: \.element.id) { index, criterion in
                                criterionRow(index: index, criterion: criterion)
                            }
                        }

                        // Add new criterion
                        HStack {
                            TextField("Add acceptance criterion...", text: $newCriterionText)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit {
                                    addCriterion()
                                }

                            Button {
                                addCriterion()
                            } label: {
                                Image(systemName: "plus.circle.fill")
                            }
                            .buttonStyle(.borderless)
                            .disabled(newCriterionText.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }

                    // Linked Items (read-only for now)
                    if let feature = feature {
                        if !feature.researchLinks.isEmpty || !feature.storyLinks.isEmpty {
                            VStack(alignment: .leading, spacing: Theme.spacingSM) {
                                Text("Linked Items")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Theme.textPrimary)

                                HStack(spacing: Theme.spacingLG) {
                                    if !feature.researchLinks.isEmpty {
                                        Label("\(feature.researchLinks.count) Research Notes", systemImage: "doc.text")
                                    }
                                    if !feature.storyLinks.isEmpty {
                                        Label("\(feature.storyLinks.count) Stories", systemImage: "list.bullet")
                                    }
                                }
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textSecondary)
                            }
                        }
                    }
                }
                .padding(Theme.spacingLG)
            }

            Divider()

            // Footer
            sheetFooter
        }
        .frame(width: 500, height: 600)
        .background(Theme.contentBackground)
        .onAppear {
            loadFeature()
        }
    }

    // MARK: - Header

    private var sheetHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(isNew ? "New Feature" : "Edit Feature")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                if let feature = feature {
                    Text(feature.id)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Theme.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(Theme.spacingLG)
    }

    // MARK: - Footer

    private var sheetFooter: some View {
        HStack {
            if !isNew {
                Button("Delete", role: .destructive) {
                    deleteFeature()
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(.bordered)
            .keyboardShortcut(.escape)

            Button(isNew ? "Create" : "Save") {
                saveFeature()
            }
            .buttonStyle(.borderedProminent)
            .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            .keyboardShortcut(.return)
        }
        .padding(Theme.spacingLG)
    }

    // MARK: - Criterion Row

    private func criterionRow(index: Int, criterion: AcceptanceCriterion) -> some View {
        HStack(spacing: Theme.spacingSM) {
            Button {
                acceptanceCriteria[index].done.toggle()
            } label: {
                Image(systemName: criterion.done ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(criterion.done ? Theme.success : Theme.textSecondary)
            }
            .buttonStyle(.plain)

            Text(criterion.text)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textPrimary)
                .strikethrough(criterion.done, color: Theme.textSecondary)

            Spacer()

            Button {
                acceptanceCriteria.remove(at: index)
            } label: {
                Image(systemName: "minus.circle")
                    .foregroundStyle(Theme.danger)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, Theme.spacingXS)
    }

    // MARK: - Actions

    private func loadFeature() {
        if let feature = feature {
            title = feature.title
            userStory = feature.userStory
            status = feature.status
            acceptanceCriteria = feature.acceptanceCriteria
        }
    }

    private func addCriterion() {
        let text = newCriterionText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }

        let newCriterion = AcceptanceCriterion(
            id: "ac_\(UUID().uuidString.prefix(8))",
            text: text,
            done: false
        )
        acceptanceCriteria.append(newCriterion)
        newCriterionText = ""
    }

    private func saveFeature() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }

        if isNew {
            // Create new feature
            let newFeature = Feature(
                id: "feat_\(String(format: "%03d", store.features.count + 1))",
                title: trimmedTitle,
                status: status,
                userStory: userStory,
                sourceFile: nil,
                sourceLine: nil,
                acceptanceCriteria: acceptanceCriteria,
                mockups: [],
                researchLinks: [],
                storyLinks: []
            )
            store.features.append(newFeature)
        } else if let feature = feature, let index = store.features.firstIndex(where: { $0.id == feature.id }) {
            // Update existing feature
            store.features[index].title = trimmedTitle
            store.features[index].userStory = userStory
            store.features[index].status = status
            store.features[index].acceptanceCriteria = acceptanceCriteria
        }

        dismiss()
    }

    private func deleteFeature() {
        if let feature = feature {
            store.features.removeAll { $0.id == feature.id }
        }
        dismiss()
    }
}

#Preview {
    FeatureDetailSheet(feature: nil, isNew: true)
        .environment(ManifestStore())
}
