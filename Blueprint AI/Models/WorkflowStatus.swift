//
//  WorkflowStatus.swift
//  Blueprint AI
//
//  BMAD workflow status model for phase tracking
//

import Foundation

/// BMAD workflow status from bmm-workflow-status.yaml
struct WorkflowStatus: Codable {
    var projectName: String
    var projectType: String
    var projectLevel: Int
    var lastUpdated: Date
    var phases: [WorkflowPhase]

    enum CodingKeys: String, CodingKey {
        case projectName = "project_name"
        case projectType = "project_type"
        case projectLevel = "project_level"
        case lastUpdated = "last_updated"
        case phases = "workflow_status"
    }

    /// Get phase by name
    func phase(named name: String) -> WorkflowPhase? {
        phases.first { $0.name == name }
    }

    /// Get all phases for a specific phase number
    func phases(inPhase phaseNumber: Int) -> [WorkflowPhase] {
        phases.filter { $0.phase == phaseNumber }
    }

    /// Current active phase number (first incomplete required phase)
    var currentPhaseNumber: Int {
        for phase in phases where !phase.isComplete && phase.isRequired {
            return phase.phase
        }
        return 4 // Implementation if all complete
    }

    /// Overall completion percentage
    var completionPercentage: Double {
        let required = phases.filter { $0.isRequired }
        guard !required.isEmpty else { return 100 }
        let complete = required.filter { $0.isComplete }.count
        return Double(complete) / Double(required.count) * 100
    }
}

/// A single workflow phase from BMAD
struct WorkflowPhase: Codable, Identifiable {
    var id: String { name }
    var name: String
    var phase: Int
    var status: String
    var description: String

    enum CodingKeys: String, CodingKey {
        case name, phase, status, description
    }

    /// Whether this phase is complete (status is a file path)
    var isComplete: Bool {
        !["required", "optional", "conditional", "skipped", "recommended"].contains(status)
    }

    /// Whether this phase is required
    var isRequired: Bool {
        status == "required" || status == "conditional" || isComplete
    }

    /// Whether this phase is optional
    var isOptional: Bool {
        status == "optional" || status == "recommended"
    }

    /// Whether this phase was skipped
    var isSkipped: Bool {
        status == "skipped"
    }

    /// The output file path if complete
    var outputPath: String? {
        isComplete ? status : nil
    }

    /// Display name for the phase
    var displayName: String {
        name.split(separator: "-")
            .map { $0.capitalized }
            .joined(separator: " ")
    }

    /// Phase category name
    var phaseName: String {
        switch phase {
        case 1: return "Analysis"
        case 2: return "Planning"
        case 3: return "Solutioning"
        case 4: return "Implementation"
        default: return "Phase \(phase)"
        }
    }
}

// MARK: - BMAD Phase Constants

extension WorkflowPhase {
    /// Standard BMAD phase names
    enum Name {
        static let productBrief = "product-brief"
        static let brainstorm = "brainstorm-project"
        static let research = "research"
        static let prd = "prd"
        static let techSpec = "tech-spec"
        static let uxDesign = "create-ux-design"
        static let architecture = "architecture"
        static let solutioningGateCheck = "solutioning-gate-check"
        static let sprintPlanning = "sprint-planning"
    }
}
