//
//  CcpmDemoApp.swift
//  CcpmDemo
//
//  Created by HYR on 2025/10/24.
//  Updated by Claude Code on 2025/10/24.
//  GitHub Issue #7: 主题切换核心逻辑
//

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
