# Blueprint AI — Architecture

## System Overview

Blueprint AI is a read-only BMAD project viewer. It reads project files and displays them visually without modifying anything.

```
┌─────────────────────────────────────────────────────────────────┐
│                      Blueprint AI App                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐      │
│  │   SwiftUI    │◄───│   Manifest   │◄───│    BMAD      │      │
│  │    Views     │    │    Store     │    │ FileReader   │      │
│  └──────────────┘    └──────────────┘    └──────────────┘      │
│                             │                    │              │
│                             │                    │              │
│                             ▼                    ▼              │
│                      ┌──────────────┐    ┌──────────────┐      │
│                      │   Markdown   │    │    YAML      │      │
│                      │    Parser    │    │   Decoder    │      │
│                      └──────────────┘    └──────────────┘      │
│                             │                    │              │
└─────────────────────────────│────────────────────│──────────────┘
                              │                    │
                              ▼                    ▼
                     ┌─────────────────────────────────────┐
                     │         BMAD Project Folder         │
                     │                                     │
                     │  bmad/config.yaml                   │
                     │  docs/bmm-workflow-status.yaml      │
                     │  docs/sprint-status.yaml            │
                     │  FEATURES.md                        │
                     │  docs/research/*.md                 │
                     │  mockups/*                          │
                     └─────────────────────────────────────┘
```

---

## Data Flow

```
READ ONLY — App never writes to project files

1. User opens project folder
2. BMADFileReader reads bmad/config.yaml
3. Config provides paths to other BMAD files
4. BMADFileReader loads workflow status, sprint status
5. ManifestStore aggregates all data
6. SwiftUI Views observe ManifestStore and update
```

---

## Key Components

### ManifestStore (`Services/ManifestStore.swift`)

The central data store that holds all loaded project data.

```swift
@Observable
final class ManifestStore {
    // Project data from BMAD files
    var project: Project
    var bmadConfig: BMADConfig?
    var workflowStatus: WorkflowStatus?
    var sprintStatus: SprintStatus?
    var features: [Feature]
    var stories: [Story]

    // Computed properties
    var currentPhase: Int
    var hasSprintPlanning: Bool
    var workflowCompletionPercentage: Double

    // Load project from folder
    func load(from url: URL) throws
}
```

### BMADFileReader (`Services/BMADFileReader.swift`)

Reads and parses BMAD project files.

```swift
final class BMADFileReader {
    // Config-based loading
    func readConfig(from projectURL: URL) -> BMADConfig
    func loadProjectData(from projectURL: URL) -> BMADProjectData
    func readWorkflowStatus(from projectURL: URL, config: BMADConfig) -> WorkflowStatus?
    func readSprintStatus(from projectURL: URL, config: BMADConfig) -> SprintStatus?

    // File scanning
    func listDocuments(from projectURL: URL) -> [BMADDocument]
    func listResearchFiles(from projectURL: URL) -> [ResearchFile]
    func listMockups(from projectURL: URL) -> [MockupFile]

    // Detection
    func isBMADProject(at projectURL: URL) -> Bool
}
```

### BMADConfig (`Models/BMADConfig.swift`)

Model for `bmad/config.yaml` structure.

```swift
struct BMADConfig: Codable {
    var projectName: String
    var projectType: String
    var projectLevel: Int
    var outputFolder: String
    var bmm: BMMConfig?
    var paths: PathConfig?

    // Path resolution
    func workflowStatusPath(relativeTo projectURL: URL) -> URL
    func sprintStatusPath(relativeTo projectURL: URL) -> URL
    func docsPath(relativeTo projectURL: URL) -> URL
    func storiesPath(relativeTo projectURL: URL) -> URL
}
```

### MarkdownParser (`Services/MarkdownParser.swift`)

Parses markdown files to extract structured data.

```swift
final class MarkdownParser {
    func parseFeatures(from content: String, sourceFile: String) -> [ParsedFeature]
    func convertToFeatures(_ parsed: [ParsedFeature]) -> [Feature]
}
```

---

## Data Models

### Core Entities

