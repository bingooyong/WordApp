//
//  WordAppApp.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  App 入口文件
//

import SwiftUI

@main
struct WordAppApp: App {
    /// 导航协调器
    @StateObject private var navigationCoordinator = NavigationCoordinator.shared
    
    /// 单词仓库
    @StateObject private var repository = WordRepositoryImpl()
    
    /// 菜单栏视图模型
    @StateObject private var menuBarViewModel = MenuBarViewModel()
    
    /// 应用初始化状态
    @State private var isInitialized = false
    @State private var initializationError: String? = nil
    @State private var hasStartedInitialization = false
    
    var body: some Scene {
        // 主窗口
        WindowGroup {
            Group {
                if isInitialized {
                    MainView()
                        .environmentObject(navigationCoordinator)
                        .environmentObject(repository)
                } else if let error = initializationError {
                    // 初始化错误视图
                    VStack(spacing: Theme.Layout.Spacing.medium) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(Theme.Colors.error)
                        
                        Text("应用初始化失败")
                            .font(Theme.Fonts.title)
                        
                        Text(error)
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Theme.Layout.Padding.large)
                        
                        Button("重试") {
                            initializeDatabase()
                        }
                        .buttonStyle(Theme.ButtonStyle.primary)
                        .padding(.top, Theme.Layout.Padding.medium)
                    }
                    .frame(width: 500, height: 400)
                    .padding()
                } else {
                    // 加载视图
                    VStack(spacing: Theme.Layout.Spacing.medium) {
                        ProgressView()
                            .scaleEffect(1.5)
                        
                        Text("正在初始化...")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .frame(width: 300, height: 200)
                    .onAppear {
                        if !hasStartedInitialization {
                            hasStartedInitialization = true
                            initializeDatabase()
                        }
                    }
                }
            }
        }
        .windowStyle(.automatic)
        .defaultSize(width: 1000, height: 700)
        
        // 菜单栏托盘
        MenuBarExtra {
            MenuBarView(viewModel: menuBarViewModel)
        } label: {
            Label("WordApp", systemImage: "character.book.closed.fill")
        }
        .menuBarExtraStyle(.window)
    }
    
    /// 初始化数据库
    private func initializeDatabase() {
        isInitialized = false
        initializationError = nil
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                // 初始化数据库服务
                try DatabaseService.shared.initialize()
                
                // 确保默认用户存在
                Task { @MainActor in
                    do {
                        let profileService = UserProfileService()
                        try await profileService.ensureDefaultUserExists()
                    } catch {
                        #if DEBUG
                        print("⚠️ 创建默认用户失败: \(error.localizedDescription)")
                        #endif
                    }
                }
                
                // 初始化成功 - 确保在主线程上更新 UI
                DispatchQueue.main.async {
                    self.isInitialized = true
                }
            } catch {
                // 初始化失败
                let errorMessage = error.localizedDescription
                #if DEBUG
                print("❌ 数据库初始化失败: \(errorMessage)")
                #endif
                DispatchQueue.main.async {
                    self.initializationError = errorMessage
                }
            }
        }
    }
}

