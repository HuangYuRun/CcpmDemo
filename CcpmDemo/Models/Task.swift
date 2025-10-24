//
//  Task.swift
//  CcpmDemo
//
//  CCPM 任务模型
//

import Foundation

/// 任务状态
enum TaskStatus: String, Codable, CaseIterable {
    case notStarted = "未开始"
    case inProgress = "进行中"
    case completed = "已完成"
    case blocked = "阻塞"
}

/// CCPM 任务模型
struct Task: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String

    /// 任务持续时间（天）- 使用50%可信度估算
    var duration: Double

    /// 任务状态
    var status: TaskStatus

    /// 实际开始日期
    var actualStartDate: Date?

    /// 实际完成日期
    var actualEndDate: Date?

    /// 计划开始日期（由CCPM算法计算）
    var plannedStartDate: Date?

    /// 计划结束日期（由CCPM算法计算）
    var plannedEndDate: Date?

    /// 是否在关键链上
    var isOnCriticalChain: Bool

    /// 前置任务ID列表
    var predecessorIds: [UUID]

    /// 后续任务ID列表
    var successorIds: [UUID]

    /// 负责人
    var assignee: String

    /// 完成百分比（0-100）
    var completionPercentage: Double

    init(
        id: UUID = UUID(),
        name: String,
        description: String = "",
        duration: Double,
        status: TaskStatus = .notStarted,
        isOnCriticalChain: Bool = false,
        predecessorIds: [UUID] = [],
        successorIds: [UUID] = [],
        assignee: String = "",
        completionPercentage: Double = 0
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.duration = duration
        self.status = status
        self.isOnCriticalChain = isOnCriticalChain
        self.predecessorIds = predecessorIds
        self.successorIds = successorIds
        self.assignee = assignee
        self.completionPercentage = completionPercentage
    }
}

// MARK: - 任务扩展方法
extension Task {
    /// 任务是否已完成
    var isCompleted: Bool {
        status == .completed
    }

    /// 任务是否延迟
    var isDelayed: Bool {
        guard let planned = plannedEndDate, !isCompleted else { return false }
        return Date() > planned
    }

    /// 剩余工作时长
    var remainingDuration: Double {
        duration * (1 - completionPercentage / 100)
    }
}
