//
//  ProjectListView.swift
//  CcpmDemo
//
//  项目列表视图
//

import SwiftUI

struct ProjectListView: View {
    @StateObject private var viewModel = ProjectViewModel()
    @State private var showingAddProject = false

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.projects) { project in
                    NavigationLink(destination: ProjectDetailView(project: project, viewModel: viewModel)) {
                        ProjectRowView(project: project, viewModel: viewModel)
                    }
                }
                .onDelete(perform: deleteProjects)
            }
            .navigationTitle("CCPM 项目管理")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddProject = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddProject) {
                AddProjectView(viewModel: viewModel)
            }

            // 默认显示
            Text("选择一个项目查看详情")
                .foregroundColor(.gray)
        }
    }

    private func deleteProjects(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteProject(viewModel.projects[index])
        }
    }
}

// MARK: - 项目行视图

struct ProjectRowView: View {
    let project: Project
    @ObservedObject var viewModel: ProjectViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(project.name)
                    .font(.headline)

                Spacer()

                // 项目状态徽章
                Text(project.status.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.2))
                    .foregroundColor(statusColor)
                    .cornerRadius(8)
            }

            // 项目进度条
            HStack {
                Text("完成度:")
                    .font(.caption)
                    .foregroundColor(.gray)

                ProgressView(value: project.completionPercentage, total: 100)
                    .progressViewStyle(.linear)

                Text("\(Int(project.completionPercentage))%")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            // 项目健康度
            HStack {
                Image(systemName: healthIcon)
                    .foregroundColor(healthColor)

                Text("项目健康度: \(Int(project.healthScore))%")
                    .font(.caption)
                    .foregroundColor(.gray)

                Spacer()

                if let buffer = project.projectBuffer {
                    BufferStatusBadge(buffer: buffer)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var statusColor: Color {
        switch project.status {
        case .planning: return .blue
        case .active: return .green
        case .onHold: return .orange
        case .completed: return .gray
        case .cancelled: return .red
        }
    }

    private var healthColor: Color {
        if project.healthScore >= 70 { return .green }
        else if project.healthScore >= 40 { return .orange }
        else { return .red }
    }

    private var healthIcon: String {
        if project.healthScore >= 70 { return "checkmark.circle.fill" }
        else if project.healthScore >= 40 { return "exclamationmark.triangle.fill" }
        else { return "xmark.circle.fill" }
    }
}

// MARK: - 缓冲区状态徽章

struct BufferStatusBadge: View {
    let buffer: Buffer

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)

            Text(buffer.status.rawValue)
                .font(.caption2)
                .foregroundColor(statusColor)
        }
    }

    private var statusColor: Color {
        switch buffer.status {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .red
        }
    }
}

// MARK: - 添加项目视图

struct AddProjectView: View {
    @ObservedObject var viewModel: ProjectViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var description = ""
    @State private var projectManager = ""
    @State private var startDate = Date()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("项目信息")) {
                    TextField("项目名称", text: $name)
                    TextField("项目描述", text: $description)
                    TextField("项目经理", text: $projectManager)
                    DatePicker("开始日期", selection: $startDate, displayedComponents: .date)
                }
            }
            .navigationTitle("新建项目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("创建") {
                        createProject()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func createProject() {
        let project = Project(
            name: name,
            description: description,
            plannedStartDate: startDate,
            projectManager: projectManager
        )
        viewModel.addProject(project)
        dismiss()
    }
}

#Preview {
    ProjectListView()
}
