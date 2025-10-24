---
name: theme-color-setting
status: backlog
created: 2025-10-24T06:15:44Z
progress: 0%
prd: .claude/prds/theme-color-setting.md
github: https://github.com/HuangYuRun/CcpmDemo/issues/1
---

# Epic: 主题色设置系统 (Theme Color Setting)

## Overview

实现一个轻量级、高性能的移动应用主题系统，支持预设主题和自定义颜色方案。采用 Context API + 本地持久化的架构，确保主题切换流畅、数据可靠，并为未来扩展（如云端同步）预留接口。

**技术要点：**
- 使用 React Context 实现全局主题管理
- JSON 配置驱动的主题系统，便于扩展
- 本地存储优先，可选云端同步
- 性能优化：避免不必要的重渲染

## Architecture Decisions

### 1. 主题管理架构
**决策：** 采用 React Context API + Provider 模式
**理由：**
- 原生支持，无需额外依赖
- 性能足够（配合 useMemo/useCallback）
- 与现有状态管理方案兼容
- 简单直观，易于维护

### 2. 主题配置格式
**决策：** 使用 JSON Schema 定义主题结构
**理由：**
- 类型安全，可验证
- 易于序列化和存储
- 支持版本控制和迁移
- 设计师可直接编辑

```typescript
interface ThemeConfig {
  id: string;
  name: string;
  colors: {
    primary: string;
    secondary: string;
    background: { main: string; secondary: string };
    text: { primary: string; secondary: string; disabled: string };
    border: string;
    accent: string;
    status: { success: string; warning: string; error: string };
  };
}
```

### 3. 持久化策略
**决策：** AsyncStorage (React Native) / MMKV (高性能场景)
**理由：**
- AsyncStorage: 跨平台兼容，满足基本需求
- MMKV: 可选升级，提供更好的性能
- 支持同步/异步读取
- 降级策略：存储失败时使用内存缓存

### 4. 颜色验证
**决策：** 集成 WCAG 对比度检测
**理由：**
- 确保可访问性
- 避免用户创建不可读的主题
- 提供实时反馈和建议

### 5. 性能优化
**决策：**
- 使用 `React.memo` 包装主题相关组件
- Context 分层：ThemeContext 仅提供主题数据，避免频繁更新
- 预加载主题配置，避免运行时 I/O

## Technical Approach

### Frontend Components

#### 核心主题系统
```
src/theme/
├── ThemeProvider.tsx          # 主题 Provider 组件
├── ThemeContext.tsx           # Context 定义
├── hooks/
│   ├── useTheme.ts           # 获取当前主题
│   └── useThemeManager.ts    # 主题管理操作
├── config/
│   ├── themes.json           # 预设主题配置
│   └── schema.json           # 主题 Schema
├── utils/
│   ├── colorUtils.ts         # 颜色工具（验证、转换）
│   └── storage.ts            # 持久化封装
└── types/
    └── theme.types.ts        # TypeScript 类型定义
```

#### UI 组件
```
src/screens/ThemeSettings/
├── ThemeSettingsScreen.tsx   # 主题设置页面
├── components/
│   ├── ThemeList.tsx         # 主题列表
│   ├── ThemePreview.tsx      # 主题预览卡片
│   ├── ColorPicker.tsx       # 颜色选择器
│   └── CustomThemeEditor.tsx # 自定义主题编辑器
└── styles/
    └── styles.ts             # 样式（使用主题变量）
```

### State Management

**主题状态结构：**
```typescript
interface ThemeState {
  currentTheme: ThemeConfig;
  presetThemes: ThemeConfig[];
  customThemes: ThemeConfig[];
  isLoading: boolean;
}

interface ThemeActions {
  setTheme: (themeId: string) => void;
  createCustomTheme: (theme: ThemeConfig) => void;
  updateCustomTheme: (id: string, theme: Partial<ThemeConfig>) => void;
  deleteCustomTheme: (id: string) => void;
  resetToDefault: () => void;
}
```

### Data Persistence

#### 本地存储
- **Key:** `@app/theme_settings`
- **Value:** JSON 字符串，包含当前主题 ID 和自定义主题列表
- **读取时机：** 应用启动时
- **写入时机：** 主题切换/自定义主题保存时（防抖 500ms）

#### 云端同步（可选 - Phase 2）
- 用户登录时上传本地主题设置
- 定期同步（每 24 小时或主题变更时）
- 冲突解决：最后修改时间优先

