# Blueprint AI

A native macOS application for viewing BMAD (Business Method for AI-Driven Development) project status. Blueprint AI provides a visual dashboard for projects being developed with Claude Code using the BMAD methodology.

> **Codex auto-review:** After completing a feature or meaningful chunk of work, run a Codex review of the actual changes (`/codex:review`, or `/codex:adversarial-review` for performance-sensitive paths like capture, disk I/O, or Metal/GPU). Codex's findings must be critically evaluated, not rubber-stamped. Full procedure lives in the home-folder `~/.claude/CLAUDE.md`.

## Overview

Blueprint AI is a **read-only viewer** that reads BMAD project files and displays them visually. It does NOT modify any project files - all changes are made through Claude Code using BMAD workflows (`/product-brief`, `/prd`, `/architecture`, `/sprint-planning`, `/dev-story`, etc.).

## What It Does

- Opens any folder containing BMAD project files
- Reads `bmad/config.yaml` for project configuration
- Displays workflow progress from `docs/bmm-workflow-status.yaml`
- Shows sprint/story status from `docs/sprint-status.yaml`
- Parses features from `FEATURES.md` or PRD documents
- Scans `docs/research/` for research notes
- Scans `mockups/` folder for design files

## Tech Stack

- **Language:** Swift 5.9
- **UI Framework:** SwiftUI
- **Minimum macOS:** 14.0 (Sonoma)
- **YAML Parsing:** Yams library
- **Markdown Parsing:** Custom parser for BMAD documents

## Architecture

### Pattern
MVVM with Observable objects for reactive UI updates.

### Key Components

```
ManifestStore      → Loads BMAD project data, source of truth for UI
BMADFileReader     → Reads bmad/config.yaml, workflow status, sprint status
BMADConfig         → Model for bmad/config.yaml structure
MarkdownParser     → Parses FEATURES.md and other markdown files
```

### Data Flow

```
BMAD Project Files → BMADFileReader → ManifestStore → SwiftUI Views
       ↑                                                    ↓
  (Read Only)                                        (Display Only)
```

## Views

1. **Dashboard** — Project phase tracking, stats, recommended next BMAD workflows
2. **Research** — Scans `docs/research/` and shows product briefs, PRDs
3. **Features** — Parses and displays features from FEATURES.md or PRD
4. **Design System** — Scans `mockups/` folder for design files
5. **Stories** — Kanban board showing stories from `sprint-status.yaml`

## BMAD Integration

Blueprint AI reads these BMAD files:

| File | Purpose |
|------|---------|
| `bmad/config.yaml` | Project configuration and file paths |
| `docs/bmm-workflow-status.yaml` | Workflow phase completion status |
| `docs/sprint-status.yaml` | Sprint and story status (after /sprint-planning) |
| `FEATURES.md` or `docs/prd-*.md` | Feature definitions |
| `docs/research/*.md` | Research notes |
| `mockups/*` | Design mockups (PNG, JPG, PDF, HTML) |

## Project Structure

```
Blueprint AI/
├── Blueprint_AIApp.swift          # App entry point
├── ContentView.swift              # Main layout with sidebar
├── Models/
│   ├── Project.swift              # Root project model
│   ├── Feature.swift              # Feature with criteria
│   ├── Story.swift                # Story from sprint-status
│   ├── BMADConfig.swift           # BMAD config.yaml model
│   ├── WorkflowStatus.swift       # Workflow status model
│   └── SprintStatus.swift         # Sprint status model
├── Views/
│   ├── Sidebar/
│   │   └── SidebarView.swift
│   ├── Dashboard/
│   │   └── DashboardView.swift
│   ├── Features/
│   │   ├── FeaturesView.swift
│   │   └── FeatureDetailSheet.swift
│   ├── Stories/
│   │   ├── StoriesView.swift
│   │   └── StoryDetailSheet.swift
│   ├── Research/
│   │   └── ResearchView.swift
│   ├── DesignSystem/
│   │   └── DesignSystemView.swift
│   └── NewProject/
│       └── NewProjectView.swift
├── Services/
│   ├── ManifestStore.swift        # Main data store
│   ├── BMADFileReader.swift       # BMAD file parsing
│   └── MarkdownParser.swift       # Markdown parsing
└── Utilities/
    ├── Theme.swift                # Design tokens
    └── SecurityScopedBookmark.swift
```

## Conventions

### File Naming
- Views: `{Feature}View.swift` (e.g., `DashboardView.swift`)
- Models: `{Entity}.swift` (e.g., `Feature.swift`)
- Services: `{Name}Store.swift` or `{Name}Reader.swift`

### UI Conventions
- See `UI_CONVENTIONS.md` for design system
- Dark mode only (matches Claude Code aesthetic)
- SF Symbols for icons
- Follow Apple HIG for macOS

## Key Design Decisions

1. **Read-Only** — The app never writes to project files. All changes are made via Claude Code BMAD workflows.

2. **Config-Based Paths** — File paths come from `bmad/config.yaml`, not hardcoded.

3. **Graceful Degradation** — Shows helpful messages when BMAD files don't exist yet (e.g., "Run /sprint-planning to see stories").

4. **Dynamic Scanning** — Research and mockup views scan folders on demand rather than requiring manifest updates.

## Development Status

See `docs/sprint-status.yaml` for current sprint progress.
See `docs/bmm-workflow-status.yaml` for BMAD workflow completion.
