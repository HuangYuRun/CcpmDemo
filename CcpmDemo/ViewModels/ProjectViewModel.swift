//
//  ProjectViewModel.swift
//  CcpmDemo
//
//  项目管理 ViewModel
//

import Foundation
import SwiftUI

/// 项目管理视图模型
class ProjectViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var selectedProject: Project?

    init() {
        // 加载示例数据
        loadSampleData()
    }

    // MARK: - 项目管理

    /// 添加新项目
    func addProject(_ project: Project) {
        projects.append(project)
    }

    /// 更新项目
    func updateProject(_ project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
        }
    }

    /// 删除项目
    func deleteProject(_ project: Project) {
        projects.removeAll { $0.id == project.id }
    }

    // MARK: - 任务管理

    /// 添加任务到项目
    func addTask(_ task: Task, to project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index].tasks.append(task)
            recalculateCriticalChain(for: projects[index])
        }
    }

    /// 更新任务
    func updateTask(_ task: Task, in project: Project) {
        if let projectIndex = projects.firstIndex(where: { $0.id == project.id }),
           let taskIndex = projects[projectIndex].tasks.firstIndex(where: { $0.id == task.id }) {
            projects[projectIndex].tasks[taskIndex] = task
            recalculateCriticalChain(for: projects[projectIndex])
        }
    }

    /// 删除任务
    func deleteTask(_ task: Task, from project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index].tasks.removeAll { $0.id == task.id }

            // 移除其他任务中对此任务的引用
            for i in 0..<projects[index].tasks.count {
                projects[index].tasks[i].predecessorIds.removeAll { $0 == task.id }
                projects[index].tasks[i].successorIds.removeAll { $0 == task.id }
            }

            recalculateCriticalChain(for: projects[index])
        }
    }

    // MARK: - 关键链计算

    /// 重新计算项目的关键链
    func recalculateCriticalChain(for project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            let updatedProject = CriticalChainCalculator.calculateCriticalChain(for: projects[index])
            projects[index] = updatedProject

            // 如果这是当前选中的项目，也更新它
            if selectedProject?.id == project.id {
                selectedProject = updatedProject
            }
        }
    }

    /// 更新缓冲区消耗
    func updateBufferConsumption(for project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            let updatedProject = CriticalChainCalculator.updateBufferConsumption(project: projects[index])
            projects[index] = updatedProject

            if selectedProject?.id == project.id {
                selectedProject = updatedProject
            }
        }
    }

    // MARK: - 示例数据

    /// 加载示例项目数据
    private func loadSampleData() {
        // 创建示例项目
        var sampleProject = Project(
            name: "移动应用开发项目",
            description: "开发一款iOS移动应用的示例项目",
            status: .active,
            plannedStartDate: Date(),
            projectManager: "张经理"
        )

        // 创建示例任务
        let task1 = Task(
            name: "需求分析",
            description: "收集和分析用户需求",
            duration: 5,
            status: .completed,
            predecessorIds: [],
            assignee: "产品经理",
            completionPercentage: 100
        )

        let task2 = Task(
            name: "UI设计",
            description: "设计用户界面和交互流程",
            duration: 8,
            status: .inProgress,
            predecessorIds: [task1.id],
            assignee: "UI设计师",
            completionPercentage: 60
        )

        let task3 = Task(
            name: "数据库设计",
            description: "设计数据库结构",
            duration: 4,
            status: .completed,
            predecessorIds: [task1.id],
            assignee: "架构师",
            completionPercentage: 100
        )

        let task4 = Task(
            name: "后端开发",
            description: "开发API和后端逻辑",
            duration: 12,
            status: .inProgress,
            predecessorIds: [task3.id],
            assignee: "后端工程师",
            completionPercentage: 40
        )

        let task5 = Task(
            name: "前端开发",
            description: "开发iOS应用界面",
            duration: 10,
            status: .notStarted,
            predecessorIds: [task2.id],
            assignee: "iOS工程师",
            completionPercentage: 0
        )

        let task6 = Task(
            name: "集成测试",
            description: "前后端集成和测试",
            duration: 6,
            status: .notStarted,
            predecessorIds: [task4.id, task5.id],
            assignee: "测试工程师",
            completionPercentage: 0
        )

        let task7 = Task(
            name: "部署上线",
            description: "应用发布和上线",
            duration: 3,
            status: .notStarted,
            predecessorIds: [task6.id],
            assignee: "运维工程师",
            completionPercentage: 0
        )

        // 设置后续任务关系
        var tasks = [task1, task2, task3, task4, task5, task6, task7]

        // 自动构建后续任务关系
        for i in 0..<tasks.count {
            for j in 0..<tasks.count {
                if tasks[j].predecessorIds.contains(tasks[i].id) {
                    tasks[i].successorIds.append(tasks[j].id)
                }
            }
        }

        sampleProject.tasks = tasks

        // 计算关键链
        let calculatedProject = CriticalChainCalculator.calculateCriticalChain(for: sampleProject)

        projects.append(calculatedProject)
    }

    // MARK: - 辅助方法

    /// 获取项目统计信息
    func getProjectStats(for project: Project) -> ProjectStats {
        ProjectStats(
            totalTasks: project.tasks.count,
            completedTasks: project.tasks.filter { $0.status == .completed }.count,
            inProgressTasks: project.tasks.filter { $0.status == .inProgress }.count,
            criticalChainTasks: project.criticalChainTaskIds.count,
            projectHealth: project.healthScore
        )
    }
}

/// 项目统计信息
struct ProjectStats {
    let totalTasks: Int
    let completedTasks: Int
    let inProgressTasks: Int
    let criticalChainTasks: Int
    let projectHealth: Double
}