### Infrastructure

#### 性能监控
- 主题切换响应时间追踪
- 内存使用监控
- 渲染性能分析（React DevTools Profiler）

#### 错误处理
```typescript
// 降级策略
try {
  const savedTheme = await loadThemeFromStorage();
  applyTheme(savedTheme);
} catch (error) {
  logError('Failed to load theme', error);
  applyTheme(DEFAULT_THEME); // 回退到默认主题
}
```

#### 测试策略
- **单元测试：** 颜色工具、主题验证逻辑
- **集成测试：** ThemeProvider、持久化
- **UI 测试：** 主题设置页面交互
- **快照测试：** 各主题下的关键组件

## Implementation Strategy

### Phase 1: 核心主题系统 (Week 1-2)
**目标：** 实现基础主题切换和预设主题

1. **主题基础架构**
   - 创建 ThemeProvider 和 Context
   - 定义主题类型和配置结构
   - 实现 5 个预设主题（亮色、暗色、高对比度、品牌主题 x2）

2. **主题应用机制**
   - 实现主题切换逻辑
   - 集成到应用根组件
   - 更新现有组件以使用主题变量

3. **本地持久化**
   - 实现 AsyncStorage 封装
   - 主题加载和保存逻辑
   - 错误处理和降级

### Phase 2: 主题设置 UI (Week 2-3)
**目标：** 用户可以浏览和切换预设主题

1. **主题设置页面**
   - 设置入口集成
   - 主题列表 UI
   - 主题预览组件

2. **交互优化**
   - 主题切换动画
   - 当前主题标识
   - 恢复默认功能

### Phase 3: 自定义主题 (Week 3-4)
**目标：** 用户可以创建和管理自定义主题

1. **颜色选择器**
   - HEX/RGB 输入
   - 可视化色盘
   - 颜色验证和对比度检测

2. **自定义主题管理**
   - 创建自定义主题
   - 编辑和删除
   - 主题命名
   - 最多 3 个限制

3. **实时预览**
   - 颜色修改实时反馈
   - 预览界面

### Phase 4: 优化和测试 (Week 4)
**目标：** 性能优化、全面测试

1. **性能优化**
   - React.memo 优化
   - Context 分层
   - 减少重渲染

2. **测试覆盖**
   - 单元测试
   - 集成测试
   - E2E 测试

3. **文档和发布**
   - 使用文档
   - 技术文档
   - 发布准备

### 风险缓解

| 风险 | 缓解措施 |
|------|----------|
| 主题切换性能问题 | 早期性能测试，使用 Profiler 识别瓶颈 |
| 跨平台样式不一致 | 建立跨平台测试环境，平台特定处理 |
| 用户创建不可读主题 | 强制对比度检测，提供警告和建议 |
| 存储失败导致数据丢失 | 实现降级策略，定期备份 |

## Task Breakdown Preview

将创建以下 **8 个核心任务**：

- [ ] **Task 1: 主题系统架构和类型定义**
  - ThemeProvider、Context、hooks
  - TypeScript 类型定义
  - 预设主题配置文件

- [ ] **Task 2: 主题切换核心逻辑**
  - 主题应用机制
  - 现有组件集成
  - 性能优化（memo、Context 分层）

- [ ] **Task 3: 本地持久化实现**
  - AsyncStorage 封装
  - 主题加载/保存逻辑
  - 错误处理和降级策略

- [ ] **Task 4: 主题设置 UI 页面**
  - 主题列表界面
  - 主题预览组件
  - 设置入口集成

- [ ] **Task 5: 颜色选择器组件**
  - HEX/RGB 输入
  - 可视化色盘
  - 颜色验证和对比度检测

- [ ] **Task 6: 自定义主题管理**
  - 创建/编辑/删除自定义主题
  - 主题命名和限制
  - 实时预览功能

- [ ] **Task 7: 主题切换动画和体验优化**
  - 平滑过渡动画
  - 加载状态处理
  - 错误提示

- [ ] **Task 8: 测试和文档**
  - 单元测试和集成测试
  - 性能测试和优化
  - 使用文档编写

## Dependencies

### 外部依赖
- **@react-native-async-storage/async-storage** - 本地持久化（或 MMKV）
- **react-native-color-picker** - 颜色选择器（或自研）
- **tinycolor2** - 颜色工具库（转换、对比度计算）

