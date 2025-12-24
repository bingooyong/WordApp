//
//  StudyDashboardView.swift
//  WordApp
//
//  Created by Senior macOS Product Designer on 2024-12-23.
//  学习看板主视图，展示词书任务看板和统计信息
//  采用单页面应用模式：直接替换内容 + 支持后退
//

import SwiftUI

/// 页面状态枚举
enum StudyPageState: Equatable {
    case dashboard
    case learning(task: LearningTaskWithDeck)
    
    static func == (lhs: StudyPageState, rhs: StudyPageState) -> Bool {
        switch (lhs, rhs) {
        case (.dashboard, .dashboard):
            return true
        case let (.learning(task1), .learning(task2)):
            return task1.id == task2.id
        default:
            return false
        }
    }
}

/// 学习看板主视图
/// 展示词书任务看板、统计信息和快速入口
/// 采用单页面应用模式：直接替换内容 + 支持后退
public struct StudyDashboardView: View {
    /// 学习看板 ViewModel
    @StateObject private var viewModel = StudyViewModel()
    
    /// 学习统计服务
    @StateObject private var learningStatisticsService = LearningStatisticsService()
    
    /// 学习统计
    @State private var learningStatistics: LearningStatistics? = nil
    
    /// 显示词书选择器
    @State private var showWordbookPicker = false
    
    /// 显示任务管理
    @State private var showTaskManagement = false
    
    /// 显示学习日历
    @State private var showStudyCalendar = false
    
    /// 当前页面状态（单页面应用模式）
    @State private var pageState: StudyPageState = .dashboard
    
    /// 页面切换动画
    @Namespace private var pageTransition
    
