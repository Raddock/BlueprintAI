# Blueprint AI

A native macOS application for visualizing and tracking software projects that use the [BMAD Method](https://github.com/bmadcode/BMAD-METHOD) (Business Method for AI-Driven Development).

![macOS](https://img.shields.io/badge/macOS-14.0%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## What is Blueprint AI?

Blueprint AI is a read-only dashboard for BMAD projects. It parses your project's BMAD documents (product briefs, PRDs, architecture docs, sprint plans) and presents them in a visual, navigable interface.

**Key Features:**
- **Dashboard** — Project phase tracking, sprint metrics, velocity charts
- **Stories Kanban** — View stories by status with epic filtering
- **Architecture View** — Browse parsed architecture documents
- **Design System** — Visual display of design tokens from UI conventions
- **Research Notes** — Browse research documents with markdown preview
- **Features Grid** — View feature cards parsed from PRD
- **Auto-Refresh** — Monitors project folder and updates when files change

## Screenshots

*Coming soon*

## Requirements

- macOS 14.0 (Sonoma) or later
- A project folder with BMAD documents (`blueprint.yaml`, `docs/` folder with BMAD outputs)

## Installation

### From Source

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/BlueprintAI.git
   cd BlueprintAI
   ```

2. Open in Xcode:
   ```bash
   open "Blueprint AI.xcodeproj"
   ```

3. Build and run (⌘R)

### From Releases

*Pre-built releases coming soon*

## Usage

1. Launch Blueprint AI
2. Open a project folder containing BMAD documents (File → Open Project or ⌘O)
3. Navigate using the sidebar: Dashboard, Research, Features, Architecture, Design System, Stories

The app monitors your project folder and automatically refreshes when files change.

## BMAD Document Structure

Blueprint AI expects projects to follow the BMAD Method structure:

```
your-project/
├── blueprint.yaml              # Project manifest
├── docs/
│   ├── product-brief-*.md      # Product brief
│   ├── prd-*.md                # Product Requirements Document
│   ├── architecture-*.md       # Architecture document
│   ├── sprint-plan-*.md        # Sprint planning document
│   ├── sprint-status.yaml      # Sprint tracking data
│   └── bmm-workflow-status.yaml # BMAD workflow progress
├── mockups/                    # UI mockups (optional)
└── UI_CONVENTIONS.md           # Design system tokens (optional)
```

## Tech Stack

- **Language:** Swift 5.9
- **UI Framework:** SwiftUI
- **YAML Parsing:** [Yams](https://github.com/jpsim/Yams)
- **Markdown:** swift-markdown

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [BMAD Method](https://github.com/bmadcode/BMAD-METHOD) by BMad Code
- Built with assistance from Claude Code

## Author

Andrew Burwell - [MacObservatory](https://github.com/MacObservatory)
