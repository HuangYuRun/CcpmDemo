//
//  CriticalChainCalculator.swift
//  CcpmDemo
//
//  CCPM 关键链计算引擎
//

import Foundation

/// 关键链计算器 - CCPM核心算法
class CriticalChainCalculator {

    // MARK: - 主要计算方法

    /// 计算项目的关键链和缓冲区
    /// - Parameter project: 项目对象
    /// - Returns: 更新后的项目（包含关键链和缓冲区）
    static func calculateCriticalChain(for project: Project) -> Project {
        var updatedProject = project

        // 1. 计算每个任务的最早开始时间（正向计算）
        let (earliestStartTimes, latestStartTimes) = calculateTaskTimes(for: updatedProject)

        // 2. 识别关键链
        let criticalChainIds = identifyCriticalChain(
            tasks: updatedProject.tasks,
            earliestStart: earliestStartTimes,
            latestStart: latestStartTimes
        )
        updatedProject.criticalChainTaskIds = criticalChainIds

        // 3. 更新任务的关键链标记
        for i in 0..<updatedProject.tasks.count {
            updatedProject.tasks[i].isOnCriticalChain = criticalChainIds.contains(updatedProject.tasks[i].id)
        }

        // 4. 计算并设置任务的计划日期
        updatedProject = setTaskSchedule(
            project: updatedProject,
            earliestStart: earliestStartTimes
        )

        // 5. 计算项目缓冲区
        let projectBuffer = calculateProjectBuffer(
            project: updatedProject,
            criticalChainIds: criticalChainIds
        )
        updatedProject.projectBuffer = projectBuffer

        // 6. 计算接驳缓冲区
        let feedingBuffers = calculateFeedingBuffers(
            project: updatedProject,
            criticalChainIds: criticalChainIds,
            earliestStart: earliestStartTimes
        )
        updatedProject.feedingBuffers = feedingBuffers

        // 7. 计算项目结束日期（关键链 + 项目缓冲区）
        if let lastTask = updatedProject.tasks.last(where: { criticalChainIds.contains($0.id) }),
           let endDate = lastTask.plannedEndDate {
            let projectEndDate = Calendar.current.date(
                byAdding: .day,
                value: Int(projectBuffer.size),
                to: endDate
            )
            updatedProject.plannedEndDate = projectEndDate
        }

        return updatedProject
    }

    // MARK: - 计算任务时间

    /// 计算任务的最早开始时间和最晚开始时间
    private static func calculateTaskTimes(for project: Project) -> (
        earliestStart: [UUID: Double],
        latestStart: [UUID: Double]
    ) {
        var earliestStart: [UUID: Double] = [:]
        var latestStart: [UUID: Double] = [:]

        // 构建任务字典便于查找
        let taskDict = Dictionary(uniqueKeysWithValues: project.tasks.map { ($0.id, $0) })

        // 正向计算 - 最早开始时间（从起点到终点）
        func calculateEarliestStart(_ task: Task) -> Double {
            if let cached = earliestStart[task.id] {
                return cached
            }

            var maxPredecessorEnd: Double = 0

            for predecessorId in task.predecessorIds {
                if let predecessor = taskDict[predecessorId] {
                    let predecessorStart = calculateEarliestStart(predecessor)
                    let predecessorEnd = predecessorStart + predecessor.duration
                    maxPredecessorEnd = max(maxPredecessorEnd, predecessorEnd)
                }
            }

            earliestStart[task.id] = maxPredecessorEnd
            return maxPredecessorEnd
        }

        // 对所有任务计算最早开始时间
        for task in project.tasks {
            _ = calculateEarliestStart(task)
        }

        // 找到项目总长度
        let projectLength = project.tasks.reduce(0.0) { maxEnd, task in
            let taskStart = earliestStart[task.id] ?? 0
            let taskEnd = taskStart + task.duration
            return max(maxEnd, taskEnd)
        }

        // 反向计算 - 最晚开始时间（从终点到起点）
        func calculateLatestStart(_ task: Task) -> Double {
            if let cached = latestStart[task.id] {
                return cached
            }

            var minSuccessorStart: Double = projectLength

            if task.successorIds.isEmpty {
                // 没有后续任务，使用项目长度
                minSuccessorStart = projectLength - task.duration
            } else {
                for successorId in task.successorIds {
                    if let successor = taskDict[successorId] {
                        let successorStart = calculateLatestStart(successor)
                        minSuccessorStart = min(minSuccessorStart, successorStart - task.duration)
                    }
                }
            }

            latestStart[task.id] = minSuccessorStart
            return minSuccessorStart
        }

        // 对所有任务计算最晚开始时间
        for task in project.tasks {
            _ = calculateLatestStart(task)
        }

        return (earliestStart, latestStart)
    }

    // MARK: - 识别关键链

    /// 识别关键链 - 浮动时间为0的任务路径
    private static func identifyCriticalChain(
        tasks: [Task],
        earliestStart: [UUID: Double],
        latestStart: [UUID: Double]
    ) -> [UUID] {
        // 浮动时间 = 最晚开始时间 - 最早开始时间
        let slack = tasks.map { task -> (UUID, Double) in
            let early = earliestStart[task.id] ?? 0
            let late = latestStart[task.id] ?? 0
            return (task.id, late - early)
        }

        // 关键链是浮动时间接近0的任务（允许小误差）
        let criticalTasks = slack.filter { $0.1 < 0.01 }.map { $0.0 }

        return criticalTasks
    }

