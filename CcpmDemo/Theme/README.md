# Theme System - 主题系统

## 概述

这是为 CcpmDemo 应用创建的主题系统,支持预设主题和自定义主题。所有预设主题的颜色对比度均符合 **WCAG 2.1 AA 标准**。

## 架构

### 核心组件

1. **ThemeColors.swift** - 颜色定义和类型
2. **ThemeConfig.swift** - 主题配置和状态
3. **PresetThemes.swift** - 5 个预设主题
4. **ThemeManager.swift** - 主题管理器 (类似 React 的 ThemeProvider)
5. **ThemeEnvironment.swift** - SwiftUI 环境值和便捷修饰符

### 类型定义

```swift
// 主题颜色
struct ThemeColors {
    let primary: String
    let secondary: String
    let background: Background
    let text: Text
    let border: String
    let accent: String
    let status: Status
}

// 主题配置
struct ThemeConfig {
    let id: String
    let name: String
    let colors: ThemeColors
    let version: String
}

// 主题状态
struct ThemeState {
    var currentTheme: ThemeConfig
    var presetThemes: [ThemeConfig]
    var customThemes: [ThemeConfig]
    var isLoading: Bool
}
```

## 预设主题

### 1. 亮色主题 (light) - 默认
- **主色**: 蓝色系 (#1976D2)
- **背景**: 白色 (#FFFFFF)
- **文本**: 深灰色 (#212121)
- **对比度**: ✅ 所有组合 >= 4.5:1

### 2. 暗色主题 (dark)
- **主色**: 亮蓝色 (#90CAF9)
- **背景**: 深黑色 (#121212)
- **文本**: 白色 (#FFFFFF)
- **对比度**: ✅ 所有组合 >= 4.5:1

### 3. 高对比度主题 (high-contrast)
- **主色**: 纯蓝色 (#0000FF)
- **背景**: 纯白色 (#FFFFFF)
- **文本**: 纯黑色 (#000000)
- **对比度**: ✅ 所有组合 >= 7:1 (AAA 级别)

### 4. 品牌蓝色主题 (brand-blue)
- **主色**: 深蓝色 (#0D47A1)
- **背景**: 极浅灰 (#FAFAFA)
- **文本**: 深蓝灰 (#263238)
- **对比度**: ✅ 所有组合 >= 4.5:1

### 5. 品牌绿色主题 (brand-green)
- **主色**: 深绿色 (#2E7D32)
- **背景**: 极浅灰 (#FAFAFA)
- **文本**: 深绿灰 (#1B5E20)
- **对比度**: ✅ 所有组合 >= 4.5:1

## 使用方法

### 1. 在应用入口注入主题管理器

```swift
import SwiftUI

@main
struct CcpmDemoApp: App {
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .themeProvider(themeManager)
        }
    }
}
```

### 2. 访问当前主题

```swift
import SwiftUI

struct MyView: View {
    @Environment(\.theme) var theme

    var body: some View {
        Text("Hello World")
            .foregroundColor(theme.colors.textPrimaryColor)
            .background(theme.colors.backgroundMainColor)
    }
}
```

### 3. 使用主题管理器

```swift
import SwiftUI

struct ThemeSettingsView: View {
    @Environment(\.themeManager) var themeManager

    var body: some View {
        List {
            ForEach(themeManager.getAllThemes()) { theme in
                Button(theme.name) {
                    themeManager.setTheme(theme.id)
                }
            }
        }
    }
}
```

### 4. 使用便捷修饰符

```swift
import SwiftUI

struct StyledView: View {
    var body: some View {
        VStack {
            Text("Primary Text")
                .themedForeground(.primary)

            Text("Secondary Text")
                .themedForeground(.secondary)

            Button("Action") { }
                .themedForeground(.accent)
                .padding()
                .themedBackground(.secondary)
                .themedBorder(width: 2, cornerRadius: 8)
        }
        .themedBackground(.main)
    }
}
```

### 5. 状态颜色

```swift
struct StatusView: View {
    var body: some View {
        HStack {
            Text("Success")
                .themedForeground(.success)

            Text("Warning")
                .themedForeground(.warning)

            Text("Error")
                .themedForeground(.error)
        }
    }
}
```

## 主题管理操作

### 切换主题

```swift
// 切换到暗色主题
themeManager.setTheme("dark")

// 切换到高对比度主题
themeManager.setTheme("high-contrast")

// 重置到默认主题
themeManager.resetToDefault()
```

### 创建自定义主题

```swift
let customTheme = ThemeConfig(
    id: "my-custom-theme",
    name: "我的主题",
    colors: ThemeColors(
        primary: "#FF5722",
        secondary: "#FF7043",
        background: ThemeColors.Background(
            main: "#FAFAFA",
            secondary: "#F5F5F5"
        ),
        text: ThemeColors.Text(
            primary: "#212121",
            secondary: "#757575",
            disabled: "#BDBDBD"
        ),
        border: "#E0E0E0",
        accent: "#FF9800",
        status: ThemeColors.Status(
            success: "#4CAF50",
            warning: "#FFC107",
            error: "#F44336"
        )
    ),
    version: "1.0"
)

themeManager.createCustomTheme(customTheme)
```

### 更新自定义主题

```swift
// 更新已存在的自定义主题
themeManager.updateCustomTheme(id: "my-custom-theme", updatedTheme: newTheme)
```

### 删除自定义主题

```swift
themeManager.deleteCustomTheme(id: "my-custom-theme")
```

## WCAG 对比度验证

所有预设主题已通过以下标准验证:

- ✅ **正常文本**: 对比度 >= 4.5:1 (WCAG 2.1 AA)
- ✅ **大文本**: 对比度 >= 3:1 (WCAG 2.1 AA)
- ✅ **高对比度主题**: 对比度 >= 7:1 (WCAG 2.1 AAA)

验证工具: https://webaim.org/resources/contrastchecker/

## 持久化

主题系统自动保存用户选择:

- **当前主题 ID**: 保存在 UserDefaults
- **自定义主题列表**: 使用 JSON 编码保存
- **自动加载**: 应用启动时自动恢复上次选择的主题

## 性能优化

- ✅ 使用 `@Published` 实现响应式更新
- ✅ 环境值注入,避免全局变量
- ✅ 颜色计算结果缓存
- ✅ 只更新需要的视图

## Preview 支持

在 SwiftUI Preview 中使用主题:

```swift
struct MyView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            MyView()
                .previewTheme(PresetThemes.light)
                .previewDisplayName("Light Theme")

            MyView()
                .previewTheme(PresetThemes.dark)
                .previewDisplayName("Dark Theme")

            MyView()
                .previewTheme(PresetThemes.highContrast)
                .previewDisplayName("High Contrast")
        }
    }
}
```

## 扩展性

主题系统预留了扩展能力:

- ✅ 版本字段支持未来迁移
- ✅ 自定义主题数量可限制
- ✅ 可添加更多颜色属性
- ✅ 支持云端同步 (待实现)

## 注意事项

1. **对比度**: 创建自定义主题时注意检查对比度
2. **持久化**: 自定义主题会自动保存到本地
3. **主题切换**: 切换主题会立即应用到所有视图
4. **默认主题**: 如果加载失败会回退到亮色主题

## 技术细节

### 对应 React 概念

- `ThemeManager` ≈ React Context Provider
- `@Environment(\.theme)` ≈ `useTheme()` hook
- `@Environment(\.themeManager)` ≈ `useThemeManager()` hook
- `themeProvider()` modifier ≈ `<ThemeProvider>`

### SwiftUI 特性

- 使用 `EnvironmentValues` 实现依赖注入
- 使用 `@ObservedObject` 实现响应式
- 使用 `ViewModifier` 封装主题样式
- 支持 SwiftUI Preview

## 未来扩展

- [ ] 主题编辑器 UI
- [ ] 主题导入/导出
- [ ] 云端同步
- [ ] 动态主题 (根据时间自动切换)
- [ ] 主题动画过渡

---

**Created**: 2025-10-24
**Version**: 1.0
**GitHub Issue**: #2
