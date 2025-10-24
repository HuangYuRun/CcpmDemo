//
//  ThemedCard.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #7: 主题切换核心逻辑
//

import SwiftUI

/// 主题化卡片样式
enum ThemedCardStyle {
    case filled      // 填充样式
    case outlined    // 边框样式
    case elevated    // 带阴影样式
}

/// 主题化卡片内边距
enum ThemedCardPadding {
    case small
    case medium
    case large

    var value: CGFloat {
        switch self {
        case .small: return 12
        case .medium: return 16
        case .large: return 20
        }
    }
}

/// 主题化卡片组件
/// 提供统一的卡片容器，自动应用主题样式
struct ThemedCard<Content: View>: View {
    let style: ThemedCardStyle
    let padding: ThemedCardPadding
    let cornerRadius: CGFloat
    let content: Content

    @Environment(\.theme) var theme

    init(
        style: ThemedCardStyle = .filled,
        padding: ThemedCardPadding = .medium,
        cornerRadius: CGFloat = 12,
        @ViewBuilder content: () -> Content
    ) {
        self.style = style
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding.value)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .shadow(
                color: shadowColor,
                radius: shadowRadius,
                x: 0,
                y: shadowY
            )
    }

    // MARK: - Style Computation

    private var backgroundColor: Color {
        switch style {
        case .filled:
            return theme.colors.backgroundSecondaryColor
        case .outlined:
            return theme.colors.backgroundMainColor
        case .elevated:
            return theme.colors.backgroundSecondaryColor
        }
    }

    private var borderColor: Color {
        switch style {
        case .filled:
            return Color.clear
        case .outlined:
            return theme.colors.borderColor
        case .elevated:
            return Color.clear
        }
    }

    private var borderWidth: CGFloat {
        style == .outlined ? 1 : 0
    }

    private var shadowColor: Color {
        if style == .elevated {
            return Color.black.opacity(0.1)
        }
        return Color.clear
    }

    private var shadowRadius: CGFloat {
        style == .elevated ? 8 : 0
    }

    private var shadowY: CGFloat {
        style == .elevated ? 4 : 0
    }
}

// MARK: - Convenience Views

/// 信息卡片
struct ThemedInfoCard: View {
    let title: String
    let subtitle: String?
    let icon: String?
    let style: ThemedCardStyle

    @Environment(\.theme) var theme

    init(
        title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        style: ThemedCardStyle = .filled
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.style = style
    }

    var body: some View {
        ThemedCard(style: style) {
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(theme.colors.primaryColor)
                }

                VStack(alignment: .leading, spacing: 4) {
                    ThemedText.headline(title)

                    if let subtitle = subtitle {
                        ThemedText.caption(subtitle, style: .secondary)
                    }
                }

                Spacer()
            }
        }
    }
}

/// 状态卡片
struct ThemedStatusCard: View {
    let title: String
    let message: String
    let status: ThemedTextStyle
    let icon: String

    var body: some View {
        ThemedCard(style: .outlined) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .themedForeground(statusToForeground(status))

                VStack(alignment: .leading, spacing: 4) {
                    ThemedText.subheadline(title, style: status)
                    ThemedText.caption(message, style: .secondary)
                }

                Spacer()
            }
        }
    }

    private func statusToForeground(_ status: ThemedTextStyle) -> ForegroundStyle {
        switch status {
        case .success: return .success
        case .warning: return .warning
        case .error: return .error
        default: return .primary
        }
    }
}

// MARK: - Previews

#Preview("卡片样式") {
    VStack(spacing: 16) {
        ThemedCard(style: .filled) {
            ThemedText.headline("填充样式卡片")
            ThemedText.body("这是一个填充样式的卡片内容")
        }

        ThemedCard(style: .outlined) {
            ThemedText.headline("边框样式卡片")
            ThemedText.body("这是一个边框样式的卡片内容")
        }

        ThemedCard(style: .elevated) {
            ThemedText.headline("带阴影卡片")
            ThemedText.body("这是一个带阴影的卡片内容")
        }
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("信息卡片") {
    VStack(spacing: 16) {
        ThemedInfoCard(
            title: "用户信息",
            subtitle: "查看和编辑个人资料",
            icon: "person.circle.fill",
            style: .filled
        )

        ThemedInfoCard(
            title: "设置",
            subtitle: "应用偏好设置",
            icon: "gear",
            style: .outlined
        )

        ThemedInfoCard(
            title: "通知",
            subtitle: "3 条未读消息",
            icon: "bell.fill",
            style: .elevated
        )
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("状态卡片") {
    VStack(spacing: 16) {
        ThemedStatusCard(
            title: "操作成功",
            message: "数据已保存",
            status: .success,
            icon: "checkmark.circle.fill"
        )

        ThemedStatusCard(
            title: "警告",
            message: "存储空间不足",
            status: .warning,
            icon: "exclamationmark.triangle.fill"
        )

        ThemedStatusCard(
            title: "错误",
            message: "网络连接失败",
            status: .error,
            icon: "xmark.circle.fill"
        )
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("暗色主题") {
    VStack(spacing: 16) {
        ThemedCard(style: .filled) {
            ThemedText.headline("暗色主题卡片")
            ThemedText.body("这是在暗色主题下的卡片效果")
        }

        ThemedInfoCard(
            title: "消息中心",
            subtitle: "5 条未读消息",
            icon: "envelope.fill",
            style: .elevated
        )

        ThemedStatusCard(
            title: "同步完成",
            message: "所有数据已同步",
            status: .success,
            icon: "arrow.triangle.2.circlepath"
        )
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.black)
    .previewTheme(PresetThemes.dark)
}

#Preview("复杂内容卡片") {
    ThemedCard(style: .elevated, padding: .large) {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                ThemedText.title("项目概览")
                Spacer()
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(PresetThemes.light.colors.accentColor)
            }

            Divider()

            HStack(spacing: 20) {
                VStack(alignment: .leading) {
                    ThemedText.caption("总任务")
                    ThemedText.headline("24", style: .accent)
                }

                VStack(alignment: .leading) {
                    ThemedText.caption("已完成")
                    ThemedText.headline("18", style: .success)
                }

                VStack(alignment: .leading) {
                    ThemedText.caption("进行中")
                    ThemedText.headline("6", style: .warning)
                }
            }

            ThemedButton("查看详情", style: .primary, fullWidth: true) {
                print("View details")
            }
        }
    }
    .padding()
    .previewTheme(PresetThemes.light)
}
