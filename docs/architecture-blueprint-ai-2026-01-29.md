# System Architecture: Blueprint AI

**Date:** 2026-01-29
**Architect:** Andrew Burwell
**Version:** 1.0
**Project Type:** desktop-app
**Project Level:** 2
**Status:** Draft

---

## Document Overview

This document defines the system architecture for Blueprint AI. It provides the technical blueprint for implementation, addressing all functional and non-functional requirements from the PRD.

**Related Documents:**
- Product Requirements Document: `docs/prd-blueprint-ai-2026-01-29.md`
- Product Brief: `docs/product-brief-blueprint-ai-2026-01-29.md`

---

## Executive Summary

Blueprint AI is a native macOS application that provides a visual interface for BMAD-based Claude Code projects. The architecture follows the MVVM pattern with @Observable for reactive state management. The app reads BMAD project files (YAML, Markdown) and renders them as visual dashboards, while story status changes write back to sprint-status.yaml.

Key architectural decisions:
- **MVVM with @Observable** for reactive UI updates
- **Service layer abstraction** for file I/O operations
- **Async/await** for non-blocking file operations
- **Atomic writes** for data integrity
- **Parser abstraction** to handle format variations

---

## Architectural Drivers

These requirements heavily influence architectural decisions:

1. **NFR-002: UI Responsiveness** — File I/O must not block UI; requires async operations on background threads
2. **NFR-003: Data Integrity** — YAML writes must be atomic; requires write-to-temp-then-rename strategy
3. **NFR-004: Crash-Free Operation** — Malformed files must not crash app; requires defensive parsing with error handling
4. **NFR-008: BMAD Compatibility** — Must parse multiple BMAD file formats; requires flexible parser design

---

## System Overview

### High-Level Architecture

Blueprint AI follows a 4-layer MVVM architecture:

```
┌─────────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                           │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌───────────┐ │
│  │ DashboardView│ │ FeaturesView│ │ StoriesView │ │SettingsView│ │
│  └─────────────┘ └─────────────┘ └─────────────┘ └───────────┘ │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌───────────┐ │
│  │DesignSystem │ │ MockupsView │ │ ResearchView│ │ ExportView│ │
│  └─────────────┘ └─────────────┘ └─────────────┘ └───────────┘ │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      STATE LAYER                                │
│                   ┌──────────────────┐                          │
│                   │   ManifestStore  │                          │
│                   │   (@Observable)  │                          │
│                   │                  │                          │
│                   │ - project        │                          │
│                   │ - workflowStatus │                          │
│                   │ - sprintStatus   │                          │
│                   │ - features       │                          │
│                   │ - stories        │                          │
│                   │ - designSystem   │                          │
│                   │ - mockups        │                          │
│                   │ - research       │                          │
│                   └──────────────────┘                          │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     SERVICE LAYER                               │
│  ┌────────────────┐ ┌──────────────────┐ ┌──────────────────┐  │
│  │ BMADFileReader │ │SprintStatusWriter│ │  MarkdownParser  │  │
│  └────────────────┘ └──────────────────┘ └──────────────────┘  │
│  ┌────────────────┐ ┌──────────────────┐ ┌──────────────────┐  │
│  │DesignSystem    │ │  MockupScanner   │ │  ResearchWriter  │  │
│  │Parser          │ │                  │ │                  │  │
│  └────────────────┘ └──────────────────┘ └──────────────────┘  │
│  ┌────────────────┐                                            │
│  │  ExportEngine  │                                            │
│  └────────────────┘                                            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      DATA LAYER                                 │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐               │
│  │ YAML Files  │ │   Markdown  │ │Image/HTML   │               │
│  │             │ │   Files     │ │Mockups      │               │
│  └─────────────┘ └─────────────┘ └─────────────┘               │
│                                                                 │
│  bmad/config.yaml        docs/stories/*.md     mockups/*.png   │
│  docs/bmm-workflow-      docs/prd-*.md         mockups/*.html  │
│    status.yaml           docs/research-*.md                    │
│  docs/sprint-status.yaml UI_CONVENTIONS.md                     │
└─────────────────────────────────────────────────────────────────┘
```

### Architectural Pattern

**Pattern:** MVVM (Model-View-ViewModel) with @Observable

**Rationale:**
- SwiftUI's declarative UI paradigm naturally pairs with MVVM
- @Observable (macOS 14+) provides cleaner reactive bindings than ObservableObject
- Separation of concerns: Views render state, ManifestStore manages state, Services handle I/O
- Existing codebase already uses this pattern

**Trade-offs:**
- ✓ Gain: Clean separation, testable services, reactive UI updates
- ✗ Lose: Slightly more boilerplate than pure SwiftUI @State approach
- Decision: Benefits outweigh costs for app of this complexity

---

## Technology Stack

### Frontend (UI)

**Choice:** SwiftUI (macOS 14.0+)

**Rationale:**
- Native macOS framework for declarative UI
- Already committed in existing codebase
- Excellent support for dark mode, accessibility, and macOS conventions
- @Observable provides cleaner state management than Combine

**Trade-offs:**
- ✓ Gain: Native look and feel, excellent performance, less code than AppKit
- ✗ Lose: Less flexibility than AppKit for edge cases
- Decision: SwiftUI meets all requirements; no AppKit needed

### Backend (Logic)

**Choice:** Swift 5.9, async/await concurrency

**Rationale:**
- Native language for macOS
- async/await provides clean non-blocking I/O
- Strong typing catches errors at compile time
- Existing codebase uses Swift

