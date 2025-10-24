//
//  ThemeColors.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #2: 主题系统架构和类型定义
//

import SwiftUI

/// 主题颜色定义
/// 包含应用中所有需要的颜色配置
struct ThemeColors: Codable, Equatable {
    // MARK: - 主色调
    let primary: String
    let secondary: String

    // MARK: - 背景色
    struct Background: Codable, Equatable {
        let main: String
        let secondary: String
    }
    let background: Background

    // MARK: - 文本色
    struct Text: Codable, Equatable {
        let primary: String
        let secondary: String
        let disabled: String
    }
    let text: Text

    // MARK: - 其他颜色
    let border: String
    let accent: String

    // MARK: - 状态色
    struct Status: Codable, Equatable {
        let success: String
        let warning: String
        let error: String
    }
    let status: Status

    // MARK: - Color 转换扩展
    /// 将十六进制颜色字符串转换为 SwiftUI Color
    var primaryColor: Color {
        Color(hex: primary)
    }

    var secondaryColor: Color {
        Color(hex: secondary)
    }

    var backgroundMainColor: Color {
        Color(hex: background.main)
    }

    var backgroundSecondaryColor: Color {
        Color(hex: background.secondary)
    }

    var textPrimaryColor: Color {
        Color(hex: text.primary)
    }

    var textSecondaryColor: Color {
        Color(hex: text.secondary)
    }

    var textDisabledColor: Color {
        Color(hex: text.disabled)
    }

    var borderColor: Color {
        Color(hex: border)
    }

    var accentColor: Color {
        Color(hex: accent)
    }

    var successColor: Color {
        Color(hex: status.success)
    }

    var warningColor: Color {
        Color(hex: status.warning)
    }

    var errorColor: Color {
        Color(hex: status.error)
    }
}

// MARK: - Color Hex 扩展
extension Color {
    /// 从十六进制字符串创建 Color
    /// - Parameter hex: 十六进制颜色字符串 (如 "#FF0000" 或 "FF0000")
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    /// 将 Color 转换为十六进制字符串
    func toHex() -> String? {
        guard let components = UIColor(self).cgColor.components else {
            return nil
        }

        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])

        return String(format: "#%02lX%02lX%02lX",
                     lroundf(r * 255),
                     lroundf(g * 255),
                     lroundf(b * 255))
    }
}
