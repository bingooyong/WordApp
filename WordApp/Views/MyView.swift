//
//  MyView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  "我的"界面，整合用户信息、学习统计、功能入口
//  Redesigned on 2024-12-23 with modern Apple-style UI
//

import SwiftUI

/// "我的"界面视图（现代化设计）
/// 使用玻璃态效果、响应式布局和 Apple 设计规范
public struct MyView: View {
    /// 用户信息服务
    @StateObject private var profileService = UserProfileService()
    
    /// 学习统计服务
    @StateObject private var statisticsService = LearningStatisticsService()
    
    /// 学习任务服务
    @StateObject private var learningTaskService = LearningTaskService()
    
    /// 单词仓库（用于导航）
    @StateObject private var wordRepository = WordRepositoryImpl()
    
    /// 当前用户信息
    @State private var userProfile: UserProfile? = nil
    
    /// 学习统计
    @State private var learningStatistics: LearningStatistics? = nil
    
    /// 当前学习任务
    @State private var currentLearningTask: LearningTask? = nil
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 显示用户信息编辑界面
    @State private var showProfileEdit = false
    
    /// 响应式列数（根据窗口大小调整）
    @State private var gridColumns: Int = 3
    
    public var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                backgroundGradient
                
                // 主内容
                ScrollView {
                    VStack(spacing: 32) {
                        // 内容容器（响应式最大宽度）
                        VStack(spacing: 32) {
                            // 用户信息区域
                            UserProfileHeader(
                                userProfile: userProfile,
                                onEditTap: {
                                    showProfileEdit = true
                                }
                            )
                            
                            // 统计数据区域
                            StatisticsGrid(statistics: learningStatistics)
                            
                            // 功能入口网格
                            menuGridSection
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 32)
                        .frame(maxWidth: 1000) // 限制最大宽度，保持可读性
                    }
                }
            }
            .navigationTitle("我的")
            .refreshable {
                await refreshData()
            }
            .onAppear {
                loadData()
                updateGridColumns()
            }
            .onChange(of: currentLearningTask) { _ in
                loadData()
            }
            .sheet(isPresented: $showProfileEdit) {
                UserProfileEditView {
                    loadData()
                }
            }
        }
    }
    
    // MARK: - 背景
    
    /// 背景渐变
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(NSColor.controlBackgroundColor),
                Color(NSColor.controlBackgroundColor).opacity(0.8),
                Color.blue.opacity(0.03),
                Color.purple.opacity(0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    // MARK: - 功能菜单网格
    
    /// 功能菜单网格区域
    @ViewBuilder
    private var menuGridSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            Text("我的学习")
                .font(.system(.title2, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            // 菜单网格
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: gridColumns), spacing: 16) {
                // 我的记录
                MenuCard(
                    item: MenuItem(
                        title: "我的记录",
                        icon: "clock.arrow.circlepath",
                        color: .blue,
                        action: {
                            // TODO: 导航到学习记录历史视图
                            print("我的记录")
                        }
                    )
                )
                
                // 词书
                NavigationLink(destination: {
                    DeckManagementView()
                        .environmentObject(wordRepository)
                }) {
                    MenuCard(
                        item: MenuItem(
                            title: "词书",
                            icon: "book.fill",
                            color: .indigo,
                            action: {}
                        )
                    )
                }
                .buttonStyle(.plain)
                
                // 学习日历
                NavigationLink(destination: {
                    StudyCalendarView(taskId: currentLearningTask?.id)
                }) {
                    MenuCard(
                        item: MenuItem(
                            title: "学习日历",
                            icon: "calendar",
                            color: .green,
                            action: {}
                        )
                    )
                }
                .buttonStyle(.plain)
                
                // 学习设置
                MenuCard(
                    item: MenuItem(
                        title: "学习设置",
                        icon: "gearshape.fill",
                        color: .orange,
                        action: {
                            // TODO: 导航到学习设置视图
                            print("学习设置")
                        }
                    )
                )
                
                // 提醒学习
                NavigationLink(destination: {
                    ReminderSettingsView {
                        // 关闭回调
                    }
                }) {
                    MenuCard(
                        item: MenuItem(
                            title: "提醒学习",
                            icon: "bell.fill",
                            color: .red,
                            action: {}
                        )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - 响应式布局
    
    /// 更新网格列数（根据窗口大小）
    private func updateGridColumns() {
        // 可以根据窗口大小动态调整
        // 这里使用固定值，可以根据需要扩展
        gridColumns = 3
    }
    
    // MARK: - 数据加载
    
    /// 加载数据
    private func loadData() {
        isLoading = true
        errorMessage = nil
        
        Task {
            await refreshData()
        }
    }
    
    /// 刷新数据
    private func refreshData() async {
        do {
            // 加载用户信息
            let profile = try await profileService.getCurrentUserProfile()
            if profile == nil {
                // 如果用户不存在，创建默认用户
                try await profileService.ensureDefaultUserExists()
                let newProfile = try await profileService.getCurrentUserProfile()
                await MainActor.run {
                    self.userProfile = newProfile
                }
            } else {
                await MainActor.run {
                    self.userProfile = profile
                }
            }
            
            // 加载学习任务
            let task = try await learningTaskService.getActiveLearningTask()
            await MainActor.run {
                self.currentLearningTask = task
            }
            
            // 加载学习统计
            let taskId = task?.id
            let stats = try await statisticsService.getLearningStatistics(taskId: taskId)
            await MainActor.run {
                self.learningStatistics = stats
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}

/// "我的"界面预览
#Preview {
    MyView()
        .frame(width: 1000, height: 800)
}


