# Sprint Plan: Blueprint AI

**Date:** 2026-01-29
**Scrum Master:** Andrew Burwell
**Project Level:** 2
**Total Stories:** 35
**Total Points:** 108
**Planned Sprints:** 5 (1-week sprints)

---

## Executive Summary

This sprint plan breaks Blueprint AI's 9 epics into 35 actionable stories. The plan prioritizes pivot cleanup first (removing chat code), then builds foundation (project loading), followed by core value features (dashboard, stories kanban). Design system, mockups, research, and export follow as the app takes shape.

**Key Metrics:**
- Total Stories: 35
- Total Points: 108
- Sprints: 5 (1-week each)
- Team Capacity: ~22 points per sprint
- Target Completion: 5 weeks

---

## Story Inventory

### EPIC-001: Pivot Cleanup (Must Have - Do First)

Remove all chat-related functionality and simplify the app.

---

#### STORY-001: Delete Chat Services

**Epic:** EPIC-001 Pivot Cleanup
**Priority:** Must Have
**Points:** 3

**User Story:**
As a developer
I want to remove unused chat service code
So that the codebase is clean and focused on the visual dashboard

**Acceptance Criteria:**
- [ ] Delete `Services/ChatService.swift`
- [ ] Delete `Services/AnthropicService.swift`
- [ ] Delete `Services/AgentPromptService.swift`
- [ ] Delete `Services/ActionExecutor.swift`
- [ ] Delete `Services/KeychainService.swift` (if not needed elsewhere)
- [ ] App compiles without these files

**Technical Notes:**
- Check for imports/references before deleting
- May need to remove protocol conformances

**Dependencies:** None

---

#### STORY-002: Delete Chat UI

**Epic:** EPIC-001 Pivot Cleanup
**Priority:** Must Have
**Points:** 2

**User Story:**
As a developer
I want to remove the chat panel UI
So that the app only shows the visual dashboard

**Acceptance Criteria:**
- [ ] Delete `Views/Chat/ChatPanelView.swift`
- [ ] Delete any related chat message components
- [ ] Remove chat panel from ContentView layout
- [ ] App compiles and runs without chat UI

**Technical Notes:**
- ContentView likely has HSplitView or similar with chat panel
- Remove the split and any toggle for chat panel

**Dependencies:** STORY-001

---

#### STORY-003: Simplify Settings View

**Epic:** EPIC-001 Pivot Cleanup
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want simplified settings without API configuration
So that I only see relevant options

**Acceptance Criteria:**
- [ ] Remove "Anthropic API" tab entirely
- [ ] Remove API key input field
- [ ] Remove model selector (Opus/Sonnet)
- [ ] Remove BMAD agent configuration tab
- [ ] Keep: General, Claude Code integration, Appearance
- [ ] Add placeholder for mockups folder configuration

**Technical Notes:**
- SettingsView likely uses TabView
- Remove tabs and their content views

**Dependencies:** STORY-001

---

#### STORY-004: Simplify Onboarding

**Epic:** EPIC-001 Pivot Cleanup
**Priority:** Must Have
**Points:** 2

**User Story:**
As a new user
I want a quick 3-step onboarding
So that I can start using the app immediately

**Acceptance Criteria:**
- [ ] Remove API key collection step
- [ ] Simplified flow: Welcome → Claude Code detection → Ready
- [ ] Maximum 3 steps
- [ ] Stores completion flag to prevent re-showing

**Technical Notes:**
- OnboardingView likely has step state
- Simplify step enum and views

**Dependencies:** STORY-001

---

### EPIC-002: Project Loading (Must Have - Foundation)

Enable users to open BMAD projects and load their structure.

---

#### STORY-005: Implement BMADFileReader Service

**Epic:** EPIC-002 Project Loading
**Priority:** Must Have
**Points:** 5

**User Story:**
As a user
I want the app to read BMAD files automatically
So that I don't have to configure file locations

**Acceptance Criteria:**
- [ ] Create `Services/BMADFileReader.swift` as actor
- [ ] Implement `validateProject(at:)` - checks for bmad/ or docs/bmm-workflow-status.yaml
- [ ] Implement `readConfig(from:)` - parses bmad/config.yaml
- [ ] Implement `readWorkflowStatus(from:)` - parses docs/bmm-workflow-status.yaml
- [ ] All methods use async/await
- [ ] Missing files return nil (not error)

**Technical Notes:**
- Use Yams for YAML parsing
- actor ensures thread safety
- Follow architecture component spec

