//
//  ProjectDetailView.swift
//  CcpmDemo
//
//  项目详情视图
//

import SwiftUI

struct ProjectDetailView: View {
    let project: Project
    @ObservedObject var viewModel: ProjectViewModel

    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            // 顶部统计卡片
            ProjectStatsCard(project: project, viewModel: viewModel)
                .padding()

            // 标签页
            Picker("视图", selection: $selectedTab) {
                Text("任务列表").tag(0)
                Text("关键链").tag(1)
                Text("缓冲区").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            // 内容区域
            TabView(selection: $selectedTab) {
                TaskListView(project: project, viewModel: viewModel)
                    .tag(0)

                CriticalChainView(project: project)
                    .tag(1)

                BufferManagementView(project: project)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 项目统计卡片

struct ProjectStatsCard: View {
    let project: Project
    @ObservedObject var viewModel: ProjectViewModel

    var stats: ProjectStats {
        viewModel.getProjectStats(for: project)
    }

    var body: some View {
        VStack(spacing: 12) {
            // 进度条
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("项目进度")
                        .font(.subheadline)
                        .foregroundColor(.gray)

                    Spacer()

                    Text("\(Int(project.completionPercentage))%")
                        .font(.headline)
                }

                ProgressView(value: project.completionPercentage, total: 100)
                    .progressViewStyle(.linear)
                    .tint(progressColor)
            }

            Divider()

            // 统计数据
            HStack(spacing: 20) {
                StatItem(title: "总任务", value: "\(stats.totalTasks)", color: .blue)
                StatItem(title: "已完成", value: "\(stats.completedTasks)", color: .green)
                StatItem(title: "进行中", value: "\(stats.inProgressTasks)", color: .orange)
                StatItem(title: "关键链", value: "\(stats.criticalChainTasks)", color: .red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
    }

    private var progressColor: Color {
        if project.completionPercentage >= 70 { return .green }
        else if project.completionPercentage >= 30 { return .orange }
        else { return .red }
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)

            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 任务列表视图

struct TaskListView: View {
    let project: Project
    @ObservedObject var viewModel: ProjectViewModel
    @State private var showingAddTask = false

    var body: some View {
        List {
            // 关键链任务
            if !project.criticalChainTasks.isEmpty {
                Section(header: HStack {
                    Image(systemName: "link")
                    Text("关键链任务")
                }) {
                    ForEach(project.criticalChainTasks) { task in
                        TaskRowView(task: task, project: project, viewModel: viewModel)
                    }
                }
            }

            // 非关键链任务
            if !project.nonCriticalChainTasks.isEmpty {
                Section(header: Text("其他任务")) {
                    ForEach(project.nonCriticalChainTasks) { task in
                        TaskRowView(task: task, project: project, viewModel: viewModel)
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddTask = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskView(project: project, viewModel: viewModel)
        }
    }
}

// MARK: - 任务行视图

struct TaskRowView: View {
    let task: Task
    let project: Project
    @ObservedObject var viewModel: ProjectViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                // 任务名称
                Text(task.name)
                    .font(.headline)

                Spacer()

                // 关键链标记
                if task.isOnCriticalChain {
                    Image(systemName: "link")
                        .foregroundColor(.red)
                        .font(.caption)
                }

                // 状态徽章
                Text(task.status.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(statusColor.opacity(0.2))
                    .foregroundColor(statusColor)
                    .cornerRadius(4)
            }

            // 任务信息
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

                // 进度
                Text("\(Int(task.completionPercentage))%")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            // 进度条
            ProgressView(value: task.completionPercentage, total: 100)
                .progressViewStyle(.linear)
                .tint(statusColor)
        }
        .padding(.vertical, 4)
    }

    private var statusColor: Color {
        switch task.status {
        case .notStarted: return .gray
        case .inProgress: return .blue
        case .completed: return .green
        case .blocked: return .red
        }
    }
}

// MARK: - 添加任务视图

struct AddTaskView: View {
    let project: Project
    @ObservedObject var viewModel: ProjectViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var description = ""
    @State private var duration: Double = 1
    @State private var assignee = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("任务信息")) {
                    TextField("任务名称", text: $name)
                    TextField("任务描述", text: $description)
                    TextField("负责人", text: $assignee)
                }

                Section(header: Text("时间估算")) {
                    HStack {
                        Text("持续时间")
                        Spacer()
                        Text("\(Int(duration)) 天")
                            .foregroundColor(.gray)
                    }
                    Slider(value: $duration, in: 1...30, step: 1)
                }
            }
            .navigationTitle("新建任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("创建") {
                        createTask()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func createTask() {
        let task = Task(
            name: name,
            description: description,
            duration: duration,
            assignee: assignee
        )
        viewModel.addTask(task, to: project)
        dismiss()
    }
}

#Preview {
    NavigationView {
        ProjectDetailView(
            project: Project(name: "示例项目", description: "这是一个示例项目"),
            viewModel: ProjectViewModel()
        )
    }
}
