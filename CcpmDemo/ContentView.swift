//
//  ContentView.swift
//  CcpmDemo
//
//  Created by HYR on 2025/10/24.
//  Updated by Claude Code on 2025/10/24.
//  GitHub Issue #7: 主题切换核心逻辑
//

import SwiftUI

struct ContentView: View {
    @Environment(\.theme) var theme
    @Environment(\.themeManager) var themeManager
    @State private var showThemeSwitcher = false

    var body: some View {
        NavigationView {
            VStack {
                // 主题信息展示
                VStack(spacing: 8) {
                    Text("当前主题: \(theme.name)")
                        .font(.headline)
                        .themedForeground(.primary)

                    Text("ID: \(theme.id)")
                        .font(.caption)
                        .themedForeground(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .themedBackground(.secondary)
                .themedBorder(width: 1, cornerRadius: 8)
                .padding(.horizontal)

                Divider()
                    .padding(.vertical)

                // 快速主题切换按钮
                VStack(spacing: 12) {
                    Text("快速切换主题")
                        .font(.subheadline)
                        .themedForeground(.secondary)

                    HStack(spacing: 12) {
                        ThemeQuickButton(title: "亮色", themeId: "light")
                        ThemeQuickButton(title: "暗色", themeId: "dark")
                    }

                    HStack(spacing: 12) {
                        ThemeQuickButton(title: "高对比", themeId: "high-contrast")
                        ThemeQuickButton(title: "品牌蓝", themeId: "brand-blue")
                    }

                    ThemeQuickButton(title: "品牌绿", themeId: "brand-green")
                        .frame(maxWidth: 200)
                }
                .padding()

                Spacer()

                // 主应用内容
                Button("进入项目列表") {
                    // 这里可以导航到 ProjectListView
                }
                .padding()
                .themedForeground(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .themedBackground(.secondary)
                .cornerRadius(10)
                .padding(.horizontal)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .themedBackground(.main)
            .navigationTitle("CCPM Demo")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// 快速主题切换按钮
struct ThemeQuickButton: View {
    let title: String
    let themeId: String

    @Environment(\.theme) var theme
    @Environment(\.themeManager) var themeManager

    var body: some View {
        Button(action: {
            themeManager.setTheme(themeId)
        }) {
            Text(title)
                .font(.caption)
                .foregroundColor(isCurrentTheme ? .white : theme.colors.textPrimaryColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(isCurrentTheme ? theme.colors.primaryColor : theme.colors.backgroundSecondaryColor)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.colors.borderColor, lineWidth: 1)
                )
        }
    }

    private var isCurrentTheme: Bool {
        theme.id == themeId
    }
}

#Preview {
    ContentView()
        .previewTheme(PresetThemes.light)
}

#Preview("暗色主题") {
    ContentView()
        .previewTheme(PresetThemes.dark)
}