### 内部依赖
- **设计团队：** 提供 5 个预设主题的完整设计规范
- **设置模块：** 主题设置入口集成点
- **UI 组件库：** 需要支持主题变量的组件

### 前置条件
- UI 组件库已使用变量/props 管理颜色（而非硬编码）
- 应用已有基础的设置页面
- 本地存储权限已配置

### 阻塞因素（如有）
- 设计规范未完成会阻塞 Task 1
- UI 组件库不支持主题变量需要重构

## Success Criteria (Technical)

### 性能基准
- ✅ 主题切换响应时间 < 300ms (P99)
- ✅ 颜色选择器打开时间 < 200ms
- ✅ 主题加载不增加应用启动时间 > 100ms
- ✅ 内存增加 < 5MB

### 质量标准
- ✅ 单元测试覆盖率 > 80%
- ✅ 所有预设主题通过 WCAG 2.1 AA 标准
- ✅ 零崩溃率（主题相关）
- ✅ 主题保存成功率 > 99.5%

### 功能验收
- ✅ 5 个预设主题可正常切换
- ✅ 自定义主题创建/编辑/删除功能完整
- ✅ 主题持久化和恢复正常
- ✅ 所有 UI 组件正确应用主题
- ✅ 支持 iOS 13+ 和 Android 8+

### 用户体验
- ✅ 主题切换无卡顿
- ✅ 颜色选择器易用性测试通过（5 人以上）
- ✅ 无障碍功能测试通过（VoiceOver/TalkBack）

## Estimated Effort

### 总体时间线
- **MVP 版本（预设主题 + 基础切换）：** 2 周
- **完整版本（包含自定义主题）：** 4 周
- **优化和测试：** +1 周
- **总计：** 4-5 周

### 资源需求
- **前端开发：** 1 人（全职）或 2 人（分工）
- **UI/UX 设计：** 0.5 人（提供设计规范和审查）
- **测试：** 0.3 人（测试用例编写和执行）

### 关键路径
1. 主题系统架构（Task 1）→ 必须先完成
2. 主题切换逻辑（Task 2）→ 依赖 Task 1
3. 设置 UI（Task 4）→ 可与 Task 2-3 并行
4. 自定义主题（Task 5-6）→ 依赖 Task 1-3
5. 测试和优化（Task 7-8）→ 最后阶段

### 里程碑
- **Week 2：** MVP 可用（预设主题切换 + 持久化）
- **Week 3：** 主题设置 UI 完成
- **Week 4：** 自定义主题功能完整
- **Week 5：** 测试和发布准备完成

## Notes

### 简化建议
1. **MVP 优先：** 先实现预设主题切换，验证架构可行性
2. **复用现有：** 如已有颜色选择器组件，直接集成
3. **延后云端同步：** V1.0 仅实现本地持久化，云端同步作为 V2.0
4. **预设主题优先：** 自定义主题可作为可选功能延后

### 扩展性考虑
- 主题配置支持版本字段，便于未来迁移
- ThemeProvider 接口预留云端同步钩子
- 颜色 Schema 支持扩展字段（如渐变、阴影等）

## Tasks Created

- [ ] #2 - 主题系统架构和类型定义 (parallel: true, size: M, 12-16h)
- [ ] #7 - 主题切换核心逻辑 (parallel: false, depends on: #2, size: M, 12-14h)
- [ ] #8 - 本地持久化实现 (parallel: true, conflicts with: #7, size: S, 6-8h)
- [ ] #9 - 主题设置 UI 页面 (parallel: true, depends on: #2,#7, size: M, 10-12h)
- [ ] #3 - 颜色选择器组件 (parallel: true, depends on: #2, size: M, 10-12h)
- [ ] #4 - 自定义主题管理 (parallel: false, depends on: #2,#7,#8,#3, size: L, 14-16h)
- [ ] #5 - 主题切换动画和体验优化 (parallel: true, depends on: #2,#7,#9, size: S, 6-8h)
- [ ] #6 - 测试和文档 (parallel: false, depends on: all, size: L, 16-20h)

**总计：**
- 总任务数：8
- 可并行任务：5 个 (#2, #8, #9, #3, #5)
- 顺序任务：3 个 (#7, #4, #6)
- 预计总工时：86-106 小时
- 预计工期：4-5 周（1-2 人团队）

**关键路径：**
#2 → #7 → #4 → #6 (约 54-66 小时)
