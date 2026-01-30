//
//  OnboardingView.swift
//  Blueprint AI
//
//  First run onboarding wizard
//

import SwiftUI

/// Multi-step onboarding wizard for first launch
struct OnboardingView: View {
    @State private var currentStep = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.dismiss) private var dismiss

    /// Callback for when onboarding completes with an action
    var onComplete: ((OnboardingAction) -> Void)?

    let steps = ["Welcome", "Claude Code", "Ready"]

    var body: some View {
        VStack(spacing: Theme.spacing2XL) {
            // Progress indicator
            progressIndicator

            // Step content
            Group {
                switch currentStep {
                case 0: WelcomeStepView()
                case 1: ClaudeCodeStepView()
                case 2: ReadyStepView()
                default: EmptyView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Navigation buttons
            navigationButtons
        }
        .padding(Theme.spacing2XL)
        .frame(width: 520, height: 500)
        .background(Theme.contentBackground)
    }

    // MARK: - Progress Indicator

    private var progressIndicator: some View {
        HStack(spacing: Theme.spacingSM) {
            ForEach(0..<steps.count, id: \.self) { index in
                Circle()
                    .fill(index <= currentStep ? Theme.primary : Theme.textSecondary.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
    }

    // MARK: - Navigation Buttons

    private var navigationButtons: some View {
        HStack {
            if currentStep > 0 {
                Button("Back") {
                    withAnimation {
                        currentStep -= 1
                    }
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            if currentStep < steps.count - 1 {
                Button("Continue") {
                    withAnimation {
                        currentStep += 1
                    }
                }
                .buttonStyle(.borderedProminent)
            } else {
                // Final step - open a project
                Button("Open Project") {
                    completeOnboarding(with: .openExisting)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func completeOnboarding(with action: OnboardingAction) {
        hasCompletedOnboarding = true
        dismiss()
        onComplete?(action)
    }
}

// MARK: - Onboarding Action

enum OnboardingAction {
    case openExisting
}

// MARK: - Welcome Step

struct WelcomeStepView: View {
    var body: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "building.columns.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.primary)

            Text("Welcome to Blueprint AI")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.textPrimary)

            Text("Visual dashboard for BMAD projects.\nView features, track sprints, and monitor\nyour Claude Code development progress.")
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(4)

            Spacer()

            // Feature highlights
            VStack(alignment: .leading, spacing: Theme.spacingMD) {
                featureRow(icon: "doc.text.magnifyingglass", text: "Read BMAD workflow documents")
                featureRow(icon: "rectangle.3.group.fill", text: "Visual feature cards and kanban boards")
                featureRow(icon: "chart.bar.fill", text: "Track sprint progress and metrics")
            }
            .padding(.horizontal, Theme.spacing2XL)
        }
        .padding(.top, Theme.spacingLG)
    }

    private func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: Theme.spacingMD) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(Theme.primary)
                .frame(width: 24)

            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textPrimary)
        }
    }
}

// MARK: - Claude Code Step

struct ClaudeCodeStepView: View {
    @State private var status: ClaudeCodeStatus = .notFound
    @State private var isDetecting: Bool = true

    private let service = ClaudeCodeService.shared

    var body: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "terminal.fill")
                .font(.system(size: 48))
                .foregroundStyle(status.isInstalled ? Theme.success : Theme.warning)

            Text("Claude Code Integration")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            Text("Blueprint AI can launch your projects\ndirectly in Claude Code.")
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.textSecondary)

            Spacer()

            // Detection Result
            VStack(spacing: Theme.spacingMD) {
                if isDetecting {
                    HStack(spacing: Theme.spacingSM) {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Detecting Claude Code...")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textSecondary)
                    }
                } else if status.isInstalled {
                    VStack(spacing: Theme.spacingSM) {
                        HStack(spacing: Theme.spacingSM) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Theme.success)
                            Text("Claude Code Found")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                        }

                        Text(status.displayText)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(Theme.spacingMD)
                    .background(Theme.successLight)
                    .cornerRadius(Theme.radiusMD)
                } else {
                    VStack(spacing: Theme.spacingMD) {
                        HStack(spacing: Theme.spacingSM) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(Theme.warning)
                            Text("Claude Code Not Found")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                        }

                        Text("You can still use Blueprint AI to plan projects.\nInstall Claude Code later to enable direct launching.")
                            .font(.system(size: 12))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Theme.textSecondary)

                        Button("Install Claude Code") {
                            service.openInstallationPage()
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(Theme.spacingMD)
                    .background(Theme.warningLight)
                    .cornerRadius(Theme.radiusMD)
                }
            }
            .frame(maxWidth: 350)

            Spacer()

            Button("Re-detect") {
                detectClaudeCode()
            }
            .buttonStyle(.bordered)
            .disabled(isDetecting)
        }
        .padding(.top, Theme.spacingLG)
        .onAppear {
            detectClaudeCode()
        }
    }

    private func detectClaudeCode() {
        isDetecting = true
        DispatchQueue.global(qos: .userInitiated).async {
            let result = service.detect()
            DispatchQueue.main.async {
                status = result
                isDetecting = false
            }
        }
    }
}

// MARK: - Ready Step

struct ReadyStepView: View {
    var body: some View {
        VStack(spacing: Theme.spacingLG) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.success)

            Text("You're All Set!")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.textPrimary)

            Text("Blueprint AI is ready to visualize\nyour BMAD project.")
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.textSecondary)

            Spacer()

            // Next step info
            VStack(alignment: .leading, spacing: Theme.spacingMD) {
                Text("Get Started")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)

                HStack(spacing: Theme.spacingMD) {
                    Image(systemName: "folder.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Theme.primary)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Open a Project")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)

                        Text("Select a folder containing BMAD documents or a blueprint.yaml file")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(Theme.spacingSM)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surface)
                .cornerRadius(Theme.radiusSM)
            }
            .padding(.horizontal, Theme.spacing2XL)

            Spacer()
        }
        .padding(.top, Theme.spacingLG)
    }
}

#Preview {
    OnboardingView()
}
