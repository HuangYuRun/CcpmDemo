//
//  Project.swift
//  CcpmDemo
//
//  CCPM 项目模型
//

import Foundation

/// 项目状态
enum ProjectStatus: String, Codable, CaseIterable {
    case planning = "计划中"
    case active = "进行中"
    case onHold = "暂停"
    case completed = "已完成"
    case cancelled = "已取消"
}

/// CCPM 项目模型
struct Project: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String

    /// 项目状态
    var status: ProjectStatus

    /// 创建日期
    var createdDate: Date

    /// 计划开始日期
    var plannedStartDate: Date

    /// 计划结束日期（基于关键链计算）
    var plannedEndDate: Date?

    /// 实际开始日期
    var actualStartDate: Date?

    /// 实际结束日期
    var actualEndDate: Date?

    /// 项目任务列表
    var tasks: [Task]

    /// 项目缓冲区
    var projectBuffer: Buffer?

    /// 接驳缓冲区列表
    var feedingBuffers: [Buffer]

    /// 关键链任务ID列表（由算法计算）
    var criticalChainTaskIds: [UUID]

    /// 项目经理
    var projectManager: String

    init(
        id: UUID = UUID(),
        name: String,
        description: String = "",
        status: ProjectStatus = .planning,
        createdDate: Date = Date(),
        plannedStartDate: Date = Date(),
        tasks: [Task] = [],
        feedingBuffers: [Buffer] = [],
        criticalChainTaskIds: [UUID] = [],
        projectManager: String = ""
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.status = status
        self.createdDate = createdDate
        self.plannedStartDate = plannedStartDate
        self.tasks = tasks
        self.feedingBuffers = feedingBuffers
        self.criticalChainTaskIds = criticalChainTaskIds
        self.projectManager = projectManager
    }
}

// MARK: - 项目扩展方法
extension Project {
    /// 项目完成百分比
    var completionPercentage: Double {
        guard !tasks.isEmpty else { return 0 }
        let totalCompletion = tasks.reduce(0) { $0 + $1.completionPercentage }
        return totalCompletion / Double(tasks.count)
    }

    /// 关键链任务
    var criticalChainTasks: [Task] {
        tasks.filter { criticalChainTaskIds.contains($0.id) }
    }

    /// 非关键链任务
    var nonCriticalChainTasks: [Task] {
        tasks.filter { !criticalChainTaskIds.contains($0.id) }
    }

    /// 项目是否延期
    var isDelayed: Bool {
        guard let planned = plannedEndDate, status != .completed else { return false }
        return Date() > planned
    }

    /// 所有缓冲区
    var allBuffers: [Buffer] {
        var buffers = feedingBuffers
        if let pb = projectBuffer {
            buffers.append(pb)
        }
        return buffers
    }

    /// 项目健康度（基于缓冲区状态）
    var healthScore: Double {
        let buffers = allBuffers
        guard !buffers.isEmpty else { return 100 }

        let totalConsumption = buffers.reduce(0.0) { $0 + $1.consumptionPercentage }
        let avgConsumption = totalConsumption / Double(buffers.count)

        return max(0, 100 - avgConsumption)
    }
}