**Trade-offs:**
- ✓ Gain: Type safety, performance, native integration
- ✗ Lose: Smaller ecosystem than cross-platform alternatives
- Decision: Native is appropriate for macOS-only app

### Data Persistence

**Choice:** File-based (YAML + Markdown), UserDefaults for preferences

**Rationale:**
- BMAD projects use YAML/Markdown files — must read/write these
- No database needed — all data lives in project files
- UserDefaults appropriate for app preferences (last project, settings)

**Trade-offs:**
- ✓ Gain: Direct BMAD compatibility, human-readable files
- ✗ Lose: No complex querying, no relationships
- Decision: File-based is required for BMAD integration

### Libraries

| Library | Purpose | Justification |
|---------|---------|---------------|
| **Yams** | YAML parsing/writing | Industry standard Swift YAML library; handles bmm-workflow-status.yaml, sprint-status.yaml, config.yaml |
| **swift-markdown** | Markdown parsing | Apple's official markdown parser; handles PRD, stories, research files |

### Infrastructure

**Choice:** Local-only, no cloud services

**Rationale:**
- No backend needed — reads local project files
- No API costs or dependencies
- Privacy: project data stays on user's machine

### Development & Deployment

| Aspect | Choice |
|--------|--------|
| **Version Control** | Git |
| **Build System** | Xcode 15+ |
| **Distribution** | Direct download initially, Mac App Store (future) |
| **Code Signing** | Developer ID for direct distribution |

---

## System Components

### Component 1: ManifestStore (Modify Existing)

**Purpose:** Central state container and coordination point for all project data

**Responsibilities:**
- Hold all project state as @Published properties
- Coordinate loading via BMADFileReader
- Coordinate writes via SprintStatusWriter, ResearchWriter
- Persist app preferences to UserDefaults

**Interfaces:**
```swift
@Observable
class ManifestStore {
    // State
    var project: Project?
    var workflowStatus: WorkflowStatus?
    var sprintStatus: SprintStatus?
    var features: [Feature]
    var stories: [Story]
    var designSystem: DesignSystem?
    var mockups: [MockupFile]
    var research: [ResearchNote]
    var isLoading: Bool
    var loadError: String?

    // Actions
    func loadProject(from url: URL) async throws
    func updateStoryStatus(_ storyId: String, to status: StoryStatus) async throws
    func saveResearchNote(_ note: ResearchNote) async throws
    func refresh() async throws
}
```

**Dependencies:** BMADFileReader, SprintStatusWriter, ResearchWriter

**FRs Addressed:** FR-001, FR-002, FR-020

---

### Component 2: BMADFileReader (New)

**Purpose:** Reads and parses all BMAD files from a project folder

**Responsibilities:**
- Validate BMAD project structure
- Read YAML files (config, workflow status, sprint status)
- Delegate markdown parsing to MarkdownParser
- Handle missing files gracefully (return nil, not error)
- Run all I/O on background thread

**Interfaces:**
```swift
actor BMADFileReader {
    func validateProject(at url: URL) async -> Bool
    func readConfig(from url: URL) async throws -> ProjectConfig?
    func readWorkflowStatus(from url: URL) async throws -> WorkflowStatus?
    func readSprintStatus(from url: URL) async throws -> SprintStatus?
    func readStories(from url: URL) async throws -> [Story]
    func readFeatures(from url: URL) async throws -> [Feature]
    func readResearch(from url: URL) async throws -> [ResearchNote]
}
```

**Dependencies:** Yams, MarkdownParser

**FRs Addressed:** FR-002

---

### Component 3: SprintStatusWriter (New)

**Purpose:** Safely writes story status updates to sprint-status.yaml

**Responsibilities:**
- Update story status in YAML
- Add completion_date when story marked done
- Recalculate sprint metrics
- Atomic writes (temp file → rename)
- Create file if it doesn't exist

**Interfaces:**
```swift
actor SprintStatusWriter {
    func updateStoryStatus(
        storyId: String,
        newStatus: StoryStatus,
        in projectURL: URL
    ) async throws

    func createInitialSprintStatus(
        projectURL: URL,
        stories: [StoryReference]
    ) async throws
}
```

**Dependencies:** Yams

**FRs Addressed:** FR-010

---

### Component 4: MarkdownParser (Keep Existing)

**Purpose:** Parses markdown files into structured data

**Responsibilities:**
- Parse story markdown files (frontmatter + body)
- Parse PRD to extract features/epics
- Parse research markdown files
- Handle format variations gracefully

**Interfaces:**
```swift
struct MarkdownParser {
    func parseStory(from content: String) -> Story?
    func parseFeatures(from prdContent: String) -> [Feature]
    func parseResearch(from content: String) -> ResearchNote?
    func parseFeaturesFromFeaturesFile(from content: String) -> [Feature]
}
```

**Dependencies:** swift-markdown

**FRs Addressed:** FR-006, FR-008, FR-021

---

### Component 5: DesignSystemParser (New)

**Purpose:** Parses UI_CONVENTIONS.md to extract design tokens

**Responsibilities:**
- Parse color definitions (multiple formats)
- Parse typography scale
- Parse spacing values
- Handle various markdown structures

**Interfaces:**
```swift
struct DesignSystemParser {
    func parse(from content: String) -> DesignSystem

    // Internal helpers
    func parseColors(from section: String) -> [ColorToken]
    func parseTypography(from section: String) -> [TypographyToken]
    func parseSpacing(from section: String) -> [SpacingToken]
}
```

