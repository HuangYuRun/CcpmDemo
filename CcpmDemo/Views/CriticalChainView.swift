//
//  CriticalChainView.swift
//  CcpmDemo
//
//  关键链可视化视图
//

import SwiftUI

struct CriticalChainView: View {
    let project: Project

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 关键链说明
                InfoCard(
                    title: "关键链",
                    description: "关键链是项目中最长的任务序列，决定了项目的最短完成时间。",
                    icon: "link",
                    color: .red
                )

                // 关键链甘特图
                VStack(alignment: .leading, spacing: 12) {
                    Text("关键链甘特图")
                        .font(.headline)
                        .padding(.horizontal)

                    GanttChartView(project: project)
                }

                // 关键链任务详情
                VStack(alignment: .leading, spacing: 12) {
                    Text("关键链任务")
                        .font(.headline)
                        .padding(.horizontal)

                    ForEach(project.criticalChainTasks) { task in
                        CriticalChainTaskCard(task: task)
                            .padding(.horizontal)
                    }
                }

                Spacer()
            }
            .padding(.vertical)
        }
    }
}

// MARK: - 甘特图视图

struct GanttChartView: View {
    let project: Project

    // 计算项目总时长
    private var totalDuration: Double {
        let maxEnd = project.tasks.reduce(0.0) { maxEnd, task in
            if let plannedEnd = task.plannedEndDate {
                let days = Calendar.current.dateComponents([.day], from: project.plannedStartDate, to: plannedEnd).day ?? 0
                return max(maxEnd, Double(days))
            }
            return maxEnd
        }
        return max(maxEnd, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 时间轴
            TimelineView(duration: totalDuration)

            // 任务条
            ForEach(project.tasks.sorted(by: { t1, t2 in
                let s1 = t1.plannedStartDate ?? project.plannedStartDate
                let s2 = t2.plannedStartDate ?? project.plannedStartDate
                return s1 < s2
            })) { task in
                TaskBarView(task: task, project: project, totalDuration: totalDuration)
            }

            // 缓冲区条
            if let buffer = project.projectBuffer,
               let lastTask = project.criticalChainTasks.last,
               let endDate = lastTask.plannedEndDate {
                BufferBarView(buffer: buffer, startDate: endDate, project: project, totalDuration: totalDuration)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

// MARK: - 时间轴视图

struct TimelineView: View {
    let duration: Double

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                ForEach(0..<Int(duration/5) + 1, id: \.self) { index in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("第\(index * 5)天")
                            .font(.caption2)
                            .foregroundColor(.gray)

                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 1, height: 8)
                    }
                    .frame(width: geometry.size.width / CGFloat(Int(duration/5) + 1))
                }
            }
        }
        .frame(height: 20)
    }
}

// MARK: - 任务条视图

struct TaskBarView: View {
    let task: Task
    let project: Project
    let totalDuration: Double

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                // 前置空白
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: startOffset(geometry.size.width))

                // 任务条
                HStack {
                    Text(task.name)
                        .font(.caption)
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .padding(.horizontal, 4)

                    Spacer()
                }
                .frame(width: taskWidth(geometry.size.width))
                .frame(height: 30)
                .background(task.isOnCriticalChain ? Color.red : Color.blue)
                .cornerRadius(4)

                Spacer()
            }
        }
        .frame(height: 35)
    }

    private func startOffset(_ totalWidth: CGFloat) -> CGFloat {
        guard let startDate = task.plannedStartDate else { return 0 }
        let days = Calendar.current.dateComponents([.day], from: project.plannedStartDate, to: startDate).day ?? 0
        return totalWidth * CGFloat(days) / CGFloat(totalDuration)
    }

    private func taskWidth(_ totalWidth: CGFloat) -> CGFloat {
        return totalWidth * CGFloat(task.duration) / CGFloat(totalDuration)
    }
}

// MARK: - 缓冲区条视图

struct BufferBarView: View {
    let buffer: Buffer
    let startDate: Date
    let project: Project
    let totalDuration: Double

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: startOffset(geometry.size.width))

                HStack {
                    Text("项目缓冲区")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 4)

                    Spacer()
                }
                .frame(width: bufferWidth(geometry.size.width))
                .frame(height: 30)
                .background(bufferColor)
                .cornerRadius(4)

                Spacer()
            }
        }
        .frame(height: 35)
    }

    private func startOffset(_ totalWidth: CGFloat) -> CGFloat {
        let days = Calendar.current.dateComponents([.day], from: project.plannedStartDate, to: startDate).day ?? 0
        return totalWidth * CGFloat(days) / CGFloat(totalDuration)
    }

    private func bufferWidth(_ totalWidth: CGFloat) -> CGFloat {
        return totalWidth * CGFloat(buffer.size) / CGFloat(totalDuration)
    }

    private var bufferColor: Color {
        switch buffer.status {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .red
        }
    }
}

// MARK: - 关键链任务卡片

struct CriticalChainTaskCard: View {
    let task: Task

    var body: some View {
        HStack {
            // 左侧指示条
            Rectangle()
                .fill(Color.red)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 6) {
                Text(task.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                HStack {
                    Label("\(Int(task.duration))天", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.gray)

                    if !task.assignee.isEmpty {
                        Label(task.assignee, systemImage: "person")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    ProgressView(value: task.completionPercentage, total: 100)
                        .frame(width: 60)
                        .tint(.red)

                    Text("\(Int(task.completionPercentage))%")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
        }
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .shadow(color: .gray.opacity(0.2), radius: 3, x: 0, y: 1)
    }
}

// MARK: - 信息卡片

struct InfoCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.1))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(color)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }
}

#Preview {
    CriticalChainView(project: Project(name: "示例项目"))
}
