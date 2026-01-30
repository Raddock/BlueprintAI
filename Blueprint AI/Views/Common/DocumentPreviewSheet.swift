//
//  DocumentPreviewSheet.swift
//  Blueprint AI
//
//  In-app document preview for BMAD markdown files
//

import SwiftUI

/// Sheet view for previewing BMAD documents
struct DocumentPreviewSheet: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss
    @State private var content: String = ""
    @State private var isLoading = true
    @State private var loadError: String?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(url.lastPathComponent)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    Text(url.deletingLastPathComponent().lastPathComponent)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                HStack(spacing: Theme.spacingSM) {
                    Button {
                        NSWorkspace.shared.open(url)
                    } label: {
                        Label("Open in Editor", systemImage: "square.and.pencil")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.bordered)

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.escape, modifiers: [])
                }
            }
            .padding(Theme.spacingLG)
            .background(Theme.surface)

            Divider()

            // Content
            if isLoading {
                VStack {
                    Spacer()
                    ProgressView("Loading document...")
                    Spacer()
                }
            } else if let error = loadError {
                VStack(spacing: Theme.spacingMD) {
                    Spacer()
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundStyle(Theme.warning)

                    Text("Could not load document")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    Text(error)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .padding(Theme.spacingLG)
            } else {
                ScrollView {
                    Text(content)
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundStyle(Theme.textPrimary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Theme.spacingLG)
                }
            }

            Divider()

            // Footer with Done button
            HStack {
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return)
            }
            .padding(Theme.spacingLG)
        }
        .frame(width: 800, height: 600)
        .background(Theme.contentBackground)
        .onAppear {
            loadContent()
        }
    }

    private func loadContent() {
        guard FileManager.default.fileExists(atPath: url.path) else {
            loadError = "File not found at: \(url.path)"
            isLoading = false
            return
        }

        do {
            content = try String(contentsOf: url, encoding: .utf8)
            isLoading = false
        } catch {
            loadError = error.localizedDescription
            isLoading = false
        }
    }
}

#Preview {
    DocumentPreviewSheet(url: URL(fileURLWithPath: "/tmp/test.md"))
}