    public var body: some View {
        ZStack {
            // 根据页面状态显示不同内容
            switch pageState {
            case .dashboard:
                dashboardContent
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    .zIndex(0)
                
            case .learning(let task):
                learningContent(task: task)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
                    .zIndex(1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: pageState)
        .onAppear {
            Task {
                await viewModel.loadLearningTasks()
                await loadStatistics()
            }
        }
        .sheet(isPresented: $showWordbookPicker) {
            WordbookPickerView(
                onComplete: { task in
                    showWordbookPicker = false
                    Task {
                        await viewModel.loadLearningTasks()
                        await loadStatistics()
                    }
                },
                onCancel: {
                    showWordbookPicker = false
                }
            )
        }
        .sheet(isPresented: $showTaskManagement) {
            if let currentTask = viewModel.currentTask {
                TaskManagementView(
                    taskWithDeck: currentTask,
                    onComplete: {
                        showTaskManagement = false
                        Task {
                            await viewModel.loadLearningTasks()
                            await loadStatistics()
                        }
                    },
                    onCancel: {
                        showTaskManagement = false
                    }
                )
            }
        }
        .sheet(isPresented: $showStudyCalendar) {
            // 传递当前任务的 taskId（如果有），否则传递 nil 显示汇总数据
            StudyCalendarView(taskId: viewModel.currentTask?.task.id)
        }
    }
    
    // MARK: - 看板内容
    
    private var dashboardContent: some View {
        ZStack {
            // 背景渐变
            backgroundGradient
            
            if viewModel.isLoading {
                loadingView
            } else if viewModel.learningTasks.isEmpty {
                emptyStateView
            } else {
                ScrollView {
                    VStack(spacing: 32) {
                        // 词书切换卡片（水平滑动）
                        wordbookCarouselSection
                        
                        // 统计信息网格
                        statisticsSection
                        
                        // 辅助功能卡片（轻量级）
                        auxiliaryActionsSection
                    }
                    .frame(maxWidth: 1000)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 32)
                }
            }
        }
        .navigationTitle("学习看板")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: 12) {
                    // 管理任务按钮
                    if let currentTask = viewModel.currentTask {
                        Button(action: {
                            showTaskManagement = true
                        }) {
                            Image(systemName: "arrow.2.squarepath")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .buttonStyle(.bordered)
                        .help("管理任务")
                    }
                    
                    // 创建任务按钮
                    Button(action: {
                        showWordbookPicker = true
                    }) {
                        Text("创建任务")
                            .font(.subheadline)
                    }
                    .buttonStyle(ModernButtonStyle(icon: "plus.circle.fill"))
                }
            }
        }
    }
    
    // MARK: - 学习内容（全屏替换）

    private func learningContent(task: LearningTaskWithDeck) -> some View {
        ZStack(alignment: .topLeading) {
            // 1. LearningView 放在底层（不使用 ignoresSafeArea，让内容尊重安全区）
            LearningView(onDismiss: {
                goBackToDashboard()
            })
            
            // 2. 返回按钮放在顶层 (Overlay 模式)
            Button(action: {
                goBackToDashboard()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                    Text("返回看板")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.medium)
                }
                .foregroundColor(.primary.opacity(0.8))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                )
            }
            .buttonStyle(.plain)
            .padding(.leading, 20)
            .padding(.top, 16) // 确保不被窗口红绿灯遮挡
            .zIndex(100)
        }
        // 确保 ZStack 填满屏幕，不留白
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.windowBackgroundColor)) // 防止切换时背景透视
    }
    
    // MARK: - 导航方法
    
    /// 进入学习页面
    private func enterLearning(task: LearningTaskWithDeck) {
        withAnimation {
            pageState = .learning(task: task)
        }
    }
    
    /// 返回看板
    /// 核心修复：强制刷新数据，确保进度实时更新
    private func goBackToDashboard() {
        withAnimation {
            pageState = .dashboard
        }
        // 强制刷新数据（确保进度实时更新）
        Task {
            // 先刷新学习任务（包含进度）
            await viewModel.loadLearningTasks()
            // 再刷新统计信息
            await loadStatistics()
        }
    }
    
    // MARK: - 背景渐变
    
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
    
    // MARK: - 词书切换卡片区域
    
    private var wordbookCarouselSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("我的词书任务")
                    .font(.system(.title2, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if viewModel.learningTasks.count > 1 {
                    Text("左右滑动查看更多")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // 响应式任务卡片容器
            WordbookCarousel(
                tasks: viewModel.learningTasks,
                selectedTaskID: $viewModel.selectedTaskID,
                onContinueLearning: { task in
                    // 单页面应用模式：直接切换到学习页面
                    enterLearning(task: task)
                }
            )
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 统计信息区域
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let stats = learningStatistics {
                StatisticsGrid(statistics: stats)
            } else {
                GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 40) {
                    ProgressView("加载统计数据...")
                        .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 辅助功能区域（轻量级图标卡片）
    
    private var auxiliaryActionsSection: some View {
        HStack(spacing: 16) {
            // 学习日历
            Button(action: {
                showStudyCalendar = true
            }) {
                GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 20) {
                    VStack(spacing: 12) {
                        Image(systemName: "calendar")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                        
                        Text("学习日历")
                            .font(.system(.subheadline, design: .rounded))
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // 添加词书
            Button(action: {
                showWordbookPicker = true
            }) {
                GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 20) {
                    VStack(spacing: 12) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.green, .mint],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                        
                        Text("添加词书")
                            .font(.system(.subheadline, design: .rounded))
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - 空状态视图
    
    private var emptyStateView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "book.closed")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
            
            VStack(spacing: 12) {
                Text("还没有学习任务")
                    .font(.system(.title, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("从词书创建任务开始学习吧")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                showWordbookPicker = true
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Text("从词书创建任务")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [.blue, .blue.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(40)
    }
    
    // MARK: - 加载视图
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("加载学习任务...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 方法
    
    private func loadStatistics() async {
        do {
            let stats = try await learningStatisticsService.getLearningStatistics(taskId: nil)
            await MainActor.run {
                self.learningStatistics = stats
            }
        } catch {
            // 忽略错误
        }
    }
}


// MARK: - 预览

#Preview {
    StudyDashboardView()
        .frame(width: 1200, height: 800)
}