**Dependencies:** swift-markdown, regex patterns

**FRs Addressed:** FR-011

---

### Component 6: ExportEngine (Keep Existing)

**Purpose:** Generates Claude Code-ready markdown files

**Responsibilities:**
- Generate CLAUDE.md from project data
- Generate FEATURES.md if different from PRD format
- Preview before writing
- Warn on overwrite

**Interfaces:**
```swift
struct ExportEngine {
    func generateClaudeMd(from project: Project) -> String
    func generateFeaturesMd(from features: [Feature]) -> String
    func export(content: String, to url: URL, overwrite: Bool) throws
}
```

**Dependencies:** None

**FRs Addressed:** FR-016

---

### Component 7: ResearchWriter (New)

**Purpose:** Saves research notes in BMAD-compatible format

**Responsibilities:**
- Generate research markdown file
- Include frontmatter (title, date, tags)
- Save to docs/research-{title}-{date}.md
- Atomic writes

**Interfaces:**
```swift
actor ResearchWriter {
    func save(note: ResearchNote, to projectURL: URL) async throws -> URL
}
```

**Dependencies:** None

**FRs Addressed:** FR-022

---

### Component 8: MockupScanner (New)

**Purpose:** Scans mockups folder and catalogs files

**Responsibilities:**
- Scan configured mockups folder
- Identify file types (HTML, PNG, JPG, etc.)
- Generate thumbnails for images
- Track file metadata

**Interfaces:**
```swift
struct MockupScanner {
    func scan(folder: URL) async throws -> [MockupFile]
    func openInExternalApp(mockup: MockupFile) throws
}
```

**Dependencies:** NSWorkspace (macOS API)

**FRs Addressed:** FR-013, FR-014, FR-015

---

## Data Architecture

### Data Model

```
Project
├── name: String
├── type: String
├── level: Int
├── projectURL: URL
│
├── WorkflowStatus
│   └── phases: [Phase]
│       ├── name: String
│       ├── phase: Int
│       ├── status: String (path | "required" | "optional")
│       └── description: String
│
├── SprintStatus
│   ├── currentSprint: String
│   ├── epics: [Epic]
│   │   ├── id: String
│   │   ├── name: String
│   │   └── stories: [StoryReference]
│   │       ├── id: String
│   │       ├── status: StoryStatus
│   │       └── completionDate: Date?
│   └── metrics: SprintMetrics
│
├── Features: [Feature]
│   ├── id: String
│   ├── title: String
│   ├── description: String
│   ├── priority: Priority
│   ├── acceptanceCriteria: [String]
│   └── linkedStoryIds: [String]
│
├── Stories: [Story]
│   ├── id: String
│   ├── title: String
│   ├── description: String
│   ├── epicId: String
│   ├── status: StoryStatus
│   ├── acceptanceCriteria: [String]
│   └── estimate: String?
│
├── DesignSystem
│   ├── colors: [ColorToken]
│   ├── typography: [TypographyToken]
│   └── spacing: [SpacingToken]
│
├── Mockups: [MockupFile]
│   ├── url: URL
│   ├── name: String
│   ├── type: MockupType
│   └── thumbnail: NSImage?
│
└── Research: [ResearchNote]
    ├── id: String
    ├── title: String
    ├── content: String
    ├── date: Date
    ├── tags: [String]
    └── linkedFeatureIds: [String]
```

### Swift Data Model Definitions

```swift
// MARK: - Core Models

struct Project: Identifiable {
    let id = UUID()
    var name: String
    var type: String
    var level: Int
    var projectURL: URL
}

struct WorkflowStatus: Codable {
    var projectName: String
    var projectType: String
    var projectLevel: Int
    var lastUpdated: Date
    var phases: [WorkflowPhase]
}

struct WorkflowPhase: Codable, Identifiable {
    var id: String { name }
    var name: String
    var phase: Int
    var status: String  // file path, "required", "optional", "skipped"
    var description: String

    var isComplete: Bool {
        !["required", "optional", "conditional", "skipped"].contains(status)
    }
}

// MARK: - Sprint Models

struct SprintStatus: Codable {
    var currentSprint: String
    var sprintGoal: String?
    var startDate: Date?
    var endDate: Date?
    var epics: [Epic]

    var metrics: SprintMetrics {
        // Computed from epics/stories
    }
}

struct Epic: Codable, Identifiable {
    var id: String
    var name: String
    var stories: [StoryReference]
}

struct StoryReference: Codable, Identifiable {
    var id: String
    var status: StoryStatus
    var completionDate: Date?
}

enum StoryStatus: String, Codable, CaseIterable {
    case notStarted = "not_started"
    case inProgress = "in_progress"
    case devComplete = "dev_complete"
    case codeReview = "code_review"
    case done = "done"

    var displayName: String {
        switch self {
        case .notStarted: return "Not Started"
        case .inProgress: return "In Progress"
        case .devComplete: return "Dev Complete"
        case .codeReview: return "Code Review"
        case .done: return "Done"
        }
    }
}

struct SprintMetrics {
    var totalStories: Int
    var storiesComplete: Int
    var storiesInProgress: Int
    var storiesNotStarted: Int

    var completionPercentage: Double {
        guard totalStories > 0 else { return 0 }
        return Double(storiesComplete) / Double(totalStories) * 100
    }
}

// MARK: - Feature Models

struct Feature: Identifiable {
    var id: String
    var title: String
    var description: String
    var priority: Priority
    var acceptanceCriteria: [String]
    var linkedStoryIds: [String]

    var storyCount: Int { linkedStoryIds.count }
}

enum Priority: String, Codable {
    case mustHave = "must_have"
    case shouldHave = "should_have"
    case couldHave = "could_have"
}

// MARK: - Story Models

struct Story: Identifiable {
    var id: String
    var title: String
    var description: String
    var epicId: String?
    var status: StoryStatus
    var acceptanceCriteria: [String]
    var estimate: String?
}

// MARK: - Design System Models

struct DesignSystem {
    var colors: [ColorToken]
    var typography: [TypographyToken]
    var spacing: [SpacingToken]
}

struct ColorToken: Identifiable {
    var id: String { name }
    var name: String
    var hex: String
    var usage: String?
}

struct TypographyToken: Identifiable {
    var id: String { name }
    var name: String
    var size: CGFloat
    var weight: String
    var usage: String?
}

struct SpacingToken: Identifiable {
    var id: String { name }
    var name: String
    var value: CGFloat
}

// MARK: - Mockup Models

struct MockupFile: Identifiable {
    var id: String { url.path }
    var url: URL
    var name: String
    var type: MockupType
    var thumbnail: NSImage?
}

enum MockupType: String {
    case html
    case png
    case jpg
    case gif
    case webp
    case pdf
    case unknown

    init(from extension: String) {
        switch `extension`.lowercased() {
        case "html", "htm": self = .html
        case "png": self = .png
        case "jpg", "jpeg": self = .jpg
        case "gif": self = .gif
        case "webp": self = .webp
        case "pdf": self = .pdf
        default: self = .unknown
        }
    }
}

// MARK: - Research Models

struct ResearchNote: Identifiable {
    var id: String
    var title: String
    var content: String
    var date: Date
    var tags: [String]
    var linkedFeatureIds: [String]
    var excerpt: String {
        String(content.prefix(200)) + (content.count > 200 ? "..." : "")
    }
}
```

