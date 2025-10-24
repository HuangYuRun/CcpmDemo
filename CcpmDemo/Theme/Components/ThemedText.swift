//
//  ThemedText.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #7: 主题切换核心逻辑
//

import SwiftUI

/// 主题化文本样式
enum ThemedTextStyle {
    case primary    // 主要文本
    case secondary  // 次要文本
    case disabled   // 禁用文本
    case accent     // 强调文本
    case success    // 成功状态文本
    case warning    // 警告状态文本
    case error      // 错误状态文本
}

/// 主题化文本大小
enum ThemedTextSize {
    case caption    // 小标题
    case body       // 正文
    case subheadline // 副标题
    case headline   // 标题
    case title      // 大标题
    case largeTitle // 超大标题

    var font: Font {
        switch self {
        case .caption: return .caption
        case .body: return .body
        case .subheadline: return .subheadline
        case .headline: return .headline
        case .title: return .title
        case .largeTitle: return .largeTitle
        }
    }
}

/// 主题化文本组件
/// 自动应用主题颜色和文本样式
struct ThemedText: View {
    let text: String
    let style: ThemedTextStyle
    let size: ThemedTextSize
    let weight: Font.Weight
    let alignment: TextAlignment

    @Environment(\.theme) var theme

    init(
        _ text: String,
        style: ThemedTextStyle = .primary,
        size: ThemedTextSize = .body,
        weight: Font.Weight = .regular,
        alignment: TextAlignment = .leading
    ) {
        self.text = text
        self.style = style
        self.size = size
        self.weight = weight
        self.alignment = alignment
    }

    var body: some View {
        Text(text)
            .font(size.font.weight(weight))
            .foregroundColor(textColor)
            .multilineTextAlignment(alignment)
    }

    // MARK: - Color Computation

    private var textColor: Color {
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
    }
}

// MARK: - Convenience Initializers

extension ThemedText {
    /// 创建标题文本
    static func title(_ text: String, style: ThemedTextStyle = .primary) -> ThemedText {
        ThemedText(text, style: style, size: .title, weight: .bold)
    }

    /// 创建大标题文本
    static func largeTitle(_ text: String, style: ThemedTextStyle = .primary) -> ThemedText {
        ThemedText(text, style: style, size: .largeTitle, weight: .bold)
    }

    /// 创建标题行文本
    static func headline(_ text: String, style: ThemedTextStyle = .primary) -> ThemedText {
        ThemedText(text, style: style, size: .headline, weight: .semibold)
    }

    /// 创建副标题文本
    static func subheadline(_ text: String, style: ThemedTextStyle = .secondary) -> ThemedText {
        ThemedText(text, style: style, size: .subheadline)
    }

    /// 创建正文文本
    static func body(_ text: String, style: ThemedTextStyle = .primary) -> ThemedText {
        ThemedText(text, style: style, size: .body)
    }

    /// 创建小标题文本
    static func caption(_ text: String, style: ThemedTextStyle = .secondary) -> ThemedText {
        ThemedText(text, style: style, size: .caption)
    }
}

// MARK: - Previews

#Preview("文本样式") {
    VStack(alignment: .leading, spacing: 16) {
        ThemedText("主要文本", style: .primary)
        ThemedText("次要文本", style: .secondary)
        ThemedText("禁用文本", style: .disabled)
        ThemedText("强调文本", style: .accent)
        ThemedText("成功文本", style: .success)
        ThemedText("警告文本", style: .warning)
        ThemedText("错误文本", style: .error)
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("文本大小") {
    VStack(alignment: .leading, spacing: 16) {
        ThemedText.caption("小标题文本")
        ThemedText.body("正文文本")
        ThemedText.subheadline("副标题文本")
        ThemedText.headline("标题文本")
        ThemedText.title("大标题文本")
        ThemedText.largeTitle("超大标题")
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("文本权重") {
    VStack(alignment: .leading, spacing: 16) {
        ThemedText("Regular Weight", weight: .regular)
        ThemedText("Medium Weight", weight: .medium)
        ThemedText("Semibold Weight", weight: .semibold)
        ThemedText("Bold Weight", weight: .bold)
    }
    .padding()
    .previewTheme(PresetThemes.light)
}

#Preview("暗色主题") {
    VStack(alignment: .leading, spacing: 16) {
        ThemedText.largeTitle("超大标题")
        ThemedText.title("大标题")
        ThemedText.headline("标题行")
        ThemedText.body("这是正文内容，展示暗色主题下的文本效果。")
        ThemedText.subheadline("副标题文本", style: .secondary)
        ThemedText.caption("小标题文本", style: .secondary)
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.black)
    .previewTheme(PresetThemes.dark)
}

#Preview("组合示例") {
    VStack(alignment: .leading, spacing: 12) {
        ThemedText.headline("用户信息")

        ThemedText.body("姓名: 张三")
        ThemedText.body("邮箱: zhangsan@example.com", style: .secondary)

        Divider()
            .padding(.vertical, 8)

        ThemedText.subheadline("状态信息")

        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(PresetThemes.light.colors.successColor)
            ThemedText("账号已验证", style: .success)
        }

        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(PresetThemes.light.colors.warningColor)
            ThemedText("即将过期", style: .warning)
        }
    }
    .padding()
    .previewTheme(PresetThemes.light)
}
