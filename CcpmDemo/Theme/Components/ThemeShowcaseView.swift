//
//  ThemeShowcaseView.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #7: 主题切换核心逻辑
//

import SwiftUI

/// 主题展示和测试视图
/// 用于演示所有主题化组件和测试主题切换功能
struct ThemeShowcaseView: View {
    @Environment(\.theme) var theme
    @Environment(\.themeManager) var themeManager

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 当前主题信息
                    currentThemeSection

                    // 主题切换器
                    themeSwitcherSection

                    // 文本组件展示
                    textComponentsSection

                    // 按钮组件展示
                    buttonComponentsSection

                    // 卡片组件展示
                    cardComponentsSection

                    // 状态卡片展示
                    statusCardsSection
                }
                .padding()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .themedBackground(.main)
            .navigationTitle("主题展示")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Sections

    private var currentThemeSection: some View {
        VStack(spacing: 8) {
            ThemedText.headline("当前主题")

            ThemedCard(style: .filled) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        ThemedText.body("名称:")
                        ThemedText.body(theme.name, style: .accent)
                    }

                    HStack {
                        ThemedText.body("ID:")
                        ThemedText.caption(theme.id, style: .secondary)
                    }

                    HStack {
                        ThemedText.body("版本:")
                        ThemedText.caption(theme.version, style: .secondary)
                    }
                }
            }
        }
    }

    private var themeSwitcherSection: some View {
        VStack(spacing: 12) {
            ThemedText.headline("主题切换")

            VStack(spacing: 8) {
                ForEach(PresetThemes.all) { presetTheme in
                    Button(action: {
                        themeManager.setTheme(presetTheme.id)
                    }) {
                        HStack {
                            Image(systemName: theme.id == presetTheme.id ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(theme.colors.primaryColor)

                            ThemedText.body(presetTheme.name)

                            Spacer()

                            // 主题颜色预览
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color(hex: presetTheme.colors.primary))
                                    .frame(width: 20, height: 20)

                                Circle()
                                    .fill(Color(hex: presetTheme.colors.secondary))
                                    .frame(width: 20, height: 20)

                                Circle()
                                    .fill(Color(hex: presetTheme.colors.accent))
                                    .frame(width: 20, height: 20)
                            }
                        }
                        .padding()
                        .themedBackground(.secondary)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(
                                    theme.id == presetTheme.id ? theme.colors.primaryColor : Color.clear,
                                    lineWidth: 2
                                )
                        )
                    }
                }
            }
        }
    }

    private var textComponentsSection: some View {
        VStack(spacing: 12) {
            ThemedText.headline("文本组件")

            ThemedCard(style: .outlined) {
                VStack(alignment: .leading, spacing: 8) {
                    ThemedText.largeTitle("超大标题")
                    ThemedText.title("大标题")
                    ThemedText.headline("标题行")
                    ThemedText.subheadline("副标题", style: .secondary)
                    ThemedText.body("正文内容示例")
                    ThemedText.caption("小标题或说明文字", style: .secondary)

                    Divider()
                        .padding(.vertical, 4)

                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            ThemedText.caption("文本样式")
                            ThemedText.body("主要", style: .primary)
                            ThemedText.body("次要", style: .secondary)
                            ThemedText.body("禁用", style: .disabled)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            ThemedText.caption("状态色")
                            ThemedText.body("成功", style: .success)
                            ThemedText.body("警告", style: .warning)
                            ThemedText.body("错误", style: .error)
                            ThemedText.body("强调", style: .accent)
                        }
                    }
                }
            }
        }
    }

    private var buttonComponentsSection: some View {
        VStack(spacing: 12) {
            ThemedText.headline("按钮组件")

            ThemedCard(style: .outlined) {
                VStack(spacing: 12) {
                    ThemedText.caption("按钮样式", style: .secondary)

                    ThemedButton("主要按钮", style: .primary, fullWidth: true) {
                        print("Primary button tapped")
                    }

                    ThemedButton("次要按钮", style: .secondary, fullWidth: true) {
                        print("Secondary button tapped")
                    }

                    ThemedButton("强调按钮", style: .accent, fullWidth: true) {
                        print("Accent button tapped")
                    }

                    HStack(spacing: 12) {
                        ThemedButton("成功", style: .success) {
                            print("Success button tapped")
                        }

                        ThemedButton("警告", style: .warning) {
                            print("Warning button tapped")
                        }

                        ThemedButton("错误", style: .error) {
                            print("Error button tapped")
                        }
                    }

                    ThemedButton("边框按钮", style: .outline, fullWidth: true) {
                        print("Outline button tapped")
                    }

                    Divider()
                        .padding(.vertical, 4)

                    ThemedText.caption("按钮尺寸", style: .secondary)

                    HStack(spacing: 8) {
                        ThemedButton("小", size: .small) {}
                        ThemedButton("中", size: .medium) {}
                        ThemedButton("大", size: .large) {}
                    }
                }
            }
        }
    }

    private var cardComponentsSection: some View {
        VStack(spacing: 12) {
            ThemedText.headline("卡片组件")

            ThemedCard(style: .filled) {
                ThemedText.subheadline("填充样式卡片")
                ThemedText.caption("这是填充样式的卡片内容", style: .secondary)
            }

            ThemedCard(style: .outlined) {
                ThemedText.subheadline("边框样式卡片")
                ThemedText.caption("这是边框样式的卡片内容", style: .secondary)
            }

            ThemedCard(style: .elevated) {
                ThemedText.subheadline("带阴影卡片")
                ThemedText.caption("这是带阴影的卡片内容", style: .secondary)
            }

            ThemedInfoCard(
                title: "信息卡片",
                subtitle: "带图标的信息展示",
                icon: "info.circle.fill",
                style: .filled
            )
        }
    }

    private var statusCardsSection: some View {
        VStack(spacing: 12) {
            ThemedText.headline("状态卡片")

            ThemedStatusCard(
                title: "操作成功",
                message: "数据已成功保存到本地",
                status: .success,
                icon: "checkmark.circle.fill"
            )

            ThemedStatusCard(
                title: "注意",
                message: "存储空间即将用尽",
                status: .warning,
                icon: "exclamationmark.triangle.fill"
            )

            ThemedStatusCard(
                title: "操作失败",
                message: "网络连接失败,请检查网络设置",
                status: .error,
                icon: "xmark.circle.fill"
            )
        }
    }
}

// MARK: - Previews

#Preview("亮色主题") {
    ThemeShowcaseView()
        .previewTheme(PresetThemes.light)
}

#Preview("暗色主题") {
    ThemeShowcaseView()
        .previewTheme(PresetThemes.dark)
}

#Preview("高对比度主题") {
    ThemeShowcaseView()
        .previewTheme(PresetThemes.highContrast)
}

#Preview("品牌蓝主题") {
    ThemeShowcaseView()
        .previewTheme(PresetThemes.brandBlue)
}

#Preview("品牌绿主题") {
    ThemeShowcaseView()
        .previewTheme(PresetThemes.brandGreen)
}