### Data Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                         READ FLOW                               │
│                                                                 │
│  User opens project                                             │
│         │                                                       │
│         ▼                                                       │
│  ManifestStore.loadProject(url)                                │
│         │                                                       │
│         ▼                                                       │
│  BMADFileReader.validateProject() ──────────────────────┐      │
│         │                                               │      │
│         ▼ (valid)                              (invalid)│      │
│  ┌──────────────────────┐                               ▼      │
│  │ Parallel file reads: │                      Show error      │
│  │ • readConfig()       │                                      │
│  │ • readWorkflowStatus()│                                     │
│  │ • readSprintStatus() │                                      │
│  │ • readStories()      │                                      │
│  │ • readFeatures()     │                                      │
│  │ • readResearch()     │                                      │
│  │ • DesignSystemParser │                                      │
│  │ • MockupScanner      │                                      │
│  └──────────────────────┘                                      │
│         │                                                       │
│         ▼                                                       │
│  ManifestStore updates @Observable properties                   │
│         │                                                       │
│         ▼                                                       │
│  SwiftUI Views automatically re-render                          │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                        WRITE FLOW                               │
│                                                                 │
│  User drags story to new column                                 │
│         │                                                       │
│         ▼                                                       │
│  ManifestStore.updateStoryStatus(id, newStatus)                │
│         │                                                       │
│         ▼                                                       │
│  SprintStatusWriter.updateStoryStatus()                         │
│         │                                                       │
│         ├───────────────────────────────────┐                  │
│         ▼                                   ▼                  │
│  1. Read current sprint-status.yaml   2. Update in-memory      │
│         │                                   │                  │
│         ▼                                   ▼                  │
│  3. Modify story status + metrics    4. Write to temp file     │
│         │                                   │                  │
│         ▼                                   ▼                  │
│  5. Atomic rename (temp → final)     6. Update ManifestStore   │
│         │                                                       │
│         ▼                                                       │
│  SwiftUI Views automatically re-render                          │
└─────────────────────────────────────────────────────────────────┘
```

---

## File Format Specifications

### bmad/config.yaml (Read Only)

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

### docs/bmm-workflow-status.yaml (Read Only)

```yaml
project_name: "Blueprint AI"
project_type: "desktop-app"
project_level: 2
last_updated: "2026-01-29T23:00:00Z"

workflow_status:
  - name: product-brief
    phase: 1
    status: "docs/product-brief-blueprint-ai-2026-01-29.md"  # Complete
    description: "Create comprehensive product brief"

  - name: prd
    phase: 2
    status: "docs/prd-blueprint-ai-2026-01-29.md"  # Complete
    description: "Product Requirements Document"

  - name: architecture
    phase: 3
    status: "required"  # Not yet complete
    description: "System architecture design"
```

### docs/sprint-status.yaml (Read/Write)

```yaml
current_sprint: "Sprint 1"
sprint_goal: "Core project loading and dashboard"
start_date: "2026-02-01"
end_date: "2026-02-14"

epics:
  - id: "EPIC-001"
    name: "Pivot Cleanup"
    stories:
      - id: "STORY-001"
        status: "done"
        completion_date: "2026-02-03"
      - id: "STORY-002"
        status: "in_progress"
      - id: "STORY-003"
        status: "not_started"

  - id: "EPIC-002"
    name: "Project Loading"
    stories:
      - id: "STORY-004"
        status: "not_started"

metrics:
  total_stories: 4
  stories_complete: 1
  stories_in_progress: 1
  stories_not_started: 2
