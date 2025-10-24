//
//  ThemeExampleView.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #2: 主题系统架构和类型定义
//  这是一个使用示例,展示如何使用主题系统
//

import SwiftUI

/// 主题系统使用示例视图
struct ThemeExampleView: View {
    @Environment(\.theme) var theme
    @Environment(\.themeManager) var themeManager

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 主题选择器
                    themeSelector

                    Divider()

                    // 颜色示例
                    colorExamples

                    Divider()

                    // 文本样式示例
                    textStylesExample

                    Divider()

                    // 状态颜色示例
                    statusColorsExample

                    Divider()

                    // 便捷修饰符示例
                    modifiersExample
                }
                .padding()
            }
            .themedBackground(.main)
            .navigationTitle("主题系统示例")
        }
    }

    // MARK: - Theme Selector
    private var themeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("选择主题")
                .font(.headline)
                .themedForeground(.primary)

            ForEach(themeManager.getAllThemes()) { theme in
                Button(action: {
                    themeManager.setTheme(theme.id)
                }) {
                    HStack {
                        Text(theme.name)
                        Spacer()
                        if themeManager.state.currentTheme.id == theme.id {
                            Image(systemName: "checkmark")
                                .themedForeground(.accent)
                        }
                    }
                    .padding()
                    .themedBackground(.secondary)
                    .themedBorder(width: 2, cornerRadius: 8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    // MARK: - Color Examples
    private var colorExamples: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("主题颜色")
                .font(.headline)
                .themedForeground(.primary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                colorSwatch("主色", color: theme.colors.primaryColor)
                colorSwatch("辅助色", color: theme.colors.secondaryColor)
                colorSwatch("强调色", color: theme.colors.accentColor)
                colorSwatch("边框色", color: theme.colors.borderColor)
            }
        }
    }

    private func colorSwatch(_ name: String, color: Color) -> some View {
        VStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(height: 60)

            Text(name)
                .font(.caption)
                .themedForeground(.secondary)
        }
    }

    // MARK: - Text Styles
    private var textStylesExample: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("文本样式")
                .font(.headline)
                .themedForeground(.primary)

            VStack(alignment: .leading, spacing: 8) {
                Text("主要文本 - Primary Text")
                    .themedForeground(.primary)

                Text("次要文本 - Secondary Text")
                    .themedForeground(.secondary)

                Text("禁用文本 - Disabled Text")
                    .themedForeground(.disabled)

                Text("强调文本 - Accent Text")
                    .themedForeground(.accent)
            }
            .padding()
            .themedBackground(.secondary)
            .cornerRadius(8)
        }
    }

    // MARK: - Status Colors
    private var statusColorsExample: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("状态颜色")
                .font(.headline)
                .themedForeground(.primary)

            HStack(spacing: 12) {
                statusBadge("成功", style: .success)
                statusBadge("警告", style: .warning)
                statusBadge("错误", style: .error)
            }
        }
    }

    private func statusBadge(_ text: String, style: ForegroundStyle) -> some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .themedForeground(style)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
            )
    }

    // MARK: - Modifiers Example
    private var modifiersExample: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("便捷修饰符")
                .font(.headline)
                .themedForeground(.primary)

            VStack(spacing: 12) {
                Text("使用 themedBackground(.secondary)")
                    .padding()
                    .themedBackground(.secondary)
                    .cornerRadius(8)

                Text("使用 themedBorder")
                    .padding()
                    .themedBorder(width: 2, cornerRadius: 8)

                Text("组合使用")
                    .themedForeground(.accent)
                    .padding()
                    .themedBackground(.secondary)
                    .themedBorder(width: 2, cornerRadius: 8)
            }
        }
    }
}

// MARK: - Preview
#Preview("Light Theme") {
    ThemeExampleView()
        .previewTheme(PresetThemes.light)
}

#Preview("Dark Theme") {
    ThemeExampleView()
        .previewTheme(PresetThemes.dark)
}

#Preview("High Contrast") {
    ThemeExampleView()
        .previewTheme(PresetThemes.highContrast)
}

#Preview("Brand Blue") {
    ThemeExampleView()
        .previewTheme(PresetThemes.brandBlue)
}

#Preview("Brand Green") {
    ThemeExampleView()
        .previewTheme(PresetThemes.brandGreen)
}
