//
//  ThemedButton.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #7: 主题切换核心逻辑
//

import SwiftUI

/// 主题化按钮样式
enum ThemedButtonStyle {
    case primary    // 使用主色调
    case secondary  // 使用次要色
    case accent     // 使用强调色
    case success    // 成功状态
    case warning    // 警告状态
    case error      // 错误状态
    case outline    // 边框样式
}

/// 主题化按钮尺寸
enum ThemedButtonSize {
    case small
    case medium
    case large

    var height: CGFloat {
        switch self {
        case .small: return 32
        case .medium: return 44
        case .large: return 56
        }
    }

    var fontSize: CGFloat {
        switch self {
        case .small: return 12
        case .medium: return 14
        case .large: return 16
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .small: return 12
        case .medium: return 16
        case .large: return 20
        }
    }
}

/// 主题化按钮组件
/// 自动应用主题颜色，支持多种样式和尺寸
struct ThemedButton: View {
    let title: String
    let style: ThemedButtonStyle
    let size: ThemedButtonSize
    let fullWidth: Bool
    let action: () -> Void

    @Environment(\.theme) var theme
    @Environment(\.isEnabled) var isEnabled

    init(
        _ title: String,
        style: ThemedButtonStyle = .primary,
        size: ThemedButtonSize = .medium,
        fullWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.size = size
        self.fullWidth = fullWidth
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: size.fontSize, weight: .medium))
                .foregroundColor(textColor)
                .padding(.horizontal, size.horizontalPadding)
                .frame(maxWidth: fullWidth ? .infinity : nil)
                .frame(height: size.height)
                .background(backgroundColor)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(borderColor, lineWidth: style == .outline ? 1.5 : 0)
                )
        }
        .opacity(isEnabled ? 1.0 : 0.6)
    }

    // MARK: - Color Computation

    private var backgroundColor: Color {
        if !isEnabled {
            return theme.colors.textDisabledColor.opacity(0.3)
        }

        switch style {
        case .primary:
            return theme.colors.primaryColor
        case .secondary:
            return theme.colors.secondaryColor
        case .accent:
            return theme.colors.accentColor
        case .success:
            return theme.colors.successColor
        case .warning:
            return theme.colors.warningColor
        case .error:
            return theme.colors.errorColor
        case .outline:
            return Color.clear
        }
    }

    private var textColor: Color {
        if style == .outline {
            return theme.colors.primaryColor
        }
        return .white
    }

    private var borderColor: Color {
        if style == .outline {
            return theme.colors.primaryColor
        }
        return Color.clear
    }
}

// MARK: - Previews

#Preview("按钮样式") {
    VStack(spacing: 16) {
        ThemedButton("主要按钮", style: .primary) {
            print("Primary tapped")
        }

        ThemedButton("次要按钮", style: .secondary) {
            print("Secondary tapped")
        }

        ThemedButton("强调按钮", style: .accent) {
            print("Accent tapped")
        }

        ThemedButton("成功按钮", style: .success) {
            print("Success tapped")
        }

        ThemedButton("警告按钮", style: .warning) {
            print("Warning tapped")
        }

        ThemedButton("错误按钮", style: .error) {
            print("Error tapped")
        }

        ThemedButton("边框按钮", style: .outline) {
            print("Outline tapped")
        }
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("按钮尺寸") {
    VStack(spacing: 16) {
        ThemedButton("小按钮", size: .small) {
            print("Small tapped")
        }

        ThemedButton("中按钮", size: .medium) {
            print("Medium tapped")
        }

        ThemedButton("大按钮", size: .large) {
            print("Large tapped")
        }

        ThemedButton("全宽按钮", fullWidth: true) {
            print("Full width tapped")
        }
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("暗色主题") {
    VStack(spacing: 16) {
        ThemedButton("主要按钮", style: .primary) {}
        ThemedButton("次要按钮", style: .secondary) {}
        ThemedButton("边框按钮", style: .outline) {}
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.black)
    .previewTheme(PresetThemes.dark)
}

#Preview("禁用状态") {
    VStack(spacing: 16) {
        ThemedButton("禁用主要按钮", style: .primary) {}
            .disabled(true)

        ThemedButton("禁用边框按钮", style: .outline) {}
            .disabled(true)
    }
    .padding()
    .previewTheme(PresetThemes.light)
}