```
Project
├── name, type, phase
├── BMADConfig (from bmad/config.yaml)
├── WorkflowStatus (from bmm-workflow-status.yaml)
├── SprintStatus (from sprint-status.yaml)
├── Features[] (from FEATURES.md or PRD)
└── Stories[] (from sprint-status.yaml)
```

### BMAD File Mapping

| Model | Source File |
|-------|-------------|
| `BMADConfig` | `bmad/config.yaml` |
| `WorkflowStatus` | `docs/bmm-workflow-status.yaml` |
| `SprintStatus` | `docs/sprint-status.yaml` |
| `Feature` | `FEATURES.md` or `docs/prd-*.md` |
| `Story` | Embedded in `sprint-status.yaml` |
| `ResearchFile` | Scanned from `docs/research/` |
| `MockupFile` | Scanned from `mockups/` |

---

## View Architecture

### Navigation Structure

```
SidebarView (NavItem selection)
    │
    ├── Dashboard → DashboardView
    │       └── Phase tracker, stats, recommendations
    │
    ├── Research → ResearchView
    │       └── Scans docs/research/, shows PRD/briefs
    │
    ├── Features → FeaturesView
    │       └── Grid of feature cards from FEATURES.md
    │
    ├── Design System → DesignSystemView
    │       └── Scans mockups/ folder
    │
    └── Stories → StoriesView
            └── Kanban from sprint-status.yaml
```

### View-Model Binding

All views observe `ManifestStore` via SwiftUI's `@Environment`:

```swift
struct StoriesView: View {
    @Environment(ManifestStore.self) private var store

    var body: some View {
        if !store.hasSprintPlanning {
            noSprintPlanningState  // Shows helpful message
        } else {
            kanbanBoard  // Shows stories
        }
    }
}
```

---

## BMAD File Formats

### bmad/config.yaml

```yaml
project_name: "Blueprint AI"
project_type: "desktop-app"
project_level: 2
output_folder: "docs"

bmm:
  workflow_status_file: "docs/bmm-workflow-status.yaml"
  sprint_status_file: "docs/sprint-status.yaml"

paths:
  docs: "docs"
  stories: "docs/stories"
  tests: "tests"
```

### docs/bmm-workflow-status.yaml

```yaml
project_name: "Blueprint AI"
workflow_status:
  - name: product-brief
    phase: 1
    status: "docs/product-brief-*.md"  # Path = complete
  - name: prd
    phase: 2
    status: "docs/prd-*.md"
  - name: architecture
    phase: 3
    status: "docs/architecture-*.md"
  - name: sprint-planning
    phase: 4
    status: "docs/sprint-plan-*.md"
```

### docs/sprint-status.yaml

```yaml
current_sprint: 1
sprints:
  - sprint_number: 1
    name: "Foundation"
    stories:
      - id: "STORY-001"
        title: "Implement feature X"
        status: "done"  # not_started, in_progress, done
        points: 3
```

---

## Tech Stack

| Layer | Technology |
|-------|------------|
| UI | SwiftUI |
| State Management | Observable macro |
| YAML Parsing | Yams library |
| Markdown Parsing | Custom parser |
| File Access | FileManager |
| Persistent Access | Security-scoped bookmarks |

---

## Key Design Decisions

### 1. Read-Only Architecture

The app never writes to project files. Benefits:
- No data corruption risk
- No conflict with Claude Code modifications
- Simple mental model for users
- BMAD workflows remain the single source of truth

### 2. Config-Based Paths

All file paths come from `bmad/config.yaml` rather than being hardcoded:
- Supports different BMAD project structures
- Allows custom folder organization
- Future-proof for BMAD evolution

### 3. Graceful Degradation

When files don't exist, the app shows helpful guidance:
- "Sprint Planning Not Complete" with workflow progress
- "No Project Open" with open button
- Empty states explain what to do next

### 4. Dynamic Folder Scanning

Research and mockup views scan folders on demand:
- No manifest required for these files
- Automatically discovers new files
- Refresh button to re-scan

### 5. Security-Scoped Bookmarks

For sandboxed macOS app:
- Save bookmarks when user selects folder
- Restore access on next launch
- Graceful handling when folder moves/deletes
