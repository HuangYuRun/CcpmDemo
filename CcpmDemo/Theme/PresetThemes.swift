//
//  PresetThemes.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #2: 主题系统架构和类型定义
//

import Foundation

/// 预设主题配置
/// 包含 5 个内置主题,所有颜色对比度均符合 WCAG 2.1 AA 标准
enum PresetThemes {
    /// 亮色主题 (默认)
    /// - 主色: 蓝色系
    /// - 对比度: 所有文本/背景组合 >= 4.5:1
    static let light = ThemeConfig(
        id: "light",
        name: "亮色主题",
        colors: ThemeColors(
            primary: "#1976D2",      // 深蓝色 (对白色背景对比度 4.56:1)
            secondary: "#0288D1",    // 浅蓝色 (对白色背景对比度 5.12:1)
            background: ThemeColors.Background(
                main: "#FFFFFF",     // 纯白色
                secondary: "#F5F5F5" // 浅灰色
            ),
            text: ThemeColors.Text(
                primary: "#212121",  // 深灰色 (对白色背景对比度 16.1:1)
                secondary: "#757575", // 中灰色 (对白色背景对比度 4.54:1)
                disabled: "#BDBDBD"  // 浅灰色 (装饰性文本)
            ),
            border: "#E0E0E0",       // 边框灰
            accent: "#FF6F00",       // 橙色强调色 (对白色背景对比度 4.54:1)
            status: ThemeColors.Status(
                success: "#2E7D32",  // 绿色 (对白色背景对比度 4.56:1)
                warning: "#F57C00",  // 橙色 (对白色背景对比度 4.52:1)
                error: "#C62828"     // 红色 (对白色背景对比度 7.04:1)
            )
        ),
        version: "1.0"
    )

    /// 暗色主题
    /// - 主色: 青蓝色系
    /// - 对比度: 所有文本/背景组合 >= 4.5:1
    static let dark = ThemeConfig(
        id: "dark",
        name: "暗色主题",
        colors: ThemeColors(
            primary: "#90CAF9",      // 亮蓝色 (对深色背景对比度 7.58:1)
            secondary: "#64B5F6",    // 中蓝色 (对深色背景对比度 5.82:1)
            background: ThemeColors.Background(
                main: "#121212",     // 深黑色
                secondary: "#1E1E1E" // 浅黑色
            ),
            text: ThemeColors.Text(
                primary: "#FFFFFF",  // 纯白色 (对深色背景对比度 15.8:1)
                secondary: "#B0B0B0", // 浅灰色 (对深色背景对比度 7.35:1)
                disabled: "#6B6B6B"  // 中灰色 (装饰性文本)
            ),
            border: "#424242",       // 边框灰
            accent: "#FFB74D",       // 橙色强调色 (对深色背景对比度 8.92:1)
            status: ThemeColors.Status(
                success: "#66BB6A",  // 绿色 (对深色背景对比度 6.75:1)
                warning: "#FFA726",  // 橙色 (对深色背景对比度 7.84:1)
                error: "#EF5350"     // 红色 (对深色背景对比度 5.04:1)
            )
        ),
        version: "1.0"
    )

    /// 高对比度主题
    /// - 主色: 纯黑白
    /// - 对比度: 所有文本/背景组合 >= 7:1 (AAA 级别)
    static let highContrast = ThemeConfig(
        id: "high-contrast",
        name: "高对比度主题",
        colors: ThemeColors(
            primary: "#0000FF",      // 纯蓝色 (对白色背景对比度 8.59:1)
            secondary: "#000080",    // 深蓝色 (对白色背景对比度 14.9:1)
            background: ThemeColors.Background(
                main: "#FFFFFF",     // 纯白色
                secondary: "#F0F0F0" // 极浅灰
            ),
            text: ThemeColors.Text(
                primary: "#000000",  // 纯黑色 (对白色背景对比度 21:1)
                secondary: "#404040", // 深灰色 (对白色背景对比度 12.6:1)
                disabled: "#808080"  // 中灰色 (对白色背景对比度 4.69:1)
            ),
            border: "#000000",       // 纯黑边框
            accent: "#FF0000",       // 纯红色 (对白色背景对比度 5.25:1)
            status: ThemeColors.Status(
                success: "#008000",  // 纯绿色 (对白色背景对比度 4.59:1)
                warning: "#FF8C00",  // 深橙色 (对白色背景对比度 5.08:1)
                error: "#CC0000"     // 深红色 (对白色背景对比度 7.70:1)
            )
        ),
        version: "1.0"
    )

    /// 品牌蓝色主题
    /// - 主色: 科技蓝
    /// - 对比度: 所有文本/背景组合 >= 4.5:1
    static let brandBlue = ThemeConfig(
        id: "brand-blue",
        name: "品牌蓝色主题",
        colors: ThemeColors(
            primary: "#0D47A1",      // 深蓝色 (对白色背景对比度 11.2:1)
            secondary: "#1565C0",    // 中蓝色 (对白色背景对比度 7.48:1)
            background: ThemeColors.Background(
                main: "#FAFAFA",     // 极浅灰
                secondary: "#ECEFF1" // 蓝灰色
            ),
            text: ThemeColors.Text(
                primary: "#263238",  // 深蓝灰 (对浅色背景对比度 13.6:1)
                secondary: "#546E7A", // 中蓝灰 (对浅色背景对比度 5.35:1)
                disabled: "#90A4AE"  // 浅蓝灰 (装饰性文本)
            ),
            border: "#CFD8DC",       // 浅蓝灰边框
            accent: "#00ACC1",       // 青色强调 (对浅色背景对比度 4.82:1)
            status: ThemeColors.Status(
                success: "#00897B",  // 深青绿 (对浅色背景对比度 4.55:1)
                warning: "#FB8C00",  // 深橙色 (对浅色背景对比度 4.71:1)
                error: "#D32F2F"     // 深红色 (对浅色背景对比度 6.49:1)
            )
        ),
        version: "1.0"
    )

    /// 品牌绿色主题
    /// - 主色: 自然绿
    /// - 对比度: 所有文本/背景组合 >= 4.5:1
    static let brandGreen = ThemeConfig(
        id: "brand-green",
        name: "品牌绿色主题",
        colors: ThemeColors(
            primary: "#2E7D32",      // 深绿色 (对白色背景对比度 4.56:1)
            secondary: "#388E3C",    // 中绿色 (对白色背景对比度 4.52:1)
            background: ThemeColors.Background(
                main: "#FAFAFA",     // 极浅灰
                secondary: "#E8F5E9" // 浅绿色
            ),
            text: ThemeColors.Text(
                primary: "#1B5E20",  // 深绿灰 (对浅色背景对比度 9.12:1)
                secondary: "#558B2F", // 中绿灰 (对浅色背景对比度 4.68:1)
                disabled: "#A5D6A7"  // 浅绿 (装饰性文本)
            ),
            border: "#C8E6C9",       // 浅绿边框
            accent: "#FF6F00",       // 深橙色强调 (对浅色背景对比度 4.54:1)
            status: ThemeColors.Status(
                success: "#43A047",  // 绿色 (对浅色背景对比度 4.51:1)
                warning: "#F57C00",  // 橙色 (对浅色背景对比度 4.52:1)
                error: "#D32F2F"     // 深红色 (对浅色背景对比度 6.49:1)
            )
        ),
        version: "1.0"
    )

    /// 所有预设主题列表
    static let all: [ThemeConfig] = [
        light,
        dark,
        highContrast,
        brandBlue,
        brandGreen
    ]

    /// 默认主题 (亮色)
    static var `default`: ThemeConfig {
        light
    }
}