```

### docs/stories/*.md (Read Only)

```markdown
---
id: STORY-001
title: Remove ChatService
epic: EPIC-001
estimate: S
---

# STORY-001: Remove ChatService

## Description
Delete ChatService.swift and all references to it.

## Acceptance Criteria
- [ ] ChatService.swift deleted
- [ ] No compiler errors
- [ ] No dead code references

## Technical Notes
Check ContentView, SettingsView for references.
```

### docs/research-*.md (Read/Write)

```markdown
---
title: "BMAD File Structure Analysis"
date: 2026-01-29
tags: [bmad, file-formats, research]
linked_features: [FR-002, FR-008]
---

# BMAD File Structure Analysis

## Summary
Analysis of how BMAD organizes project files...

## Findings
1. Config lives in bmad/config.yaml
2. Workflow status in docs/bmm-workflow-status.yaml
...
```

### UI_CONVENTIONS.md (Read Only)

Supports multiple formats:

**Table Format:**
```markdown
## Colors

| Name | Hex | Usage |
|------|-----|-------|
| Background | #1C1C1E | Main background |
| Surface | #2C2C2E | Cards, panels |
```

**List Format:**
```markdown
## Colors

- **Background**: #1C1C1E - Main background
- **Surface**: #2C2C2E - Cards, panels
```

**Code Block Format:**
```markdown
## Colors

```swift
static let background = Color(hex: "#1C1C1E")
static let surface = Color(hex: "#2C2C2E")
```
```

---

## Non-Functional Requirements Coverage

### NFR-001: Performance — App Launch Time

**Requirement:** App launches to usable state in < 3 seconds; project loading < 5 seconds

**Architecture Solution:**
- Lightweight app startup (no heavy initialization)
- Async project loading on background thread
- Progressive loading: show UI immediately, populate data as it loads
- UserDefaults for last project path (instant access)

**Implementation Notes:**
- Use @Observable instead of Combine for less overhead
- Lazy initialization of services
- Show loading indicator while parsing files

**Validation:**
- Profile with Instruments (Time Profiler)
- Test with various project sizes

---

### NFR-002: Performance — UI Responsiveness

**Requirement:** Navigation < 100ms, drag feedback immediate, file writes non-blocking

**Architecture Solution:**
- All file I/O via async/await on background threads
- @Observable provides automatic UI updates on main thread
- actor isolation for file services prevents race conditions
- Drag and drop uses SwiftUI native (immediate feedback)

**Implementation Notes:**
```swift
// Example: Non-blocking status update
func updateStoryStatus(_ id: String, to status: StoryStatus) async throws {
    // This runs on background thread via actor
    try await sprintStatusWriter.updateStoryStatus(
        storyId: id,
        newStatus: status,
        in: project.projectURL
    )
    // Update in-memory state (triggers UI update on main thread)
    await MainActor.run {
        if let index = stories.firstIndex(where: { $0.id == id }) {
            stories[index].status = status
        }
    }
}
```

**Validation:**
- Profile drag interactions
- Verify file writes don't cause UI hitches

---

### NFR-003: Reliability — Data Integrity

**Requirement:** No data corruption, atomic writes, handle concurrent access

**Architecture Solution:**
- **Atomic writes:** Write to temp file, then atomic rename
- **File locking:** Use POSIX file locks during write
- **Conflict detection:** Check file modification time before write
- **Preserve structure:** Use Yams to maintain YAML formatting

**Implementation Notes:**
```swift
actor SprintStatusWriter {
    func updateStoryStatus(...) async throws {
        let fileURL = projectURL.appendingPathComponent("docs/sprint-status.yaml")
        let tempURL = fileURL.appendingPathExtension("tmp")

        // 1. Check for external modifications
        let currentModDate = try FileManager.default.attributesOfItem(atPath: fileURL.path)[.modificationDate]
        if currentModDate != lastKnownModDate {
            throw WriteError.fileModifiedExternally
        }

        // 2. Read, modify, write to temp
        var content = try String(contentsOf: fileURL)
        content = updateStoryInYAML(content, storyId, newStatus)
        try content.write(to: tempURL, atomically: true, encoding: .utf8)

        // 3. Atomic rename
        try FileManager.default.replaceItemAt(fileURL, withItemAt: tempURL)
    }
}
```

**Validation:**
- Test concurrent writes (app + external editor)
- Test crash during write (verify no corruption)
- Verify YAML comments preserved

---

### NFR-004: Reliability — Crash-Free Operation

**Requirement:** Malformed files don't crash; graceful degradation

**Architecture Solution:**
- All parsing wrapped in do-catch blocks
- Optional return types for parsers (nil = couldn't parse)
- Empty states instead of errors where appropriate
- Structured error types for actionable messages

**Implementation Notes:**
```swift
func readWorkflowStatus(from url: URL) async throws -> WorkflowStatus? {
    let fileURL = url.appendingPathComponent("docs/bmm-workflow-status.yaml")

    guard FileManager.default.fileExists(atPath: fileURL.path) else {
        return nil  // Missing file = empty state, not error
    }

    do {
        let content = try String(contentsOf: fileURL)
        return try YAMLDecoder().decode(WorkflowStatus.self, from: content)
    } catch {
        // Log error, return nil
        Logger.shared.warning("Could not parse workflow status: \(error)")
        return nil
    }
}
```

**Validation:**
- Test with malformed YAML
- Test with missing required fields
- Test with unexpected file formats

---

### NFR-005: Usability — macOS Conventions

**Requirement:** Standard keyboard shortcuts, native controls, proper window management

**Architecture Solution:**
- SwiftUI provides native controls automatically
- Use .keyboardShortcut() for standard commands
- WindowGroup for proper window management
- Settings via Settings scene (native macOS)

**Implementation Notes:**
```swift
// Standard shortcuts
.keyboardShortcut("o", modifiers: .command)  // Open
.keyboardShortcut(",", modifiers: .command)  // Settings

