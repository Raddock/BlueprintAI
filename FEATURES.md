# Blueprint AI — Features

Blueprint AI is a read-only viewer for BMAD projects. It displays project status visually without modifying any files.

## Feature Overview

| ID | Feature | Status | Description |
|----|---------|--------|-------------|
| F-001 | Dashboard | Done | Project overview with phase tracker and stats |
| F-002 | Research View | Done | Display research notes and BMAD documents |
| F-003 | Features View | Done | Display features from FEATURES.md or PRD |
| F-004 | Design System View | Done | Display mockups from project folder |
| F-005 | Stories View | Done | Kanban board from sprint-status.yaml |
| F-006 | Project Loading | Done | Open and load BMAD projects |

---

## F-001: Dashboard

**Status:** Done

### User Story
"As a user, I want to see my BMAD project's status at a glance, so I know what phase I'm in and what workflow to run next."

### Description
The dashboard displays project health, BMAD workflow progress, and statistics. It helps users understand where they are in the BMAD process.

### Implemented Features
- [x] Displays project name and type
- [x] Shows phase tracker (Discovery → Requirements → Design → Architecture → Stories)
- [x] Indicates current phase based on workflow status
- [x] Shows stats: features defined, mockups count, stories count
- [x] "What's Next" section with recommended BMAD workflows
- [x] Empty state when no project is open

### Data Sources
- `bmad/config.yaml` for project name and type
- `docs/bmm-workflow-status.yaml` for phase completion
- Aggregated counts from features and stories

---

## F-002: Research View

**Status:** Done

### User Story
"As a user, I want to view my research notes and BMAD planning documents, so I can review the context for my project."

### Description
Scans the project folder for research notes, product briefs, and PRDs. Displays them in a list with the ability to view content.

### Implemented Features
- [x] Scans `docs/research/` for markdown files
- [x] Identifies product briefs and PRDs in `docs/`
- [x] Displays file list with title, date, excerpt
- [x] Filter by document type
- [x] Click to view full content
- [x] Open in external editor button
- [x] Refresh button to re-scan

### Data Sources
- `docs/research/*.md` files
- `docs/product-brief-*.md` files
- `docs/prd-*.md` files

---

## F-003: Features View

**Status:** Done

### User Story
"As a user, I want to see my planned features as visual cards, so I can understand the scope of my project."

### Description
Parses FEATURES.md or PRD documents and displays features as cards with their user stories and acceptance criteria.

### Implemented Features
- [x] Parses features from FEATURES.md
- [x] Falls back to PRD if no FEATURES.md
- [x] Displays feature cards in grid layout
- [x] Shows status badge (Draft, Design, Ready)
- [x] Displays user story text
- [x] Lists acceptance criteria with checkboxes (read-only)
- [x] Shows linked counts: research, mockups, stories
- [x] Filter features by status
- [x] Click card for detail view

### Data Sources
- `FEATURES.md` in project root
- `docs/prd-*.md` as fallback

---

## F-004: Design System View

**Status:** Done

### User Story
"As a user, I want to view my design mockups in one place, so I can reference them during development."

### Description
Scans the mockups folder for design files (PNG, JPG, PDF, HTML) and displays them in a table with preview capability.

### Implemented Features
- [x] Scans configurable mockups folder (default: `mockups/`)
- [x] Lists files with type badges
- [x] Preview images in-app
- [x] Preview HTML source
- [x] Open in external app (Preview, browser)
- [x] Change folder button
- [x] Refresh button to re-scan
- [x] Empty state guidance

### Data Sources
- `mockups/` folder (configurable)
- Supports: PNG, JPG, JPEG, PDF, HTML

---

## F-005: Stories View (Kanban)

**Status:** Done

### User Story
"As a user, I want to see my stories in a Kanban board, so I can track implementation progress."

### Description
Displays stories from sprint-status.yaml in Kanban columns. Shows helpful message if sprint planning hasn't been completed.

### Implemented Features
- [x] Four columns: Not Started, In Progress, Dev Complete, Done
- [x] Story cards show: ID, title, points
- [x] Click card for story detail
- [x] Shows story counts per column
- [x] Shows total points summary
- [x] "Sprint Planning Not Complete" state with workflow progress
- [x] No project state with guidance

### Data Sources
- `docs/sprint-status.yaml` for stories and status

### Notes
- Read-only: Drag-and-drop is not implemented
- Story status changes are made via Claude Code `/dev-story` or `/sm` workflows

---

## F-006: Project Loading

**Status:** Done

### User Story
"As a user, I want to open any BMAD project folder, so I can view its status in Blueprint AI."

### Description
Handles opening project folders, reading BMAD configuration, and restoring the last opened project on launch.

### Implemented Features
- [x] Open folder dialog
- [x] Validates BMAD project (checks for bmad/config.yaml or BMAD docs)
- [x] Project preview before opening
- [x] Security-scoped bookmarks for sandbox compliance
- [x] Restores last opened project on launch
- [x] Recent projects list
- [x] Onboarding for first-time users

### Data Sources
- `bmad/config.yaml` for project configuration
- Uses paths from config to find other BMAD files

---

## Removed Features

These features were part of the original design but removed when the app became a read-only viewer:

| Feature | Reason |
|---------|--------|
| Chat Panel (BMAD Agents) | AI chat moved to Claude Code with BMAD workflows |
| Export Engine | No exports needed - files already in correct format |
| Import View | No imports needed - app reads files directly |
| Markdown Editor | Editing done in external tools or Claude Code |
| Drag-and-Drop Stories | Status changes made via Claude Code |
| File Watcher | Not needed for read-only viewer |
| API Key Settings | No API integration |

---

## Future Considerations

- ~~**Auto-Refresh** — Watch for file changes and update views automatically~~ ✓ Implemented
- **Quick Launch Claude Code** — Open terminal with Claude Code in project folder
- **Workflow Guidance** — Suggest specific BMAD commands based on project state