    // MARK: - 设置任务日程

    /// 根据计算结果设置任务的计划开始和结束日期
    private static func setTaskSchedule(
        project: Project,
        earliestStart: [UUID: Double]
    ) -> Project {
        var updatedProject = project
        let calendar = Calendar.current

        for i in 0..<updatedProject.tasks.count {
            let task = updatedProject.tasks[i]
            let startDays = earliestStart[task.id] ?? 0

            // 计算计划开始日期
            let plannedStart = calendar.date(
                byAdding: .day,
                value: Int(startDays),
                to: project.plannedStartDate
            ) ?? project.plannedStartDate

            // 计算计划结束日期
            let plannedEnd = calendar.date(
                byAdding: .day,
                value: Int(task.duration),
                to: plannedStart
            ) ?? plannedStart

            updatedProject.tasks[i].plannedStartDate = plannedStart
            updatedProject.tasks[i].plannedEndDate = plannedEnd
        }

        return updatedProject
    }

    // MARK: - 计算缓冲区

    /// 计算项目缓冲区（通常为关键链长度的50%）
    private static func calculateProjectBuffer(
        project: Project,
        criticalChainIds: [UUID]
    ) -> Buffer {
        // 计算关键链总长度
        let criticalChainLength = project.tasks
            .filter { criticalChainIds.contains($0.id) }
            .reduce(0.0) { $0 + $1.duration }

        // 项目缓冲区 = 关键链长度的50%
        let bufferSize = criticalChainLength * 0.5

        return Buffer(
            type: .project,
            name: "项目缓冲区",
            size: bufferSize,
            relatedTaskIds: criticalChainIds
        )
    }

    /// 计算接驳缓冲区
    private static func calculateFeedingBuffers(
        project: Project,
        criticalChainIds: [UUID],
        earliestStart: [UUID: Double]
    ) -> [Buffer] {
        var feedingBuffers: [Buffer] = []

        // 找出所有非关键链路径
        let nonCriticalTasks = project.tasks.filter { !criticalChainIds.contains($0.id) }

        // 对每条非关键链路径，找出汇入关键链的点
        var processedPaths: Set<UUID> = []

        for task in nonCriticalTasks {
            // 跳过已处理的任务
            if processedPaths.contains(task.id) {
                continue
            }

            // 检查此任务是否汇入关键链
            let feedsIntoCriticalChain = task.successorIds.contains { criticalChainIds.contains($0) }

            if feedsIntoCriticalChain {
                // 找出这条路径的所有任务
                var pathTasks: [Task] = []
                var currentTask: Task? = task

                while let current = currentTask, !criticalChainIds.contains(current.id) {
                    pathTasks.append(current)
                    processedPaths.insert(current.id)

                    // 找前置任务
                    currentTask = nil
                    for predecessorId in current.predecessorIds {
                        if let pred = project.tasks.first(where: { $0.id == predecessorId }),
                           !criticalChainIds.contains(pred.id) {
                            currentTask = pred
                            break
                        }
                    }
                }

                // 计算这条路径的总长度
                let pathLength = pathTasks.reduce(0.0) { $0 + $1.duration }

                // 接驳缓冲区 = 路径长度的50%
                let bufferSize = pathLength * 0.5

                let feedingBuffer = Buffer(
                    type: .feeding,
                    name: "接驳缓冲区 - \(task.name)",
                    size: bufferSize,
                    relatedTaskIds: pathTasks.map { $0.id }
                )

                feedingBuffers.append(feedingBuffer)
            }
        }

        return feedingBuffers
    }

    // MARK: - 缓冲区监控

    /// 更新缓冲区消耗
    static func updateBufferConsumption(project: Project) -> Project {
        var updatedProject = project

        // 更新项目缓冲区
        if var projectBuffer = updatedProject.projectBuffer {
            let consumed = calculateBufferConsumption(
                buffer: projectBuffer,
                tasks: updatedProject.tasks
            )
            projectBuffer.consumed = consumed
            updatedProject.projectBuffer = projectBuffer
        }

        // 更新接驳缓冲区
        for i in 0..<updatedProject.feedingBuffers.count {
            let consumed = calculateBufferConsumption(
                buffer: updatedProject.feedingBuffers[i],
                tasks: updatedProject.tasks
            )
            updatedProject.feedingBuffers[i].consumed = consumed
        }

        return updatedProject
    }

    /// 计算缓冲区消耗量
    private static func calculateBufferConsumption(buffer: Buffer, tasks: [Task]) -> Double {
        var totalDelay: Double = 0

        for taskId in buffer.relatedTaskIds {
            if let task = tasks.first(where: { $0.id == taskId }) {
                // 如果任务延迟，累加延迟时间
                if let plannedEnd = task.plannedEndDate,
                   let actualEnd = task.actualEndDate {
                    let delay = actualEnd.timeIntervalSince(plannedEnd) / (24 * 3600)
                    if delay > 0 {
                        totalDelay += delay
                    }
                } else if task.status == .inProgress,
                          let plannedEnd = task.plannedEndDate,
                          Date() > plannedEnd {
                    // 进行中的任务，如果已过期
                    let delay = Date().timeIntervalSince(plannedEnd) / (24 * 3600)
                    totalDelay += delay
                }
            }
        }

        return totalDelay
    }
}
