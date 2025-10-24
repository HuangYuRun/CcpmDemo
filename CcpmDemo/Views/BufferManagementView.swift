//
//  BufferManagementView.swift
//  CcpmDemo
//
//  缓冲区管理视图
//

import SwiftUI

struct BufferManagementView: View {
    let project: Project

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 缓冲区说明
                InfoCard(
                    title: "缓冲区管理",
                    description: "缓冲区用于保护项目免受不确定性影响。监控缓冲区消耗可以及时发现风险。",
                    icon: "shield.fill",
                    color: .blue
                )

                // 项目缓冲区
                if let buffer = project.projectBuffer {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("项目缓冲区")
                            .font(.headline)
                            .padding(.horizontal)

                        BufferDetailCard(buffer: buffer, type: .project)
                            .padding(.horizontal)
                    }
                }

                // 接驳缓冲区
                if !project.feedingBuffers.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("接驳缓冲区")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(project.feedingBuffers) { buffer in
                            BufferDetailCard(buffer: buffer, type: .feeding)
                                .padding(.horizontal)
                        }
                    }
                }

                // 缓冲区图例
                BufferLegendView()
                    .padding()

                Spacer()
            }
            .padding(.vertical)
        }
    }
}

// MARK: - 缓冲区详情卡片

struct BufferDetailCard: View {
    let buffer: Buffer
    let type: BufferType

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题和状态
            HStack {
                Text(buffer.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Spacer()

                BufferStatusIndicator(status: buffer.status)
            }

            // 缓冲区可视化
            VStack(alignment: .leading, spacing: 6) {
                // 进度条
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // 背景
                        Rectangle()
                            .fill(Color(.systemGray5))
                            .frame(height: 30)
                            .cornerRadius(8)

                        // 消耗部分
                        Rectangle()
                            .fill(bufferGradient)
                            .frame(width: consumedWidth(totalWidth: geometry.size.width), height: 30)
                            .cornerRadius(8)

                        // 区域分隔线
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(Color.white.opacity(0.5))
                                .frame(width: 1, height: 30)
                                .offset(x: geometry.size.width * 0.33)

                            Rectangle()
                                .fill(Color.white.opacity(0.5))
                                .frame(width: 1, height: 30)
                                .offset(x: geometry.size.width * 0.66 - 1)
                        }
                    }
                }
                .frame(height: 30)

                // 数值信息
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("已消耗")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        Text("\(String(format: "%.1f", buffer.consumed)) 天")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }

                    Spacer()

                    VStack(alignment: .center, spacing: 2) {
                        Text("消耗率")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        Text("\(Int(buffer.consumptionPercentage))%")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(statusColor)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("剩余")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        Text("\(String(format: "%.1f", buffer.remaining)) 天")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                }
            }

            // 总大小
            HStack {
                Text("缓冲区总大小:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("\(String(format: "%.1f", buffer.size)) 天")
                    .font(.caption)
                    .fontWeight(.semibold)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
    }

    private func consumedWidth(totalWidth: CGFloat) -> CGFloat {
        let percentage = min(buffer.consumptionPercentage / 100, 1.0)
        return totalWidth * CGFloat(percentage)
    }

    private var bufferGradient: LinearGradient {
        let percentage = buffer.consumptionPercentage

        if percentage < 34 {
            return LinearGradient(
                colors: [.green, .green],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else if percentage < 67 {
            return LinearGradient(
                colors: [.green, .orange],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else {
            return LinearGradient(
                colors: [.orange, .red],
                startPoint: .leading,
                endPoint: .trailing
            )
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

// MARK: - 缓冲区状态指示器

struct BufferStatusIndicator: View {
    let status: BufferStatus

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)

            Text(status.rawValue)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(statusColor)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(statusColor.opacity(0.1))
        .cornerRadius(12)
    }

    private var statusColor: Color {
        switch status {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .red
        }
    }
}

// MARK: - 缓冲区图例

struct BufferLegendView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("缓冲区状态说明")
                .font(.headline)

            VStack(spacing: 8) {
                LegendItem(
                    color: .green,
                    title: "安全区（0-33%）",
                    description: "项目进展良好，缓冲区消耗在安全范围内"
                )

                LegendItem(
                    color: .orange,
                    title: "警告区（34-66%）",
                    description: "需要关注项目进度，采取预防措施"
                )

                LegendItem(
                    color: .red,
                    title: "危险区（67-100%）",
                    description: "项目面临风险，需要立即采取纠正措施"
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct LegendItem: View {
    let color: Color
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Rectangle()
                .fill(color)
                .frame(width: 30, height: 20)
                .cornerRadius(4)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

#Preview {
    BufferManagementView(project: Project(name: "示例项目"))
}
