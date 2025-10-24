//
//  ThemeManager.swift
//  CcpmDemo
//
//  Created by Claude Code on 2025/10/24.
//  GitHub Issue #2: 主题系统架构和类型定义
//

import SwiftUI
import Combine

/// 主题管理器
/// 负责主题切换、自定义主题管理、持久化等功能
/// 相当于 React 的 ThemeProvider + useThemeManager
class ThemeManager: ObservableObject {
    // MARK: - Published Properties
    @Published private(set) var state: ThemeState

    // MARK: - Private Properties
    private let userDefaults = UserDefaults.standard
    private let currentThemeKey = "currentThemeId"
    private let customThemesKey = "customThemes"

    // MARK: - Initialization
    init() {
        // 加载保存的主题或使用默认主题
        let savedThemeId = userDefaults.string(forKey: currentThemeKey)
        let currentTheme: ThemeConfig

        if let savedThemeId = savedThemeId,
           let theme = PresetThemes.all.first(where: { $0.id == savedThemeId }) {
            currentTheme = theme
        } else {
            currentTheme = PresetThemes.default
        }

        // 加载自定义主题
        let customThemes = Self.loadCustomThemes()

        // 初始化状态
        self.state = ThemeState(
            currentTheme: currentTheme,
            presetThemes: PresetThemes.all,
            customThemes: customThemes,
            isLoading: false
        )
    }

    // MARK: - Public Methods

    /// 设置主题
    /// - Parameter themeId: 主题 ID
    /// 性能要求: 响应时间 < 300ms
    func setTheme(_ themeId: String) {
        let startTime = Date()

        // 在预设主题中查找
        if let theme = state.presetThemes.first(where: { $0.id == themeId }) {
            state.currentTheme = theme
            saveCurrentThemeId(themeId)
            logPerformance(startTime: startTime, themeId: themeId)
            return
        }

        // 在自定义主题中查找
        if let theme = state.customThemes.first(where: { $0.id == themeId }) {
            state.currentTheme = theme
            saveCurrentThemeId(themeId)
            logPerformance(startTime: startTime, themeId: themeId)
            return
        }

        print("⚠️ Theme with id '\(themeId)' not found")
    }

    /// 记录主题切换性能
    private func logPerformance(startTime: Date, themeId: String) {
        let elapsed = Date().timeIntervalSince(startTime)
        let elapsedMs = elapsed * 1000

        // 性能指标输出
        print("✅ Theme switched to '\(themeId)' in \(String(format: "%.2f", elapsedMs))ms")

        // 性能检查
        if elapsedMs > 300 {
            print("⚠️ Performance Warning: Theme switch took \(String(format: "%.2f", elapsedMs))ms (> 300ms threshold)")
        }

        #if DEBUG
        // 调试模式下输出详细性能信息
        if elapsedMs > 100 {
            print("📊 Performance Info:")
            print("   - Start time: \(startTime)")
            print("   - End time: \(Date())")
            print("   - Duration: \(String(format: "%.2f", elapsedMs))ms")
            print("   - Theme ID: \(themeId)")
            print("   - Preset themes count: \(state.presetThemes.count)")
            print("   - Custom themes count: \(state.customThemes.count)")
        }
        #endif
    }

    /// 创建自定义主题
    /// - Parameter theme: 主题配置
    func createCustomTheme(_ theme: ThemeConfig) {
        // 检查是否已存在
        if state.customThemes.contains(where: { $0.id == theme.id }) {
            print("⚠️ Custom theme with id '\(theme.id)' already exists")
            return
        }

        // 添加到自定义主题列表
        state.customThemes.append(theme)
        saveCustomThemes()
    }

    /// 更新自定义主题
    /// - Parameters:
    ///   - id: 主题 ID
    ///   - updatedTheme: 更新后的主题配置
    func updateCustomTheme(id: String, updatedTheme: ThemeConfig) {
        guard let index = state.customThemes.firstIndex(where: { $0.id == id }) else {
            print("⚠️ Custom theme with id '\(id)' not found")
            return
        }

        state.customThemes[index] = updatedTheme
        saveCustomThemes()

        // 如果当前主题是被更新的主题,则同步更新
        if state.currentTheme.id == id {
            state.currentTheme = updatedTheme
        }
    }

    /// 删除自定义主题
    /// - Parameter id: 主题 ID
    func deleteCustomTheme(id: String) {
        state.customThemes.removeAll { $0.id == id }
        saveCustomThemes()

        // 如果删除的是当前主题,切换到默认主题
        if state.currentTheme.id == id {
            resetToDefault()
        }
    }

    /// 重置到默认主题
    func resetToDefault() {
        state.currentTheme = PresetThemes.default
        saveCurrentThemeId(PresetThemes.default.id)
    }

    /// 获取所有可用主题
    func getAllThemes() -> [ThemeConfig] {
        return state.presetThemes + state.customThemes
    }

    // MARK: - Private Methods

    /// 保存当前主题 ID
    private func saveCurrentThemeId(_ themeId: String) {
        userDefaults.set(themeId, forKey: currentThemeKey)
    }

    /// 保存自定义主题列表
    private func saveCustomThemes() {
        if let encoded = try? JSONEncoder().encode(state.customThemes) {
            userDefaults.set(encoded, forKey: customThemesKey)
        }
    }

    /// 加载自定义主题列表
    private static func loadCustomThemes() -> [ThemeConfig] {
        guard let data = UserDefaults.standard.data(forKey: "customThemes"),
              let themes = try? JSONDecoder().decode([ThemeConfig].self, from: data) else {
            return []
        }
        return themes
    }
}

// MARK: - Environment Key
private struct ThemeManagerKey: EnvironmentKey {
    static let defaultValue = ThemeManager()
}

extension EnvironmentValues {
    /// 主题管理器环境值
    /// 使用方式: @Environment(\.themeManager) var themeManager
    var themeManager: ThemeManager {
        get { self[ThemeManagerKey.self] }
        set { self[ThemeManagerKey.self] = newValue }
    }
}

// MARK: - View Extension
extension View {
    /// 注入主题管理器到环境
    /// - Parameter themeManager: 主题管理器实例
    /// - Returns: 注入了主题管理器的视图
    func themeManager(_ themeManager: ThemeManager) -> some View {
        self.environment(\.themeManager, themeManager)
    }
}
