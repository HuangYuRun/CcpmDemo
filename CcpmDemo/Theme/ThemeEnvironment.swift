//
//  ThemeEnvironment.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #2: 主题系统架构和类型定义
//

import SwiftUI

// MARK: - Theme Environment Key
private struct ThemeKey: EnvironmentKey {
    static let defaultValue: ThemeConfig = PresetThemes.default
}

extension EnvironmentValues {
    /// 当前主题环境值
    /// 使用方式: @Environment(\.theme) var theme
    var theme: ThemeConfig {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

// MARK: - Theme Provider View Modifier
struct ThemeProviderModifier: ViewModifier {
    @ObservedObject var themeManager: ThemeManager

    func body(content: Content) -> some View {
        content
            .environment(\.theme, themeManager.state.currentTheme)
            .environment(\.themeManager, themeManager)
    }
}

extension View {
    /// 应用主题提供者
    /// 这个修饰符会将主题注入到整个视图树
    /// - Parameter themeManager: 主题管理器实例
    /// - Returns: 应用了主题的视图
    func themeProvider(_ themeManager: ThemeManager) -> some View {
        self.modifier(ThemeProviderModifier(themeManager: themeManager))
    }
}

// MARK: - Themed View Extensions
extension View {
    /// 应用主题背景色
    /// - Parameter style: 背景样式 (main 或 secondary)
    /// - Returns: 应用了主题背景色的视图
    func themedBackground(_ style: BackgroundStyle = .main) -> some View {
        modifier(ThemedBackgroundModifier(style: style))
    }

    /// 应用主题前景色
    /// - Parameter style: 前景样式
    /// - Returns: 应用了主题前景色的视图
    func themedForeground(_ style: ForegroundStyle) -> some View {
        modifier(ThemedForegroundModifier(style: style))
    }

    /// 应用主题边框
    /// - Parameters:
    ///   - width: 边框宽度
    ///   - cornerRadius: 圆角半径
    /// - Returns: 应用了主题边框的视图
    func themedBorder(width: CGFloat = 1, cornerRadius: CGFloat = 0) -> some View {
        modifier(ThemedBorderModifier(width: width, cornerRadius: cornerRadius))
    }
}

// MARK: - Background Style
enum BackgroundStyle {
    case main
    case secondary
}

// MARK: - Foreground Style
enum ForegroundStyle {
    case primary
    case secondary
    case disabled
    case accent
    case success
    case warning
    case error
}

// MARK: - View Modifiers
struct ThemedBackgroundModifier: ViewModifier {
    @Environment(\.theme) var theme
    let style: BackgroundStyle

    func body(content: Content) -> some View {
        switch style {
        case .main:
            content.background(theme.colors.backgroundMainColor)
        case .secondary:
            content.background(theme.colors.backgroundSecondaryColor)
        }
    }
}

struct ThemedForegroundModifier: ViewModifier {
    @Environment(\.theme) var theme
    let style: ForegroundStyle

    func body(content: Content) -> some View {
        let color: Color = {
            switch style {
            case .primary:
                return theme.colors.textPrimaryColor
            case .secondary:
                return theme.colors.textSecondaryColor
            case .disabled:
                return theme.colors.textDisabledColor
            case .accent:
                return theme.colors.accentColor
            case .success:
                return theme.colors.successColor
            case .warning:
                return theme.colors.warningColor
            case .error:
                return theme.colors.errorColor
            }
        }()

        return content.foregroundColor(color)
    }
}

struct ThemedBorderModifier: ViewModifier {
    @Environment(\.theme) var theme
    let width: CGFloat
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        if cornerRadius > 0 {
            content
                .cornerRadius(cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(theme.colors.borderColor, lineWidth: width)
                )
        } else {
            content
                .overlay(
                    Rectangle()
                        .stroke(theme.colors.borderColor, lineWidth: width)
                )
        }
    }
}

// MARK: - Preview Helpers
extension View {
    /// 为 Preview 提供主题环境
    /// - Parameter theme: 要预览的主题,默认为亮色主题
    /// - Returns: 应用了主题的视图
    func previewTheme(_ theme: ThemeConfig = PresetThemes.light) -> some View {
        self.environment(\.theme, theme)
    }
}
