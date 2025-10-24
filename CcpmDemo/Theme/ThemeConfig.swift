//
//  ThemeConfig.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #2: 主题系统架构和类型定义
//

import Foundation

/// 主题配置
/// 定义一个完整主题的所有属性
struct ThemeConfig: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let colors: ThemeColors
    let version: String

    // MARK: - Identifiable
    // id 已经在属性中定义
}

/// 主题状态
/// 管理当前主题和所有可用主题
struct ThemeState: Equatable {
    var currentTheme: ThemeConfig
    var presetThemes: [ThemeConfig]
    var customThemes: [ThemeConfig]
    var isLoading: Bool

    init(
        currentTheme: ThemeConfig,
        presetThemes: [ThemeConfig] = [],
        customThemes: [ThemeConfig] = [],
        isLoading: Bool = false
    ) {
        self.currentTheme = currentTheme
        self.presetThemes = presetThemes
        self.customThemes = customThemes
        self.isLoading = isLoading
    }
}
