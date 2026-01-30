//
//  SprintStatus.swift
//  Blueprint AI
//
//  Sprint tracking model for sprint-status.yaml
//

import Foundation

/// Sprint status from sprint-status.yaml
struct SprintStatus: Codable {
    var version: String?
    var projectName: String
    var projectLevel: Int?
    var currentSprint: Int
    var sprintPlanPath: String?
    var sprints: [Sprint]
    var metrics: SprintMetrics?
    var team: TeamInfo?

    enum CodingKeys: String, CodingKey {
        case version
        case projectName = "project_name"
        case projectLevel = "project_level"
        case currentSprint = "current_sprint"
        case sprintPlanPath = "sprint_plan_path"
        case sprints, metrics, team
    }

    /// Get sprint by number
    func sprint(number: Int) -> Sprint? {
        sprints.first { $0.sprintNumber == number }
    }

    /// Current active sprint
    var activeSprint: Sprint? {
        sprint(number: currentSprint)
    }

    /// All stories across all sprints
    var allStories: [StoryReference] {
        sprints.flatMap { sprint in
            sprint.stories
        }
    }

    /// Computed metrics from all sprints
    var computedMetrics: SprintMetrics {
        let allStories = self.allStories
        // Compute velocity history from sprints if not provided
        let velocityHistory = metrics?.velocityHistory ?? sprints.map { sprint in
            VelocityEntry(sprint: sprint.sprintNumber, completedPoints: sprint.completedPoints ?? 0)
        }
        return SprintMetrics(
            totalStories: allStories.count,
            totalPoints: allStories.reduce(0) { $0 + ($1.points ?? 0) },
            storiesComplete: allStories.filter { $0.status == .done }.count,
            storiesInProgress: allStories.filter { $0.status == .inProgress }.count,
            storiesNotStarted: allStories.filter { $0.status == .notStarted }.count,
            velocityHistory: velocityHistory,
            rollingAverageVelocity: metrics?.rollingAverageVelocity
        )
    }
}

/// A single sprint
struct Sprint: Codable, Identifiable {
    var id: Int { sprintNumber }
    var sprintNumber: Int
    var name: String?
    var goal: String?
    var startDate: String?
    var endDate: String?
    var capacityPoints: Int?
    var committedPoints: Int?
    var completedPoints: Int?
    var status: SprintRunStatus
    var stories: [StoryReference]
    var epics: [Epic]?

    enum CodingKeys: String, CodingKey {
        case sprintNumber = "sprint_number"
        case name, goal, status, stories, epics
        case startDate = "start_date"
        case endDate = "end_date"
        case capacityPoints = "capacity_points"
        case committedPoints = "committed_points"
        case completedPoints = "completed_points"
    }

    /// Completion percentage for this sprint
    var completionPercentage: Double {
        guard !stories.isEmpty else { return 0 }
        let complete = stories.filter { $0.status == .done }.count
        return Double(complete) / Double(stories.count) * 100
    }

    /// Points completed in this sprint
    var pointsCompleted: Int {
        stories.filter { $0.status == .done }
            .reduce(0) { $0 + ($1.points ?? 0) }
    }
}

/// Sprint execution status
enum SprintRunStatus: String, Codable {
    case notStarted = "not_started"
    case inProgress = "in_progress"
    case complete = "complete"

    var displayName: String {
        switch self {
        case .notStarted: return "Not Started"
        case .inProgress: return "In Progress"
        case .complete: return "Complete"
        }
    }
}

/// An epic grouping stories
struct Epic: Codable, Identifiable {
    var id: String
    var name: String
    var stories: [StoryReference]?

    enum CodingKeys: String, CodingKey {
        case id, name, stories
    }
}

/// Lightweight story reference in sprint-status.yaml
struct StoryReference: Codable, Identifiable {
    var id: String
    var title: String
    var epic: String?
    var points: Int?
    var status: StoryStatus
    var completionDate: String?

    enum CodingKeys: String, CodingKey {
        case id, title, epic, points, status
        case completionDate = "completion_date"
    }
}

/// Story status aligned with BMAD sprint tracking
enum StoryStatus: String, Codable, CaseIterable, Hashable {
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

    /// Column index for Kanban display (0-3)
    /// Groups devComplete and codeReview into column 2
    var columnIndex: Int {
        switch self {
        case .notStarted: return 0
        case .inProgress: return 1
        case .devComplete, .codeReview: return 2
        case .done: return 3
        }
    }

    /// Column name for Kanban
    var columnName: String {
        switch self {
        case .notStarted: return "Not Started"
        case .inProgress: return "In Progress"
        case .devComplete, .codeReview: return "Review"
        case .done: return "Done"
        }
    }

    /// Color for status display
    var colorName: String {
        switch self {
        case .notStarted: return "secondary"
        case .inProgress: return "warning"
        case .devComplete, .codeReview: return "purple"
        case .done: return "success"
        }
    }
}

/// Sprint metrics summary
struct SprintMetrics: Codable {
    var totalStories: Int
    var totalPoints: Int?
    var storiesComplete: Int
    var storiesInProgress: Int
    var storiesNotStarted: Int
    var velocityHistory: [VelocityEntry]?
    var rollingAverageVelocity: Double?

    enum CodingKeys: String, CodingKey {
        case totalStories = "total_stories"
        case totalPoints = "total_points"
        case storiesComplete = "stories_complete"
        case storiesInProgress = "stories_in_progress"
        case storiesNotStarted = "stories_not_started"
        case velocityHistory = "velocity_history"
        case rollingAverageVelocity = "rolling_average_velocity"
    }

    /// Completion percentage
    var completionPercentage: Double {
        guard totalStories > 0 else { return 0 }
        return Double(storiesComplete) / Double(totalStories) * 100
    }

    /// Points completed per sprint as array
    var velocityPoints: [Int] {
        velocityHistory?.map { $0.completedPoints } ?? []
    }
}

/// Velocity history entry
struct VelocityEntry: Codable {
    var sprint: Int
    var completedPoints: Int

    enum CodingKeys: String, CodingKey {
        case sprint
        case completedPoints = "completed_points"
    }
}

/// Team information for capacity planning
struct TeamInfo: Codable {
    var size: Int
    var sprintLengthWeeks: Int
    var capacityPerSprint: Int

    enum CodingKeys: String, CodingKey {
        case size
        case sprintLengthWeeks = "sprint_length_weeks"
        case capacityPerSprint = "capacity_per_sprint"
    }
}