**Dependencies:** STORY-001, STORY-002

---

#### STORY-006: Implement Open Project Flow

**Epic:** EPIC-002 Project Loading
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want to open a BMAD project via File > Open
So that I can view my project in Blueprint AI

**Acceptance Criteria:**
- [ ] File > Open menu option works (⌘O)
- [ ] Folder picker allows selecting any directory
- [ ] App validates BMAD structure before loading
- [ ] Shows error alert if folder is not valid BMAD project
- [ ] Loading indicator while parsing files

**Technical Notes:**
- Use NSOpenPanel for folder selection
- Call BMADFileReader.validateProject()
- Update ManifestStore state on success

**Dependencies:** STORY-005

---

#### STORY-007: Update ManifestStore for BMAD Loading

**Epic:** EPIC-002 Project Loading
**Priority:** Must Have
**Points:** 5

**User Story:**
As a developer
I want ManifestStore to coordinate all file loading
So that views have reactive access to project state

**Acceptance Criteria:**
- [ ] Add `workflowStatus: WorkflowStatus?` property
- [ ] Add `isLoading: Bool` property
- [ ] Add `loadError: String?` property
- [ ] Implement `loadProject(from url: URL) async throws`
- [ ] Coordinate BMADFileReader calls
- [ ] Update all properties reactively

**Technical Notes:**
- Use @Observable (macOS 14+)
- Call BMADFileReader methods in parallel where possible
- Catch and store errors for display

**Dependencies:** STORY-005

---

#### STORY-008: Remember Last Opened Project

**Epic:** EPIC-002 Project Loading
**Priority:** Should Have
**Points:** 2

**User Story:**
As a user
I want the app to remember my last project
So that it opens automatically on launch

**Acceptance Criteria:**
- [ ] Store last opened project path in UserDefaults
- [ ] On launch, automatically load last project (if path valid)
- [ ] If path invalid, show welcome/open dialog
- [ ] User can still open different project via File > Open

**Technical Notes:**
- UserDefaults key: "lastOpenedProjectPath"
- Check FileManager.default.fileExists() before loading
- Call in App.onAppear or similar

**Dependencies:** STORY-006, STORY-007

---

#### STORY-009: Read Sprint Status and Stories

**Epic:** EPIC-002 Project Loading
**Priority:** Must Have
**Points:** 5

**User Story:**
As a user
I want the app to load my sprint status and stories
So that I can see story progress in the Kanban view