// Native menu bar
@main
struct BlueprintAIApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Project...") { ... }
                    .keyboardShortcut("o")
            }
        }

        Settings {
            SettingsView()
        }
    }
}
```

**Validation:**
- Verify all standard shortcuts work
- Test window resize, minimize, full screen
- Verify menu bar items present

---

### NFR-006: Usability — Dark Mode

**Requirement:** Dark theme throughout, readable contrast

**Architecture Solution:**
- Use existing Theme.swift color definitions
- SwiftUI semantic colors for automatic dark mode
- Test contrast ratios for accessibility

**Implementation Notes:**
```swift
// Theme.swift (existing)
struct Theme {
    static let background = Color(hex: "#1C1C1E")
    static let surface = Color(hex: "#2C2C2E")
    static let text = Color(hex: "#FFFFFF")
    static let textSecondary = Color(hex: "#8E8E93")
    static let accent = Color(hex: "#0A84FF")
}
```

**Validation:**
- Visual review of all views
- Contrast ratio check (WCAG AA minimum)

---

### NFR-007: Compatibility — macOS Version

**Requirement:** macOS 14.0 (Sonoma) minimum

**Architecture Solution:**
- Set deployment target in Xcode project
- Use @Observable (macOS 14+)
- Avoid APIs newer than macOS 14.0

**Implementation Notes:**
```swift
// Package.swift or Xcode project
platforms: [.macOS(.v14)]
```

**Validation:**
- Build and test on macOS 14.x
- Build and test on macOS 15.x
- CI/CD includes macOS 14 runner

---

### NFR-008: Compatibility — BMAD File Formats

**Requirement:** Correctly parse all BMAD file formats

**Architecture Solution:**
- Flexible parser design with fallback strategies
- Multiple format support (table, list, code block)
- Schema validation with graceful degradation
- Unit tests for each format variation

**Implementation Notes:**
```swift
struct DesignSystemParser {
    func parseColors(from content: String) -> [ColorToken] {
        // Try table format first
        if let colors = parseTableFormat(content) {
            return colors
        }
        // Fall back to list format
        if let colors = parseListFormat(content) {
            return colors
        }
        // Fall back to code block format
        if let colors = parseCodeBlockFormat(content) {
            return colors
        }
        // Return empty if no format matches
        return []
    }
}
```

**Validation:**
- Unit tests with real BMAD files
- Test against multiple project structures
- Dogfood with Blueprint AI's own BMAD files

---

### NFR-009: Maintainability — Code Quality

**Requirement:** MVVM architecture, testable services, no warnings, consistent style

**Architecture Solution:**
- Strict MVVM separation (Views, ManifestStore, Services)
- Protocol-based service interfaces for testability
- SwiftLint for style enforcement
- Dependency injection for services

**Implementation Notes:**
```swift
// Protocol for testability
protocol BMADFileReading {
    func validateProject(at url: URL) async -> Bool
    func readConfig(from url: URL) async throws -> ProjectConfig?
    // ...
}

// ManifestStore accepts protocol, not concrete type
@Observable
class ManifestStore {
    private let fileReader: BMADFileReading

    init(fileReader: BMADFileReading = BMADFileReader()) {
        self.fileReader = fileReader
    }
}

// Tests can inject mock
class MockBMADFileReader: BMADFileReading {
    // Test implementation
}
```

**Validation:**
- Zero compiler warnings
- SwiftLint passes
- Unit test coverage for services

---

## Security Architecture

### Data Protection

**Local-only architecture** — No network calls, no cloud storage, no authentication needed.

- All data stays on user's machine
- No API keys required (after pivot removes Anthropic integration)
- File system permissions handled by macOS sandbox (future, for App Store)

### File Access

**Read:** Any folder user explicitly grants access to via file picker
**Write:** Only to sprint-status.yaml and research files within granted folder

### Best Practices

- Validate file paths to prevent directory traversal
- Sanitize user input before writing to files
- Use macOS sandbox (App Store version) to limit file access

---

## Development Architecture

### Code Organization

```
Blueprint AI/
├── App/
│   ├── Blueprint_AIApp.swift      # App entry, WindowGroup, commands
│   └── ContentView.swift          # Main layout, navigation
│
├── Models/
│   ├── Project.swift              # Core project model
│   ├── WorkflowStatus.swift       # BMAD workflow phases
│   ├── SprintStatus.swift         # Sprint, epic, story status
│   ├── Feature.swift              # Feature/epic model
│   ├── Story.swift                # Story model
│   ├── DesignSystem.swift         # Design tokens
│   ├── MockupFile.swift           # Mockup metadata
│   └── ResearchNote.swift         # Research note model
│
├── Views/
│   ├── Sidebar/
│   │   └── SidebarView.swift
│   ├── Dashboard/
│   │   ├── DashboardView.swift
│   │   ├── PhaseTrackerView.swift
│   │   └── StatsCardsView.swift
│   ├── Features/
│   │   ├── FeaturesView.swift
│   │   └── FeatureCardView.swift
│   ├── Stories/
│   │   ├── StoriesView.swift
│   │   └── StoryCardView.swift
│   ├── DesignSystem/
│   │   └── DesignSystemView.swift
│   ├── Mockups/
│   │   └── MockupsView.swift
│   ├── Research/
│   │   ├── ResearchView.swift
│   │   └── ResearchNoteEditor.swift
│   ├── Export/
│   │   └── ExportView.swift
│   └── Settings/
│       └── SettingsView.swift
│
├── Services/
│   ├── ManifestStore.swift        # Central state (Modify)
│   ├── BMADFileReader.swift       # File reading (New)
│   ├── SprintStatusWriter.swift   # Status writing (New)
│   ├── MarkdownParser.swift       # Markdown parsing (Keep)
│   ├── DesignSystemParser.swift   # UI_CONVENTIONS parsing (New)
│   ├── ExportEngine.swift         # Export generation (Keep)
│   ├── ResearchWriter.swift       # Research writing (New)
│   └── MockupScanner.swift        # Mockup discovery (New)
│
├── Utilities/
│   ├── Theme.swift                # Color/font constants
│   └── Extensions/
│       └── Color+Hex.swift
│
└── Resources/
    └── (no agent prompts - removed in pivot)
