//
//  SettingsView.swift
//  Blueprint AI
//
//  Settings window for the read-only viewer
//

import SwiftUI

/// Simple settings view for the read-only viewer
struct SettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingLG) {
            Text("Settings")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            GroupBox {
                VStack(alignment: .leading, spacing: Theme.spacingMD) {
                    Text("Blueprint AI is a read-only viewer for BMAD projects.")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textPrimary)

                    Text("Open any folder containing BMAD documents to visualize your project's features, sprints, and progress.")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)

                    Divider()

                    HStack {
                        Text("Version")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text("1.0.0")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(Theme.spacingSM)
            }

            Spacer()
        }
        .padding(Theme.spacing2XL)
        .frame(width: 400, height: 250)
        .background(Theme.contentBackground)
    }
}

#Preview {
    SettingsView()
}