**Acceptance Criteria:**
- [ ] Implement `readSprintStatus(from:)` in BMADFileReader
- [ ] Implement `readStories(from:)` - reads docs/stories/*.md
- [ ] Parse story markdown files (frontmatter + body)
- [ ] Handle missing sprint-status.yaml gracefully (empty state)
- [ ] Handle missing story files gracefully (show ID only)

**Technical Notes:**
- Use MarkdownParser for story files
- Story frontmatter: id, title, epic, estimate
- Merge status from sprint-status.yaml with story details

**Dependencies:** STORY-005, STORY-007

---

### EPIC-003: Dashboard (Must Have - Core Value)

Main overview showing project phase progress and statistics.

---

#### STORY-010: Display Phase Tracker

**Epic:** EPIC-003 Dashboard
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want to see my BMAD workflow phases visually
So that I know where I am in the development process

**Acceptance Criteria:**
- [ ] Shows all BMAD phases (Analysis → Planning → Solutioning → Implementation)
- [ ] Indicates which phases are complete (checkmark or filled)
- [ ] Indicates current/active phase (highlighted)
- [ ] Indicates required vs optional phases
- [ ] Reads from ManifestStore.workflowStatus

**Technical Notes:**
- Horizontal progress bar or step indicator
- Use Theme colors for states
- Match mockup-dashboard.png design

**Dependencies:** STORY-007

---

#### STORY-011: Display Project Statistics

**Epic:** EPIC-003 Dashboard
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want to see project metrics at a glance
So that I can assess progress without reading files

**Acceptance Criteria:**
- [ ] Shows workflow phase completion percentage
- [ ] Shows story counts by status (Not Started, In Progress, Done)
- [ ] Shows epic count
- [ ] Shows mockup count (if mockups loaded)
- [ ] Shows "No sprint data" if sprint-status.yaml doesn't exist

**Technical Notes:**
- Stats cards with icons (SF Symbols)
- Computed from ManifestStore state
- Graceful empty states

**Dependencies:** STORY-007, STORY-009

---

#### STORY-012: Show "What's Next" Recommendations

**Epic:** EPIC-003 Dashboard
**Priority:** Should Have
**Points:** 3

**User Story:**
As a user
I want recommendations for next actions
So that I know what to work on next

**Acceptance Criteria:**
- [ ] Analyzes workflow status to determine next logical step
- [ ] Shows 2-3 actionable recommendations
- [ ] Examples: "Run /architecture", "3 stories ready for work", "All stories complete!"
- [ ] Handles edge cases (new project, completed project)

**Technical Notes:**
- Business logic based on workflow_status.yaml
- If implementation phase: show stories needing work
- If planning incomplete: suggest next workflow

**Dependencies:** STORY-010, STORY-011

---

### EPIC-004: Features View (Must Have)

Visual display of features/epics from BMAD PRD.

---

#### STORY-013: Parse Features from PRD

**Epic:** EPIC-004 Features View
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want my features automatically extracted from the PRD
So that I can see them as visual cards

**Acceptance Criteria:**
- [ ] Implement `readFeatures(from:)` in BMADFileReader
- [ ] Parses epics from PRD markdown (### EPIC-XXX sections)
- [ ] Extracts: ID, name, description, priority, related FRs
- [ ] Falls back to FEATURES.md if no PRD exists
- [ ] Add features array to ManifestStore

**Technical Notes:**
- Use MarkdownParser to find epic sections
- Extract header, description, and bullet points
- Match PRD format from our actual PRD

**Dependencies:** STORY-005, STORY-007

---

#### STORY-014: Display Feature Cards Grid

**Epic:** EPIC-004 Features View
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want to see my features as visual cards
So that I can quickly scan what's being built

**Acceptance Criteria:**
- [ ] Grid layout of feature cards
- [ ] Each card shows: title, description preview, priority badge
- [ ] Shows linked story count per feature
- [ ] Shows feature status derived from story completion
- [ ] Empty state if no features

**Technical Notes:**
- LazyVGrid with adaptive columns
- FeatureCard subview
- Priority colors: Must=red, Should=yellow, Could=green

**Dependencies:** STORY-013

---

#### STORY-015: Display Feature Details

**Epic:** EPIC-004 Features View
**Priority:** Should Have
**Points:** 2

**User Story:**
As a user
I want to click a feature card for full details
So that I can see acceptance criteria and linked stories

**Acceptance Criteria:**
- [ ] Clicking card opens detail view (sheet or navigation)
- [ ] Shows full feature description
- [ ] Shows acceptance criteria (if in PRD)
- [ ] Lists linked stories with their status

**Technical Notes:**
- Use .sheet() or NavigationLink
- Pull data from ManifestStore.features and .stories

**Dependencies:** STORY-014

---

### EPIC-005: Stories Kanban (Must Have - Key Differentiator)

Kanban board for tracking stories with drag-to-update status.

---

#### STORY-016: Display Stories in Kanban Columns

**Epic:** EPIC-005 Stories Kanban
**Priority:** Must Have
**Points:** 5

**User Story:**
As a user
I want to see my stories in a Kanban board
So that I can visually track progress

**Acceptance Criteria:**
- [ ] Four columns: Not Started, In Progress, Dev Complete/Review, Done
- [ ] Story cards show: ID, title, epic name, estimate
- [ ] Stories read from ManifestStore.stories
- [ ] Status determines column placement
- [ ] Scrollable columns for many stories

**Technical Notes:**
- HStack of VStacks (columns)
- StoryCard subview
- Filter stories by status for each column

**Dependencies:** STORY-009

---

#### STORY-017: Implement Drag and Drop for Stories

**Epic:** EPIC-005 Stories Kanban
**Priority:** Must Have
**Points:** 5

**User Story:**
As a user
I want to drag story cards between columns
So that I can update status visually

**Acceptance Criteria:**
- [ ] Story cards are draggable
- [ ] Visual feedback during drag (opacity, placeholder)
- [ ] Dropping on column changes story status
- [ ] Immediate visual update in UI

**Technical Notes:**
- Use SwiftUI's onDrag/onDrop modifiers
- NSItemProvider for drag data
- Update ManifestStore.stories on drop

**Dependencies:** STORY-016

---

#### STORY-018: Implement SprintStatusWriter Service

**Epic:** EPIC-005 Stories Kanban
**Priority:** Must Have
**Points:** 5

**User Story:**
As a developer
I want status changes to persist to sprint-status.yaml
So that changes survive app restart and sync with BMAD

**Acceptance Criteria:**
- [ ] Create `Services/SprintStatusWriter.swift` as actor
- [ ] Implement `updateStoryStatus(storyId:newStatus:in:)`
- [ ] Atomic writes (temp file → rename)
- [ ] Adds completion_date when story marked Done
- [ ] Recalculates sprint metrics in YAML
- [ ] Creates sprint-status.yaml if it doesn't exist

**Technical Notes:**
- Use Yams for YAML writing
- Preserve existing YAML structure where possible
- Follow architecture spec for atomic writes

**Dependencies:** STORY-009

---

#### STORY-019: Wire Drag-Drop to Status Writer

**Epic:** EPIC-005 Stories Kanban
**Priority:** Must Have
**Points:** 2

**User Story:**
As a user
I want my drag-drop changes to save automatically
So that I don't lose progress

**Acceptance Criteria:**
- [ ] Drag-drop triggers ManifestStore.updateStoryStatus()
- [ ] ManifestStore calls SprintStatusWriter
- [ ] Shows brief success indicator or toast
- [ ] Shows error alert if write fails

**Technical Notes:**
- Wire onDrop to ManifestStore method
- ManifestStore updates local state immediately, then persists
- Consider optimistic update with rollback on failure

**Dependencies:** STORY-017, STORY-018

---

### EPIC-006: Design System View (Must Have)

Parse and display design tokens from UI_CONVENTIONS.md.

---

#### STORY-020: Implement DesignSystemParser

**Epic:** EPIC-006 Design System View
**Priority:** Must Have
**Points:** 5

**User Story:**
As a user
I want my design tokens parsed from UI_CONVENTIONS.md
So that I can see them visually rendered

**Acceptance Criteria:**
- [ ] Create `Services/DesignSystemParser.swift`
- [ ] Parse color definitions (hex values, names)
- [ ] Parse typography scale (font sizes, weights)
- [ ] Parse spacing values
- [ ] Handle multiple markdown formats (table, list, code block)
- [ ] Return DesignSystem model

**Technical Notes:**
- Multiple parser strategies with fallback
- Regex for hex colors: #[0-9A-Fa-f]{6}
- Gracefully return empty arrays if unparseable

**Dependencies:** STORY-005

---

#### STORY-021: Display Design Tokens Visually

**Epic:** EPIC-006 Design System View
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want to see my design system rendered visually
So that I can reference colors and typography without opening markdown

**Acceptance Criteria:**
- [ ] Color swatches with hex values and names
- [ ] Typography samples showing font styles
- [ ] Spacing scale visualization
- [ ] Reads from ManifestStore.designSystem
- [ ] Shows "No design system found" if file doesn't exist

**Technical Notes:**
- Color: Rectangle with fill + text label
- Typography: Text samples with applied font
- Spacing: Visual bars or boxes

**Dependencies:** STORY-020

---

### EPIC-007: Mockups (Must Have)

Configure mockups folder and display/open mockup files.

---

#### STORY-022: Implement MockupScanner Service

**Epic:** EPIC-007 Mockups
**Priority:** Must Have
**Points:** 3

**User Story:**
As a developer
I want a service that scans the mockups folder
So that the app knows what mockups exist

**Acceptance Criteria:**
- [ ] Create `Services/MockupScanner.swift`
- [ ] Implement `scan(folder:)` - returns [MockupFile]
- [ ] Identify file types (HTML, PNG, JPG, etc.)
- [ ] Generate thumbnails for images
- [ ] Handle missing folder gracefully

**Technical Notes:**
- Use FileManager to enumerate directory
- NSImage for thumbnail generation
- MockupFile model with url, name, type, thumbnail

**Dependencies:** STORY-005

---

#### STORY-023: Configure Mockups Folder in Settings

**Epic:** EPIC-007 Mockups
**Priority:** Must Have
**Points:** 2

**User Story:**
As a user
I want to configure my mockups folder location
So that Blueprint AI knows where to find my mockups

**Acceptance Criteria:**
- [ ] Settings has mockups folder picker
- [ ] Default: `{project_root}/mockups/`
- [ ] Persists setting in UserDefaults
- [ ] Validates folder exists

**Technical Notes:**
- Add to SettingsView (from STORY-003)
- NSOpenPanel for folder selection
- UserDefaults key per project or global

**Dependencies:** STORY-003

---

#### STORY-024: Display Mockups List

**Epic:** EPIC-007 Mockups
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want to see my mockups in a list with thumbnails
So that I can quickly find the one I need

**Acceptance Criteria:**
- [ ] Lists all mockup files from configured folder
- [ ] Shows thumbnails for images
- [ ] Shows file name and type
- [ ] Supports: .html, .png, .jpg, .jpeg, .gif, .webp, .pdf
- [ ] Empty state if no mockups

**Technical Notes:**
- Grid or list layout
- Lazy loading for thumbnails
- File type icons for non-images

**Dependencies:** STORY-022, STORY-023

---

#### STORY-025: Open Mockups in External Apps

**Epic:** EPIC-007 Mockups
**Priority:** Must Have
**Points:** 2

**User Story:**
As a user
I want to click a mockup to open it
So that I can view it in full detail

**Acceptance Criteria:**
- [ ] Clicking mockup opens in appropriate app
- [ ] HTML → Safari (or default browser)
- [ ] Images → Preview (or default image viewer)
- [ ] PDF → Preview
- [ ] Uses macOS default app associations

**Technical Notes:**
- NSWorkspace.shared.open(url)
- This handles default app routing automatically

**Dependencies:** STORY-024

---

### EPIC-008: Export (Should Have)

Generate Claude Code markdown files from project data.

---

#### STORY-026: Implement Export View

**Epic:** EPIC-008 Export
**Priority:** Should Have
**Points:** 3

**User Story:**
As a user
I want to export project data as markdown
So that Claude Code can read my Blueprint AI work

**Acceptance Criteria:**
- [ ] Shows list of exportable files (CLAUDE.md, FEATURES.md)
- [ ] Shows status (exists/doesn't exist, modified date)
- [ ] Export button per file
- [ ] Warns before overwriting existing files

**Technical Notes:**
- ExportView with file list
- Check FileManager for existing files
- Confirmation dialog for overwrite

**Dependencies:** STORY-007

---

#### STORY-027: Export CLAUDE.md and FEATURES.md

**Epic:** EPIC-008 Export
**Priority:** Should Have
**Points:** 3

**User Story:**
As a user
I want to generate Claude Code markdown files
So that Claude has context about my project

**Acceptance Criteria:**
- [ ] Implement `generateClaudeMd(from:)` in ExportEngine
- [ ] Implement `generateFeaturesMd(from:)` if needed
- [ ] Can preview content before writing
- [ ] Writes to project folder
- [ ] Success/error feedback

**Technical Notes:**
- Use existing ExportEngine or create if missing
- Template-based generation
- Include project name, features, architecture info

**Dependencies:** STORY-026

---

### EPIC-009: Research Panel (Must Have)

Display BMAD research files and allow adding new notes.

---

#### STORY-028: Parse Research Files

**Epic:** EPIC-009 Research Panel
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want my BMAD research files loaded automatically
So that I can see research context in Blueprint AI

**Acceptance Criteria:**
- [ ] Implement `readResearch(from:)` in BMADFileReader
- [ ] Reads docs/research-*.md files
- [ ] Parses frontmatter (title, date, tags, linked_features)
- [ ] Extracts content body
- [ ] Add research array to ManifestStore

**Technical Notes:**
- Use MarkdownParser for frontmatter extraction
- ResearchNote model with id, title, content, date, tags

**Dependencies:** STORY-005, STORY-007

---

#### STORY-029: Display Research Notes List

**Epic:** EPIC-009 Research Panel
**Priority:** Must Have
**Points:** 3

**User Story:**
As a user
I want to see my research notes in a list
So that I can reference research without opening files

**Acceptance Criteria:**
- [ ] Shows title, date, excerpt, tags
- [ ] Filter by tag works
- [ ] Shows feature links if defined
- [ ] Clicking shows full markdown content
- [ ] Remove BMAD Assistant panel from this view

**Technical Notes:**
- List with search/filter
- Detail view shows full content
- No AI chat - just content display

**Dependencies:** STORY-028

---

#### STORY-030: Implement ResearchWriter Service

**Epic:** EPIC-009 Research Panel
**Priority:** Must Have
**Points:** 3

**User Story:**
As a developer
I want a service to save research notes
So that user-added notes persist in BMAD format

**Acceptance Criteria:**
- [ ] Create `Services/ResearchWriter.swift` as actor
- [ ] Implement `save(note:to:)` - writes to docs/research-{title}-{date}.md
- [ ] Generates proper BMAD frontmatter
- [ ] Atomic writes for safety
- [ ] Returns URL of created file

**Technical Notes:**
- Sanitize title for filename
- Use ISO date format
- Follow architecture spec

**Dependencies:** STORY-028

---

#### STORY-031: Add Research Note UI

**Epic:** EPIC-009 Research Panel
**Priority:** Should Have
**Points:** 3

**User Story:**
As a user
I want to add new research notes via "+ Add Note"
So that I can capture research without leaving Blueprint AI

**Acceptance Criteria:**
- [ ] "+ Add Note" button opens entry sheet
- [ ] Fields: Title, content (markdown), tags
- [ ] Optional: Link to features
- [ ] Save button calls ResearchWriter
- [ ] New note appears in research list

**Technical Notes:**
- Sheet with form
- TextEditor for markdown content
- TagField or comma-separated input

**Dependencies:** STORY-029, STORY-030

---

### Infrastructure Stories

---

#### STORY-032: Define Data Models

**Epic:** Infrastructure
**Priority:** Must Have
**Points:** 3

**User Story:**
As a developer
I want all data models defined in Swift
So that the app has a clear type system

**Acceptance Criteria:**
- [ ] Create/update `Models/WorkflowStatus.swift`
- [ ] Create/update `Models/SprintStatus.swift` with Epic, StoryReference, StoryStatus
- [ ] Create/update `Models/Feature.swift`
- [ ] Create/update `Models/Story.swift`
- [ ] Create/update `Models/DesignSystem.swift` with ColorToken, TypographyToken, SpacingToken
- [ ] Create/update `Models/MockupFile.swift`
- [ ] Create/update `Models/ResearchNote.swift`
- [ ] All models match architecture spec

**Technical Notes:**
- Follow Swift data model definitions in architecture doc
- Codable for YAML parsing where needed
- Identifiable for SwiftUI lists

**Dependencies:** None (can start immediately)

---

#### STORY-033: Update Project Navigation Structure

**Epic:** Infrastructure
**Priority:** Must Have
**Points:** 2

**User Story:**
As a user
I want consistent sidebar navigation
So that I can easily move between views

**Acceptance Criteria:**
- [ ] Sidebar with: Dashboard, Features, Stories, Research, Design System, Mockups, Export
- [ ] Remove any chat-related navigation items
- [ ] Proper selection state and icons
- [ ] NavigationSplitView or similar for macOS

**Technical Notes:**
- Update ContentView and SidebarView
- SF Symbols for icons
- Match mockup design

**Dependencies:** STORY-002

---

#### STORY-034: Create Empty State Views

**Epic:** Infrastructure
**Priority:** Must Have
**Points:** 2

**User Story:**
As a user
I want helpful empty states when no data exists
So that I understand what's expected

**Acceptance Criteria:**
- [ ] Dashboard: "Open a BMAD project to get started"
- [ ] Features: "No features found. Create a PRD with Claude Code."
- [ ] Stories: "No sprint data. Run /sprint-planning with Claude Code."
- [ ] Research: "No research notes found."
- [ ] All empty states have helpful guidance

**Technical Notes:**
- Reusable EmptyStateView component
- Icon + title + description + optional action

**Dependencies:** STORY-007

---

#### STORY-035: Polish and Testing

**Epic:** Infrastructure
**Priority:** Must Have
**Points:** 5

**User Story:**
As a developer
I want the app to be polished and tested
So that it's ready for daily use

**Acceptance Criteria:**
- [ ] No compiler warnings
- [ ] All views display correctly
- [ ] Drag and drop works reliably
- [ ] File operations are robust
- [ ] Test with Blueprint AI's own BMAD files (dogfood)
- [ ] Fix any discovered issues

**Technical Notes:**
- Manual testing pass
- Dogfood with this project's files
- Fix edge cases discovered

**Dependencies:** All other stories

---

## Sprint Allocation

### Sprint 1 (Week 1) — Foundation

**Goal:** Remove chat code and establish project loading foundation

**Stories:** (22 points / 22 capacity)

| Story | Title | Points | Priority |
|-------|-------|--------|----------|
| STORY-032 | Define Data Models | 3 | Must Have |
| STORY-001 | Delete Chat Services | 3 | Must Have |
| STORY-002 | Delete Chat UI | 2 | Must Have |
| STORY-003 | Simplify Settings View | 3 | Must Have |
| STORY-004 | Simplify Onboarding | 2 | Must Have |
| STORY-005 | Implement BMADFileReader Service | 5 | Must Have |
| STORY-033 | Update Project Navigation Structure | 2 | Must Have |
| STORY-006 | Implement Open Project Flow | 2 | Must Have |

**Deliverable:** App compiles without chat code, can open and validate BMAD projects

---

### Sprint 2 (Week 2) — Core Loading & Dashboard

**Goal:** Complete project loading and display dashboard

**Stories:** (22 points / 22 capacity)

| Story | Title | Points | Priority |
|-------|-------|--------|----------|
| STORY-007 | Update ManifestStore for BMAD Loading | 5 | Must Have |
| STORY-009 | Read Sprint Status and Stories | 5 | Must Have |
| STORY-008 | Remember Last Opened Project | 2 | Should Have |
| STORY-010 | Display Phase Tracker | 3 | Must Have |
| STORY-011 | Display Project Statistics | 3 | Must Have |
| STORY-034 | Create Empty State Views | 2 | Must Have |
| STORY-012 | Show "What's Next" Recommendations | 2 | Should Have |

**Deliverable:** Dashboard shows real project data from BMAD files

---

### Sprint 3 (Week 3) — Stories Kanban (Key Feature)

**Goal:** Implement story Kanban with drag-to-update status

**Stories:** (22 points / 22 capacity)

| Story | Title | Points | Priority |
|-------|-------|--------|----------|
| STORY-016 | Display Stories in Kanban Columns | 5 | Must Have |
| STORY-017 | Implement Drag and Drop for Stories | 5 | Must Have |
| STORY-018 | Implement SprintStatusWriter Service | 5 | Must Have |
| STORY-019 | Wire Drag-Drop to Status Writer | 2 | Must Have |
| STORY-013 | Parse Features from PRD | 3 | Must Have |
| STORY-014 | Display Feature Cards Grid | 2 | Must Have |

**Deliverable:** Working Kanban board with persistent status updates

---

### Sprint 4 (Week 4) — Design System, Mockups, Research

**Goal:** Complete remaining core views

**Stories:** (22 points / 22 capacity)

| Story | Title | Points | Priority |
|-------|-------|--------|----------|
| STORY-020 | Implement DesignSystemParser | 5 | Must Have |
| STORY-021 | Display Design Tokens Visually | 3 | Must Have |
| STORY-022 | Implement MockupScanner Service | 3 | Must Have |
| STORY-023 | Configure Mockups Folder in Settings | 2 | Must Have |
| STORY-024 | Display Mockups List | 3 | Must Have |
| STORY-025 | Open Mockups in External Apps | 2 | Must Have |
| STORY-028 | Parse Research Files | 3 | Must Have |
| STORY-015 | Display Feature Details | 1 | Should Have |

**Deliverable:** All views functional with real data

---

### Sprint 5 (Week 5) — Research, Export & Polish

**Goal:** Complete research panel, export, and polish for release

**Stories:** (20 points / 22 capacity)

| Story | Title | Points | Priority |
|-------|-------|--------|----------|
| STORY-029 | Display Research Notes List | 3 | Must Have |
| STORY-030 | Implement ResearchWriter Service | 3 | Must Have |
| STORY-031 | Add Research Note UI | 3 | Should Have |
| STORY-026 | Implement Export View | 3 | Should Have |
| STORY-027 | Export CLAUDE.md and FEATURES.md | 3 | Should Have |
| STORY-035 | Polish and Testing | 5 | Must Have |

**Deliverable:** Complete app ready for daily use

---

## Epic Traceability

| Epic ID | Epic Name | Stories | Total Points | Sprint |
|---------|-----------|---------|--------------|--------|
| EPIC-001 | Pivot Cleanup | STORY-001, 002, 003, 004 | 10 | Sprint 1 |
| EPIC-002 | Project Loading | STORY-005, 006, 007, 008, 009 | 20 | Sprint 1-2 |
| EPIC-003 | Dashboard | STORY-010, 011, 012 | 9 | Sprint 2 |
| EPIC-004 | Features View | STORY-013, 014, 015 | 8 | Sprint 3-4 |
| EPIC-005 | Stories Kanban | STORY-016, 017, 018, 019 | 17 | Sprint 3 |
| EPIC-006 | Design System | STORY-020, 021 | 8 | Sprint 4 |
| EPIC-007 | Mockups | STORY-022, 023, 024, 025 | 10 | Sprint 4 |
| EPIC-008 | Export | STORY-026, 027 | 6 | Sprint 5 |
| EPIC-009 | Research Panel | STORY-028, 029, 030, 031 | 12 | Sprint 4-5 |
| Infrastructure | - | STORY-032, 033, 034, 035 | 12 | Sprint 1-2, 5 |

**Total: 35 stories, 108 points**

---

## Functional Requirements Coverage

| FR ID | FR Name | Story | Sprint |
|-------|---------|-------|--------|
| FR-001 | Open BMAD Project Folder | STORY-006 | 1 |
| FR-002 | Auto-Detect BMAD File Structure | STORY-005, STORY-009 | 1-2 |
| FR-003 | Display Phase Tracker | STORY-010 | 2 |
| FR-004 | Display Project Statistics | STORY-011 | 2 |
| FR-005 | Show "What's Next" Recommendations | STORY-012 | 2 |
| FR-006 | Display Feature Cards | STORY-013, STORY-014 | 3 |
| FR-007 | Display Feature Details | STORY-015 | 4 |
| FR-008 | Display Stories in Kanban | STORY-016 | 3 |
| FR-009 | Update Story Status via Drag | STORY-017, STORY-019 | 3 |
| FR-010 | Write Status to sprint-status.yaml | STORY-018 | 3 |
| FR-011 | Parse UI_CONVENTIONS.md | STORY-020 | 4 |
| FR-012 | Display Design Tokens Visually | STORY-021 | 4 |
| FR-013 | Configure Mockups Folder | STORY-023 | 4 |
| FR-014 | Display Mockups List | STORY-024 | 4 |
| FR-015 | Open Mockups in External Apps | STORY-025 | 4 |
| FR-016 | Export Claude Code Markdown | STORY-026, STORY-027 | 5 |
| FR-017 | Remove Chat Functionality | STORY-001, STORY-002 | 1 |
| FR-018 | Simplify Settings | STORY-003 | 1 |
| FR-019 | Simplify Onboarding | STORY-004 | 1 |
| FR-020 | Remember Last Opened Project | STORY-008 | 2 |
| FR-021 | Display Research Notes | STORY-028, STORY-029 | 4-5 |
| FR-022 | Add Research Note | STORY-030, STORY-031 | 5 |

**All 22 FRs covered.**

---

## Risks and Mitigation

**High:**
- **UI_CONVENTIONS.md format variations** — Multiple parser strategies with fallback; test with real files
- **Sprint-status.yaml creation** — Follow BMAD template; test create-from-scratch flow

**Medium:**
- **Concurrent editing (app + Claude Code)** — Atomic writes, conflict detection, user warning
- **Markdown parsing edge cases** — Graceful degradation; show "couldn't parse" not crash

**Low:**
- **Large project performance** — Async loading, lazy rendering; test with real projects
- **macOS version compatibility** — Test on 14.x and 15.x; avoid deprecated APIs

---

## Dependencies

**Internal:**
- STORY-005 (BMADFileReader) is foundation for all file loading
- STORY-007 (ManifestStore) is foundation for all views
- STORY-001/002 (Pivot cleanup) must complete before major new work

**External:**
- Yams library (already in project)
- swift-markdown library (already in project)

---

## Definition of Done

For a story to be considered complete:
- [ ] Code implemented and committed
- [ ] App compiles without warnings
- [ ] Feature works as described in acceptance criteria
- [ ] UI matches design intent (dark mode, Theme colors)
- [ ] Edge cases handled (empty states, errors)
- [ ] Tested with real BMAD files (dogfood)

---

## Next Steps

**Immediate:** Begin Sprint 1

Run `/dev-story STORY-032` to start with data models, or `/dev-story STORY-001` to begin pivot cleanup.

**Recommended order for Sprint 1:**
1. STORY-032 (Data Models) — Foundation for everything
2. STORY-001 (Delete Chat Services) — Clear the decks
3. STORY-002 (Delete Chat UI) — Remove UI references
4. STORY-003 (Simplify Settings) — Clean up settings
5. STORY-004 (Simplify Onboarding) — Clean up onboarding
6. STORY-005 (BMADFileReader) — Core service
7. STORY-033 (Navigation Structure) — Update nav
8. STORY-006 (Open Project Flow) — Wire it up

---

**This plan was created using BMAD Method v6 - Phase 4 (Implementation Planning)**

*To continue: Run `/dev-story STORY-XXX` to implement a specific story.*