```

### Services Summary

| Service | Status | Purpose |
|---------|--------|---------|
| ManifestStore | Modify | Central @Observable state, coordinates loading/saving |
| BMADFileReader | New | Reads all BMAD files from project folder |
| SprintStatusWriter | New | Safely writes to sprint-status.yaml |
| MarkdownParser | Keep | Parses story/feature/research markdown |
| DesignSystemParser | New | Parses UI_CONVENTIONS.md |
| ExportEngine | Keep | Generates Claude Code markdown |
| ResearchWriter | New | Saves research notes in BMAD format |
| MockupScanner | New | Scans mockups folder |
| ChatService | **Remove** | Anthropic API (pivot cleanup) |
| AnthropicService | **Remove** | API testing (pivot cleanup) |
| AgentPromptService | **Remove** | Agent prompts (pivot cleanup) |
| ActionExecutor | **Remove** | AI actions (pivot cleanup) |
| KeychainService | **Remove** | API key storage (pivot cleanup) |

### Testing Strategy

**Unit Tests:**
- All parsers (MarkdownParser, DesignSystemParser)
- All writers (SprintStatusWriter, ResearchWriter)
- Model encoding/decoding
- Coverage target: 80%+ for Services

**Integration Tests:**
- Load real BMAD project structure
- End-to-end story status update
- Dogfood Blueprint AI's own project

**Manual Testing:**
- UI interactions (drag and drop)
- Edge cases (malformed files, missing files)
- macOS 14.x and 15.x

---

## Requirements Traceability

### Functional Requirements Coverage

| FR ID | FR Name | Components | Notes |
|-------|---------|------------|-------|
| FR-001 | Open BMAD Project Folder | ManifestStore, BMADFileReader, ContentView | File picker + validation |
| FR-002 | Auto-Detect BMAD File Structure | BMADFileReader, ManifestStore | Reads all standard locations |
| FR-003 | Display Phase Tracker | DashboardView, ManifestStore | Reads bmm-workflow-status.yaml |
| FR-004 | Display Project Statistics | DashboardView, ManifestStore | Computed from sprint-status |
| FR-005 | Show "What's Next" Recommendations | DashboardView | Business logic in view |
| FR-006 | Display Feature Cards | FeaturesView, MarkdownParser | Parses PRD/FEATURES.md |
| FR-007 | Display Feature Details | FeaturesView, FeatureCardView | Detail sheet/view |
| FR-008 | Display Stories in Kanban | StoriesView, MarkdownParser | 4-column layout |
| FR-009 | Update Story Status via Drag | StoriesView | SwiftUI drag and drop |
| FR-010 | Write Status to sprint-status.yaml | SprintStatusWriter | Atomic YAML writes |
| FR-011 | Parse UI_CONVENTIONS.md | DesignSystemParser | Multiple format support |
| FR-012 | Display Design Tokens Visually | DesignSystemView | Color swatches, type samples |
| FR-013 | Configure Mockups Folder | SettingsView, UserDefaults | Persistent setting |
| FR-014 | Display Mockups List | MockupsView, MockupScanner | Thumbnails for images |
| FR-015 | Open Mockups in External Apps | MockupScanner | NSWorkspace.open() |
| FR-016 | Export Claude Code Markdown | ExportView, ExportEngine | Preview + write |
| FR-017 | Remove Chat Functionality | All files | Delete chat code |
| FR-018 | Simplify Settings | SettingsView | Remove API tab |
| FR-019 | Simplify Onboarding | OnboardingView | 3 steps max |
| FR-020 | Remember Last Opened Project | ManifestStore, UserDefaults | Auto-load on launch |
| FR-021 | Display Research Notes | ResearchView, MarkdownParser | Filter by tag |
| FR-022 | Add Research Note | ResearchView, ResearchWriter | Save to docs/ |

### Non-Functional Requirements Coverage

| NFR ID | NFR Name | Solution | Validation |
|--------|----------|----------|------------|
| NFR-001 | App Launch Time | Lightweight init, async loading | Time Profiler |
| NFR-002 | UI Responsiveness | async/await, actor isolation | Profile interactions |
| NFR-003 | Data Integrity | Atomic writes, conflict detection | Concurrent write tests |
| NFR-004 | Crash-Free Operation | Defensive parsing, error handling | Malformed file tests |
| NFR-005 | macOS Conventions | SwiftUI native, keyboard shortcuts | Manual verification |
| NFR-006 | Dark Mode | Theme.swift, semantic colors | Visual review |
| NFR-007 | macOS Version | Deployment target 14.0 | Build on 14.x, 15.x |
| NFR-008 | BMAD Compatibility | Flexible parsers, format fallbacks | Real BMAD file tests |
| NFR-009 | Code Quality | MVVM, protocols, SwiftLint | Zero warnings, coverage |

---

## Trade-offs & Decision Log

### Decision 1: Story Status in sprint-status.yaml (Option B)

**Context:** Where should story status be tracked?
- Option A: In each story's .md file (BMAD might do this)
- Option B: In sprint-status.yaml (centralized)

**Decision:** Option B — Read status from sprint-status.yaml, write changes back there

**Trade-offs:**
- ✓ Gain: Single file to update, atomic updates, BMAD-compatible
- ✗ Lose: Status not visible when reading individual story files

**Rationale:** Sprint-status.yaml is the BMAD source of truth for sprint tracking. Centralizing status there keeps Blueprint AI and BMAD in sync.

---

### Decision 2: @Observable vs. ObservableObject

**Context:** State management approach for SwiftUI
- ObservableObject: Works on older macOS, requires @Published
- @Observable: macOS 14+ only, cleaner syntax

**Decision:** Use @Observable

**Trade-offs:**
- ✓ Gain: Cleaner code, automatic tracking, better performance
- ✗ Lose: Requires macOS 14+ (acceptable per NFR-007)

**Rationale:** Already targeting macOS 14+, so use the modern approach.

---

### Decision 3: actor vs. class for File Services

**Context:** How to handle concurrent file access
- class with manual locking
- actor with automatic isolation

**Decision:** Use actor for BMADFileReader, SprintStatusWriter, ResearchWriter

**Trade-offs:**
- ✓ Gain: Automatic thread safety, no manual locks, Swift native
- ✗ Lose: Requires async/await everywhere (acceptable, already using)

**Rationale:** Actors provide correctness guarantees that are hard to achieve manually.

---

### Decision 4: No Live File Watching (V1)

**Context:** Should app auto-refresh when files change externally?
- Yes: Instant sync with Claude Code edits
- No: Simpler implementation, manual refresh

**Decision:** No live watching in V1

**Trade-offs:**
- ✓ Gain: Simpler implementation, no edge cases
- ✗ Lose: Manual refresh needed after external edits

**Rationale:** Out of scope per PRD. Can add FSEvents watching in future version.

---

## Open Issues & Risks

| Issue | Status | Mitigation |
|-------|--------|------------|
| UI_CONVENTIONS.md format variations | Open | Multiple parser strategies, graceful fallback |
| sprint-status.yaml creation | Open | Follow BMAD template, create minimal valid structure |
| Concurrent editing (app + Claude) | Mitigated | Conflict detection, atomic writes, user warning |
| Large project performance | Low risk | Async loading, lazy rendering |

---

## Assumptions & Constraints

### Assumptions

1. BMAD file structure is stable and won't change drastically
2. Users have BMAD configured and understand the workflow
3. sprint-status.yaml exists or can be created on first status update
4. Project folders are local (not network/cloud storage)
5. One project open at a time (single window)

### Constraints

1. macOS 14.0+ only (Sonoma)
2. Swift 5.9 / SwiftUI (already committed)
3. Solo development (limited time/resources)
4. No external services or APIs (after pivot)
5. Must align with BMAD file formats

---

## Future Considerations

These are explicitly out of scope for V1 but may be added later:

1. **Live File Watching** — FSEvents to auto-refresh on external changes
2. **Multi-Project Dashboard** — Quick switch between multiple BMAD projects
3. **Team Features** — Shared progress view (requires backend)
4. **Figma Integration** — Import design tokens from Figma
5. **Full Editing** — Edit features, stories, research in-app (not just status)
6. **App Store Distribution** — Sandboxing, notarization, signing

---

## Approval & Sign-off

**Review Status:**
- [ ] Technical Lead (N/A - solo)
- [x] Product Owner (Andrew Burwell)
- [ ] Security Review (N/A - local only)
- [ ] DevOps Lead (N/A - no infrastructure)

---

## Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-01-29 | Andrew Burwell | Initial architecture |

---

## Next Steps

### Phase 4: Sprint Planning & Implementation

Run `/sprint-planning` to:
- Break epics into detailed user stories
- Estimate story complexity
- Plan sprint iterations
- Begin implementation following this architectural blueprint

**Key Implementation Principles:**
1. Follow component boundaries defined in this document
2. Implement NFR solutions as specified
3. Use technology stack as defined
4. Follow data models exactly
5. Adhere to file format specifications

**Recommended Sprint Order:**
1. **Sprint 1:** EPIC-001 (Pivot Cleanup) — Clear the decks
2. **Sprint 2:** EPIC-002 (Project Loading) — Foundation
3. **Sprint 3:** EPIC-003 (Dashboard) + EPIC-005 (Stories Kanban) — Core value
4. **Sprint 4:** EPIC-004 (Features) + EPIC-006 (Design System)
5. **Sprint 5:** EPIC-007 (Mockups) + EPIC-009 (Research)
6. **Sprint 6:** EPIC-008 (Export) + Polish

---

**This document was created using BMAD Method v6 - Phase 3 (Solutioning)**

*To continue: Run `/workflow-status` to see your progress and next recommended workflow.*
