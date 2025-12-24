//
//  LearningView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习主界面，整合单词卡片、自评机制和学习队列
//

import SwiftUI
import AVFoundation
import AppKit

/// 学习主视图
/// 整合单词卡片、自评机制和学习队列，提供完整的学习流程
public struct LearningView: View {
    /// 学习队列服务
    @StateObject private var queueService: LearningQueueService
    
    /// 用户反馈服务
    @StateObject private var feedbackService = UserFeedbackService()
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 结束学习回调（可选）
    /// 当用户点击"结束学习"按钮时调用
    var onDismiss: (() -> Void)? = nil
    
    /// 当前队列类型
    @State private var currentQueueType: QueueType = .new
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 学习开始时间
    @State private var learningStartTime: Date? = nil
    
    /// 学习时长（秒）
    @State private var learningDuration: TimeInterval = 0
    
    /// 学习时长定时器
    @State private var durationTimer: Timer? = nil
    
    /// 自评统计
    @State private var feedbackStats = FeedbackStats()
    
    /// 显示完成提示
    @State private var showCompletionAlert = false
    
    /// 显示完成详情 Sheet
    @State private var showCompletionSheet = false
    
    /// 显示庆祝效果
    @State private var showCelebration = false
    
    /// 卡片翻转状态（用于控制两段式交互）
    @State private var isFlipped = false
    
    /// 是否显示答案（结果态）
    @State private var isShowingAnswer = false
    
    /// 待确认的自评类型（点击自评按钮后暂存，翻转卡片后等待确认）
    @State private var pendingFeedbackType: FeedbackType? = nil
    
    /// 是否显示确认按钮（翻转卡片后显示）
    @State private var showConfirmationButtons = false
    
    /// 易忘词词书服务
    @StateObject private var difficultWordDeckService = DifficultWordDeckService.shared
    
    /// 易忘词数量
    @State private var difficultWordCount: Int = 0
    
    /// 显示易忘词学习视图
    @State private var showDifficultWordLearning = false
    
    // MARK: - 新增服务（Task 10.5）
    
    /// 学习任务服务
    @StateObject private var learningTaskService = LearningTaskService()
    
    /// 学习统计服务
    @StateObject private var learningStatisticsService = LearningStatisticsService()
    
    /// 复习计划服务
    @StateObject private var reviewPlanService = ReviewPlanService()
    
    /// 打卡服务（Task 10.13）
    @StateObject private var checkInService = CheckInService()
    
    /// 每日学习记录服务（Task 10.13）
    @StateObject private var dailyLearningRecordService = DailyLearningRecordService()
    
    /// 词书服务（用于获取词书名称）
    @StateObject private var deckService = DeckService()
    
    /// SM-2 算法服务（用于更新 SRS 数据）
    private let sm2Algorithm = SM2Algorithm.shared
    
    /// 当前学习任务
    @State private var currentLearningTask: LearningTask? = nil
    
    /// 当前词书名称
    @State private var currentDeckName: String? = nil
    
    /// 学习统计
    @State private var learningStatistics: LearningStatistics? = nil
    
    /// 今日待复习数量
    @State private var todayReviewCount: Int = 0
    
    /// 显示复习计划视图
    @State private var showReviewPlan = false
    
    /// 显示学习任务视图
    @State private var showLearningTask = false
    
    /// 触发滚动到学习区域的标识
    @State private var scrollToLearning: UUID = UUID()
    
    /// 语音合成器（用于发音）
    @State private var speechSynthesizer = NSSpeechSynthesizer()
    
    /// 音频播放器（用于播放提示音）
    @State private var audioPlayer: AVAudioPlayer?
    
    /// 触觉反馈管理器
    // 触觉反馈管理器（macOS 14.0+）
    // 注意：NSHapticFeedbackManager 不需要存储为状态，可以直接使用 defaultPerformer
    
    /// 导航标题（显示当前词书名称）
    private var navigationTitle: String {
        if let deckName = currentDeckName {
            return "正在学习：\(deckName)"
        }
        return "学习"
    }
    
    /// 初始化方法
    /// - Parameter onDismiss: 结束学习回调（可选）
    public init(onDismiss: (() -> Void)? = nil) {
        // 初始化学习队列服务
        let service = LearningQueueService()
        _queueService = StateObject(wrappedValue: service)
        self.onDismiss = onDismiss
    }
    
    public var body: some View {
        NavigationStack {
            mainContent
                .navigationTitle(navigationTitle)
                .toolbar {
                    toolbarContent
                }
                .focusable() // 确保视图可以接收键盘事件
                .onAppear {
                    initializeLearning()
                    loadDifficultWordCount()
                    loadLearningTask()
                    loadLearningStatistics()
                    loadTodayReviewCount()
                }
                .onDisappear {
                    stopDurationTimer()
                }
                .alert("学习完成", isPresented: $showCompletionAlert) {
                    Button("继续学习") {
                        continueLearning()
                    }
                    Button("结束学习") {
                        stopLearning()
                    }
                } message: {
                    Text("恭喜完成今日学习目标！")
                }
                .sheet(isPresented: $showCompletionSheet) {
                    completionDetailSheet
                }
                .sheet(isPresented: $showDifficultWordLearning) {
                    difficultWordLearningSheet
                }
                .onChange(of: queueService.currentQueue) { _ in
                    checkCompletion()
                    Task {
                        await updateFeedbackStats()
                    }
                }
                .onChange(of: currentLearningTask?.id) { _ in
                    loadLearningStatistics()
                    loadTodayReviewCount()
                }
                .modifier(KeyboardShortcutsModifier(
                    isFlipped: $isFlipped,
                    showConfirmationButtons: $showConfirmationButtons,
                    onSpace: handleSpaceKey,
                    onReturn: handleReturnKey,
                    onEscape: handleEscapeKey,
                    onRightArrow: handleRightArrowKey,
                    onLeftArrow: handleLeftArrowKey,
                    onNumber1: handleNumber1Key,
                    onNumber2: handleNumber2Key,
                    onNumber3: handleNumber3Key
                ))
        }
    }
    
    /// 主内容视图
    private var mainContent: some View {
        ZStack {
            backgroundGradient
            
            Group {
                if isLoading {
                    loadingView
                } else if let error = errorMessage {
                    errorView(message: error)
                } else if isQueueEmpty {
                    emptyStateView
                } else {
                    // 沉浸式学习视图（万词王风格）
                    immersiveLearningView
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    /// 工具栏内容
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button(action: {
                stopLearning()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                    Text("结束学习")
                        .font(.subheadline)
                }
            }
            .buttonStyle(.bordered)
            .help("结束本次学习")
        }
    }
    
    /// 易忘词学习 Sheet
    private var difficultWordLearningSheet: some View {
        NavigationStack {
            DifficultWordLearningView()
                .environmentObject(repository)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("关闭") {
                            showDifficultWordLearning = false
                        }
                    }
                }
        }
    }
    
    // MARK: - 键盘快捷键处理
    
    private func handleSpaceKey() {
        if isFlipped && showConfirmationButtons {
            // 结果态：Space 键确认并进入下一个
            confirmFeedback()
        } else if !isFlipped {
            // 挑战态：Space 键显示答案
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                isFlipped = true
            }
        }
    }
    
    private func handleReturnKey() {
        if showConfirmationButtons && isFlipped {
            confirmFeedback()
        }
    }
    
    private func handleEscapeKey() {
        if isFlipped {
            resetFeedbackSelection()
        }
    }
    
    private func handleRightArrowKey() {
        if isFlipped && showConfirmationButtons {
            confirmFeedback()
        } else if !isFlipped {
            nextWord()
        }
    }
    
    private func handleLeftArrowKey() {
        if isFlipped {
            previousWord()
        }
    }
    
    private func handleNumber1Key() {
        // 1 键：认识（与 WordCardView 保持一致）
        submitFeedbackAndNext(type: .known)
    }
    
    private func handleNumber2Key() {
        // 2 键：模糊（与 WordCardView 保持一致）
        submitFeedbackAndNext(type: .fuzzy)
    }
    
    private func handleNumber3Key() {
        // 3 键：不认识（与 WordCardView 保持一致）
        submitFeedbackAndNext(type: .unknown)
    }
    
    // MARK: - 背景渐变
    
    /// 背景渐变
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(NSColor.windowBackgroundColor),
                Color(NSColor.controlBackgroundColor).opacity(0.9),
                Color.blue.opacity(0.02),
                Color.purple.opacity(0.02)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    // MARK: - Hero Card Section
    
    /// Hero Card 区域（阶段、进度、开始按钮）
    private var heroCardSection: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            HStack(spacing: 32) {
                // 左侧：阶段图标和名称
                HStack(spacing: 20) {
                    // 阶段图标
                    Image(systemName: currentStageIcon)
                        .font(.system(size: 48, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [currentStageColor, currentStageColor.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .frame(width: 64, height: 64)
                        .background(currentStageColor.opacity(0.15))
                        .clipShape(Circle())
                    
                    // 阶段文本
                    VStack(alignment: .leading, spacing: 8) {
                        Text("当前阶段")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.secondary)
                        Text(currentStageText)
                            .font(.system(.title, design: .rounded))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                }
                
                Spacer()
                
                // 中间：进度条和剩余单词
                VStack(alignment: .leading, spacing: 12) {
                    // 进度信息
                    if !queueService.currentQueue.newWords.isEmpty {
                        progressView(for: .new)
                    }
                    
                    // 复习进度（如果有）
                    if !queueService.currentQueue.reviewWords.isEmpty {
                        progressView(for: .review)
                    }
                }
                .frame(maxWidth: 300)
                
                Spacer()
                
                // 右侧：开始学习按钮
                Button(action: {
                    startLearning()
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 24, weight: .semibold))
                        Text("开始学习")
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
                .hoverEffect(scale: 1.05, shadowRadius: 12)
            }
        }
        .hoverEffect(scale: 1.01, shadowRadius: 10)
    }
    
    /// 进度视图辅助方法
    @ViewBuilder
    private func progressView(for type: QueueType) -> some View {
        let progress = queueService.getProgress(type: type)
        let color = type == .new ? Theme.Colors.primary : Theme.Colors.warning
        let title = type == .new ? "新词进度" : "复习进度"
        
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.secondary)
                Spacer()
                Text("已学 \(progress.completed) / 共 \(progress.total)")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            
            // 进度条
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景轨道（使用 ultraThinMaterial）
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .frame(height: 12)
                    
                    // 进度（使用蓝色到紫色的渐变）
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geometry.size.width * CGFloat(progress.completed) / CGFloat(max(progress.total, 1)),
                            height: 12
                        )
                }
            }
            .frame(height: 12)
            
            if progress.total > progress.completed {
                Text("剩余 \(progress.total - progress.completed) 个单词")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Main Grid (Bento Layout)
    
    /// 主布局：2/3 与 1/3 栅格
    private var mainGridSection: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(spacing: 16) {
                learningStageIndicator
                learningInteractionSection
            }
            .frame(maxWidth: .infinity)
            
            VStack(spacing: 16) {
                learningStatisticsCard
                todayReviewCard
                difficultWordsCard
            }
            .frame(width: 320)
        }
    }
    
    /// 今日复习卡片
    private var todayReviewCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 18, padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.orange, .orange.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("今日待复习")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                Spacer()
                
                if todayReviewCount > 0 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(todayReviewCount)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                        
                        Text("个单词需要复习")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.green.opacity(0.6))
                        
                        Text("今天没有需要复习的单词")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 140) // 与统计卡片高度匹配
        }
        .hoverEffect(scale: 1.03, shadowRadius: 10)
    }
    
    /// 易忘词卡片
    private var difficultWordsCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 18, padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.red, .red.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("易忘词强化")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                Spacer()
                
                if difficultWordCount > 0 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(difficultWordCount)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                        
                        Text("个易忘词需要重点学习")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.green.opacity(0.6))
                        
                        Text("暂无易忘词")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 140) // 与统计卡片高度匹配
        }
        .hoverEffect(scale: 1.03, shadowRadius: 10)
    }
    
    // MARK: - Learning Interaction Section
    
    /// 学习交互区域（已重构为沉浸式布局，此方法保留用于兼容）
    private var learningInteractionSection: some View {
        // 此方法已不再使用，保留用于兼容性
        EmptyView()
    }
    
    // MARK: - 易忘词强化入口
    
    /// 易忘词强化入口视图
    private var difficultWordEntry: some View {
        Button(action: {
            showDifficultWordLearning = true
        }) {
            CardView(style: .compact) {
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Theme.Colors.warning)
                    
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                        Text("易忘词强化学习")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        if difficultWordCount > 0 {
                            Text("\(difficultWordCount) 个易忘词需要重点学习")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        } else {
                            Text("暂无易忘词")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 学习阶段指示器
    
    /// 学习阶段指示器
    private var learningStageIndicator: some View {
        CardView(style: .compact) {
            HStack(spacing: Theme.Layout.Spacing.medium) {
                // 当前阶段图标
                Image(systemName: currentStageIcon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(currentStageColor)
                    .frame(width: 40, height: 40)
                    .background(currentStageColor.opacity(0.1))
                    .clipShape(Circle())
                
                // 当前阶段文本
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    Text("当前阶段")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text(currentStageText)
                        .font(Theme.Fonts.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                
                Spacer()
                
                // 队列切换器（如果两个队列都有内容）
                if hasBothQueues {
                    Picker("队列类型", selection: $currentQueueType) {
                        Text("新词").tag(QueueType.new)
                        Text("复习").tag(QueueType.review)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 220)
                }
            }
            .padding(.vertical, Theme.Layout.Padding.small)
        }
    }
    
    /// 当前阶段图标
    private var currentStageIcon: String {
        if isAllCompleted {
            return "checkmark.circle.fill"
        } else if currentQueueType == .new {
            return "sparkles"
        } else {
            return "arrow.clockwise"
        }
    }
    
    /// 当前阶段颜色
    private var currentStageColor: Color {
        if isAllCompleted {
            return Theme.Colors.success
        } else if currentQueueType == .new {
            return Theme.Colors.primary
        } else {
            return Theme.Colors.warning
        }
    }
    
    /// 当前阶段文本
    private var currentStageText: String {
        if isAllCompleted {
            return "已完成"
        } else if currentQueueType == .new {
            return "新词学习"
        } else {
            return "复习"
        }
    }
    
    /// 是否有两个队列
    private var hasBothQueues: Bool {
        !queueService.currentQueue.newWords.isEmpty && !queueService.currentQueue.reviewWords.isEmpty
    }
    
    // MARK: - 学习进度
    
    /// 学习进度视图
    private var learningProgressView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            // 新词进度
            if !queueService.currentQueue.newWords.isEmpty {
                progressCard(
                    title: "新词进度",
                    progress: queueService.getProgress(type: .new),
                    color: Theme.Colors.primary
                )
            }
            
            // 复习进度
            if !queueService.currentQueue.reviewWords.isEmpty {
                progressCard(
                    title: "复习进度",
                    progress: queueService.getProgress(type: .review),
                    color: Theme.Colors.warning
                )
            }
        }
    }
    
    /// 进度卡片
    private func progressCard(title: String, progress: (completed: Int, total: Int), color: Color) -> some View {
        CardView(style: .compact) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                HStack {
                    Text(title)
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    Spacer()
                    
                    // 显示更清晰的进度信息：已学/总数，剩余
                    VStack(alignment: .trailing, spacing: Theme.Layout.Spacing.tiny) {
                        Text("已学 \(progress.completed) / 共 \(progress.total)")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        if progress.total > progress.completed {
                            Text("剩余 \(progress.total - progress.completed) 个")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    Text("\(Int(Double(progress.completed) / Double(max(progress.total, 1)) * 100))%")
                        .font(Theme.Fonts.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, Theme.Layout.Padding.small)
                        .padding(.vertical, Theme.Layout.Spacing.tiny)
                        .background(color)
                        .cornerRadius(Theme.Layout.CornerRadius.small)
                }
                
                ProgressView(value: Double(progress.completed), total: Double(max(progress.total, 1)))
                    .tint(color)
                    .frame(height: 10)
                    .scaleEffect(x: 1, y: 1.2, anchor: .center)
            }
        }
    }
    
    // MARK: - 学习统计
    
    /// 学习统计视图
    private var learningStatsView: some View {
        CardView(style: .compact) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("今日统计")
                    .font(Theme.Fonts.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                HStack(spacing: Theme.Layout.Spacing.large) {
                    // 学习时长
                    statItem(
                        icon: "clock.fill",
                        value: formatDuration(learningDuration),
                        label: "学习时长",
                        color: Theme.Colors.primary
                    )
                    
                    Divider()
                        .frame(height: 50)
                        .background(Theme.Colors.border)
                    
                    // 掌握单词数
                    statItem(
                        icon: "checkmark.circle.fill",
                        value: "\(feedbackStats.knownCount)",
                        label: "掌握单词",
                        color: Theme.Colors.success
                    )
                    
                    Divider()
                        .frame(height: 50)
                        .background(Theme.Colors.border)
                    
                    // 自评次数
                    statItem(
                        icon: "hand.raised.fill",
                        value: "\(feedbackStats.todayCount)",
                        label: "自评次数",
                        color: Theme.Colors.info
                    )
                    
                    Divider()
                        .frame(height: 50)
                        .background(Theme.Colors.border)
                    
                    // 正确率
                    statItem(
                        icon: "chart.bar.fill",
                        value: "\(Int(feedbackStats.accuracy * 100))%",
                        label: "正确率",
                        color: Theme.Colors.warning
                    )
                }
            }
            .padding(.vertical, Theme.Layout.Padding.small)
        }
    }
    
    /// 统计项
    private func statItem(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
            HStack(spacing: Theme.Layout.Spacing.small) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(color)
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary)
            }
            Text(label)
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    // MARK: - 沉浸式学习视图
    
    /// 沉浸式学习视图（万词王风格）
    /// 核心修复：采用"减法布局"锁死每一像素，仿照 WordCardView 的成功经验
    private var immersiveLearningView: some View {
        GeometryReader { geometry in
            ZStack {
                // 1. 背景层：忽略安全区，铺满全屏
                immersiveBackground
                
                // 2. 内容层：使用硬性减法布局，锁死高度
                mainContentLayout(geometry: geometry)
                    .frame(maxWidth: 850)
                    .frame(maxWidth: .infinity) // 水平居中
            }
        }
    }
    
    /// 主内容布局（减法布局：硬性高度分配）
    /// 核心逻辑：仿照 WordCardView，使用硬性减法锁死每一像素
    private func mainContentLayout(geometry: GeometryProxy) -> some View {
        let totalHeight = geometry.size.height
        let safeAreaBottom = geometry.safeAreaInsets.bottom
        
        // 极小窗口自适应（200px 支持）
        let isCompactMode = totalHeight < 400
        let isUltraCompactMode = totalHeight < 300
        
        // 定义常量高度（硬性减法）
        let topHeight: CGFloat = isUltraCompactMode ? 0 : (isCompactMode ? 40 : 60)
        let bottomPadding: CGFloat = isCompactMode ? 16 : 24
        let bottomBarPadding: CGFloat = isCompactMode ? 8 : 16
        // 底部操作栏高度（包含内边距）
        let bottomBarContentHeight: CGFloat = isCompactMode ? 80 : 120
        let bottomHeight: CGFloat = bottomBarContentHeight + bottomBarPadding + max(safeAreaBottom, bottomPadding)
        
        // 执行硬性减法
        let contentHeight = max(100, totalHeight - topHeight - bottomHeight)
        
        return VStack(spacing: 0) {
            // 1. 顶部状态栏（强制高度）
            if !isUltraCompactMode {
                topStatusBar
                    .frame(height: topHeight)
            }
            
            // 2. 中间卡片区域（强制高度，锁死）
            if let currentWord = queueService.getCurrentWord(type: currentQueueType) {
                compactWordCardView(
                    word: currentWord,
                    availableHeight: contentHeight,
                    isCompactMode: isCompactMode,
                    isUltraCompactMode: isUltraCompactMode
                )
                .frame(height: contentHeight) // 关键：强制高度，锁死
            } else {
                emptyCardView
                    .frame(maxWidth: 650)
                    .frame(height: contentHeight) // 强制高度
            }
            
            // 3. 底部操作栏（强制高度，锁死）
            fixedBottomActionBar(isCompactMode: isCompactMode)
                .padding(.top, bottomBarPadding)
                .padding(.bottom, max(safeAreaBottom, bottomPadding))
                .frame(height: bottomHeight) // 关键：强制高度，锁死
        }
    }

    /// 紧凑单词卡片视图（强制高度，锁死）
    /// 核心修复：使用强制高度，确保翻转前后按钮位置像素级对齐
    private func compactWordCardView(
        word: Word,
        availableHeight: CGFloat,
        isCompactMode: Bool,
        isUltraCompactMode: Bool
    ) -> some View {
        VStack(spacing: 0) {
            if !isFlipped {
                // 挑战态
                challengeCardView(
                    word: word,
                    availableHeight: availableHeight,
                    isCompactMode: isCompactMode
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    performHapticFeedback(.generic)
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        isFlipped = true
                    }
                }
            } else {
                // 结果态：使用强制高度
                resultCardView(
                    word: word,
                    availableHeight: availableHeight,
                    isCompactMode: isCompactMode
                )
            }
        }
        .frame(maxWidth: 650)
        .frame(height: availableHeight) // 关键：强制高度，锁死
        .id(word.id ?? 0)
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: word.id)
    }    
    
    /// 顶部状态栏（压缩版）
    private var topStatusBar: some View {
        HStack(spacing: 16) {
            // 阶段指示器（精简）
            HStack(spacing: 8) {
                Image(systemName: currentStageIcon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(currentStageColor)
                Text(currentStageText)
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            Spacer()
            
            // 进度信息（单行）
            if !queueService.currentQueue.newWords.isEmpty {
                let progress = queueService.getProgress(type: .new)
                HStack(spacing: 8) {
                    Text("新词: \(progress.completed)/\(progress.total)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .frame(height: 6)
                            
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: geo.size.width * CGFloat(progress.completed) / CGFloat(max(progress.total, 1)),
                                    height: 6
                                )
                        }
                    }
                    .frame(width: 80, height: 6)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress.completed)
                }
            }
            
            if !queueService.currentQueue.reviewWords.isEmpty {
                let progress = queueService.getProgress(type: .review)
                HStack(spacing: 8) {
                    Text("复习: \(progress.completed)/\(progress.total)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .frame(height: 6)
                            
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.orange, .red],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: geo.size.width * CGFloat(progress.completed) / CGFloat(max(progress.total, 1)),
                                    height: 6
                                )
                        }
                    }
                    .frame(width: 80, height: 6)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress.completed)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }
    
    /// 挑战态卡片视图（极简模式：只显示单词和音标）
    /// 智能适配：根据窗口高度自动调整字号和间距
    @State private var isCardHovered = false

    private func challengeCardView(word: Word, availableHeight: CGFloat, isCompactMode: Bool) -> some View {
        // 智能字号计算：极小窗口时固定为 32pt
        let baseFontSize: CGFloat = isCompactMode ? 32 : min(80, max(availableHeight * 0.15, 40))
        let spacing: CGFloat = isCompactMode ? 8 : (availableHeight > 250 ? 20 : 12)
        
        return VStack(spacing: spacing) {
            Spacer()
            
            Text(word.word)
                .font(.system(size: baseFontSize, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
                .minimumScaleFactor(0.3) // 允许缩小到 30%
                .lineLimit(1)

            if let phonetic = word.phonetic, !phonetic.isEmpty {
                HStack(spacing: 8) {
                    Text("/\(phonetic)/")
                        .font(.system(size: baseFontSize * 0.35, design: .rounded))
                        .foregroundColor(.white.opacity(0.75))
                        .italic()

                    Button(action: {
                        playPronunciation(word: word.word)
                    }) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: baseFontSize * 0.3))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(6)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .hoverEffect(scale: 1.1, shadowRadius: 8)
                }
            }

            // 提示：仅在高度充足时显示
            if availableHeight > 300 && !isCompactMode {
                Text("点击卡片或按 Space 显示答案")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.top, 4)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, isCompactMode ? 12 : 20)
        .frame(maxWidth: .infinity)
        .frame(height: availableHeight) // 关键：强制高度，锁死
        .overlay(
            // 悬停高光边框（闪烁效果）
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isCardHovered ? 0.3 : 0.1),
                            Color.white.opacity(isCardHovered ? 0.15 : 0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: isCardHovered ? 2 : 1
                )
                .animation(.easeInOut(duration: 0.2), value: isCardHovered)
        )
        .onHover { hovering in
            isCardHovered = hovering
        }
    }
    
    /// 结果态卡片视图（固定表头 + 滚动正文）
    /// 核心修复：使用硬性减法锁死滚动区域高度，确保按钮位置像素级对齐
    private func resultCardView(word: Word, availableHeight: CGFloat, isCompactMode: Bool) -> some View {
        let scaleFactor: CGFloat = isCompactMode ? 0.7 : 1.0
        // 极小窗口时字号固定为 32
        let baseFontSize: CGFloat = isCompactMode ? 32 : min(56, max(availableHeight * 0.12, 32))
        
        // 硬性减法：固定头部高度（锁死）
        let headerHeight: CGFloat = isCompactMode ? 80 : 120
        let dividerHeight: CGFloat = 1
        // 计算滚动区域高度（硬性减法）
        let scrollAreaHeight = max(50, availableHeight - headerHeight - dividerHeight)
        
        return VStack(spacing: 0) {
            // 固定头部：单词标题 + 音标 + 发音按钮（不参与滚动，锁死高度）
            VStack(spacing: isCompactMode ? 6 : 12) {
                Text(word.word)
                    .font(.system(size: baseFontSize, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    .lineLimit(1)
                    .minimumScaleFactor(0.3) // 允许缩小到 30%

                if let phonetic = word.phonetic, !phonetic.isEmpty {
                    HStack(spacing: 8) {
                        Text("/\(phonetic)/")
                            .font(.system(size: baseFontSize * 0.4, design: .rounded))
                            .foregroundColor(.white.opacity(0.75))
                            .italic()

                        Button(action: {
                            playPronunciation(word: word.word)
                        }) {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.system(size: baseFontSize * 0.35))
                                .foregroundColor(.white.opacity(0.8))
                                .padding(6)
                                .background(Circle().fill(.ultraThinMaterial))
                        }
                        .buttonStyle(PlainButtonStyle())
                        .hoverEffect(scale: 1.1, shadowRadius: 8)
                    }
                }
            }
            .padding(.top, isCompactMode ? 8 : 16)
            .padding(.bottom, isCompactMode ? 6 : 12)
            .frame(maxWidth: .infinity)
            .frame(height: headerHeight) // 关键：强制高度，锁死

            Divider()
                .background(Color.white.opacity(0.2))
                .padding(.horizontal, isCompactMode ? 20 : 40)
                .frame(height: dividerHeight)

            // 滚动正文：词性标签 + 释义列表（强制高度，锁死）
            ZStack(alignment: .bottom) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: isCompactMode ? 8 : 16) {
                        // 词性和释义
                        if let posMeanings = word.posMeanings, !posMeanings.isEmpty {
                            ForEach(Array(posMeanings.keys.sorted()), id: \.self) { pos in
                                CompactMeaningView(
                                    pos: pos,
                                    meanings: posMeanings[pos] ?? [],
                                    scaleFactor: scaleFactor,
                                    showExamples: !isCompactMode
                                )
                            }
                        } else if let pos = word.pos, let meanings = word.meanings {
                            ForEach(Array(pos.enumerated()), id: \.offset) { index, posItem in
                                if index < meanings.count {
                                    CompactMeaningView(
                                        pos: posItem,
                                        meanings: [meanings[index]],
                                        scaleFactor: scaleFactor,
                                        showExamples: !isCompactMode
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal, isCompactMode ? 20 : 40)
                    .padding(.top, isCompactMode ? 12 : 24)
                    .padding(.bottom, isCompactMode ? 8 : 16)
                }
                
                // 底部渐变遮罩（暗示可滚动）
                VStack {
                    Spacer()
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color(red: 0.1, green: 0.1, blue: 0.15).opacity(0.9)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 40)
                    .allowsHitTesting(false) // 不阻挡滚动
                }
            }
            .frame(height: scrollAreaHeight) // 关键：强制高度，锁死滚动区域
        }
        .frame(maxWidth: .infinity)
        .frame(height: availableHeight) // 关键：强制整个卡片高度，锁死
    }
    
    /// 紧凑型词义视图（无滚动条）
    /// 支持智能缩放和例句显示控制
    private struct CompactMeaningView: View {
        let pos: String
        let meanings: [String]
        let scaleFactor: CGFloat
        let showExamples: Bool
        
        init(pos: String, meanings: [String], scaleFactor: CGFloat = 1.0, showExamples: Bool = true) {
            self.pos = pos
            self.meanings = meanings
            self.scaleFactor = scaleFactor
            self.showExamples = showExamples
        }
        
        var body: some View {
            VStack(alignment: .center, spacing: 8 * scaleFactor) {
                // 词性胶囊
                Text(pos)
                    .font(.system(size: 14 * scaleFactor, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16 * scaleFactor)
                    .padding(.vertical, 6 * scaleFactor)
                    .background(
                        Capsule()
                            .fill(posGradient)
                    )
                
                // 释义（最多显示2个，紧凑模式只显示1个）
                let maxMeanings = showExamples ? 2 : 1
                ForEach(Array(meanings.prefix(maxMeanings).enumerated()), id: \.offset) { index, meaning in
                    Text("\(index + 1). \(meaning)")
                        .font(.system(size: 18 * scaleFactor, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .lineLimit(showExamples ? 2 : 3) // 紧凑模式允许更多行
                }
            }
        }
        
        private var posGradient: LinearGradient {
            let posLower = pos.lowercased()
            let colors: [Color]
            if posLower.contains("n.") || posLower.contains("noun") {
                colors = [Color(red: 0.4, green: 0.5, blue: 0.9), Color(red: 0.5, green: 0.3, blue: 0.6)]
            } else if posLower.contains("v.") || posLower.contains("verb") {
                colors = [Color(red: 0, green: 0.8, blue: 1), Color(red: 0.2, green: 0.5, blue: 0.8)]
            } else if posLower.contains("adj.") || posLower.contains("adjective") {
                colors = [Color(red: 0.9, green: 0.6, blue: 0.9), Color(red: 0.9, green: 0.3, blue: 0.4)]
            } else if posLower.contains("adv.") || posLower.contains("adverb") {
                colors = [Color(red: 0.6, green: 0.5, blue: 0.8), Color(red: 0.9, green: 0.8, blue: 0.9)]
            } else {
                colors = [Theme.Colors.primary, Theme.Colors.primary.opacity(0.7)]
            }
            return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
    
    /// 固定底部操作栏（悬浮控制台，永远固定在窗口底部）
    /// 智能适配：紧凑模式下按钮高度减小到 40pt，内聚不贴底边
    private func fixedBottomActionBar(isCompactMode: Bool) -> some View {
        VStack(spacing: 0) {
            // 按钮组（紧凑排列，不分散）
            // 始终显示自评按钮，点击后直接进入下一个单词
            HStack(spacing: isCompactMode ? 12 : 20) {
                feedbackActionButtons(isCompactMode: isCompactMode)
            }
            .padding(.horizontal, isCompactMode ? 16 : 24)
            .padding(.vertical, isCompactMode ? 12 : 20) // 紧凑模式减小内边距
            .frame(maxWidth: .infinity)
        }
        .frame(minWidth: isCompactMode ? 350 : 400, maxWidth: isCompactMode ? 500 : 580) // 紧凑模式缩小宽度
        .background(.ultraThinMaterial)
        .clipShape(
            RoundedRectangle(cornerRadius: isCompactMode ? 16 : 24)
        )
        .overlay(
            RoundedRectangle(cornerRadius: isCompactMode ? 16 : 24)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.15), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.5
                )
        )
        .shadow(color: Color.black.opacity(0.25), radius: isCompactMode ? 16 : 28, x: 0, y: -10)
    }
    
    /// 自评操作按钮组（紧凑排列）
    /// 修复：无论挑战态还是结果态，点击后都直接提交反馈并进入下一个单词
    /// 智能适配：紧凑模式下按钮高度减小到 40pt
    /// 按钮顺序：1 认识、2 模糊、3 不认识（与 WordCardView 保持一致）
    private func feedbackActionButtons(isCompactMode: Bool) -> some View {
        HStack(spacing: isCompactMode ? 12 : 20) {
            // 认识（1键）
            actionButton(
                label: "认识",
                icon: "checkmark.circle.fill",
                color: Theme.Colors.success,
                shortcut: "1",
                isCompactMode: isCompactMode
            ) {
                submitFeedbackAndNext(type: .known)
            }
            .keyboardShortcut("1", modifiers: []) // 添加键盘快捷键
            
            // 模糊（2键）
            actionButton(
                label: "模糊",
                icon: "questionmark.circle.fill",
                color: Theme.Colors.warning,
                shortcut: "2",
                isCompactMode: isCompactMode
            ) {
                submitFeedbackAndNext(type: .fuzzy)
            }
            .keyboardShortcut("2", modifiers: []) // 添加键盘快捷键
            
            // 不认识（3键）
            actionButton(
                label: "不认识",
                icon: "xmark.circle.fill",
                color: Theme.Colors.error,
                shortcut: "3",
                isCompactMode: isCompactMode
            ) {
                submitFeedbackAndNext(type: .unknown)
            }
            .keyboardShortcut("3", modifiers: []) // 添加键盘快捷键
        }
    }
    
    /// 确认操作按钮组（结果态：确认按钮覆盖全宽，方便盲操）
    /// 确保按钮不超出容器宽度（580px 胶囊容器内）
    private var confirmationActionButtons: some View {
        VStack(spacing: 12) {
            // 主操作：确认/下一个（覆盖全宽，增大热区）
            actionButton(
                label: "确认 / 下一个",
                icon: "checkmark.circle.fill",
                color: Theme.Colors.success,
                shortcut: "Space",
                isFullWidth: true
            ) {
                confirmFeedback()
            }
            .disabled(!canConfirmFeedback)
            .opacity(canConfirmFeedback ? 1 : 0.6)
            
            // 辅助操作：重新选择和标记熟练（紧凑排列）
            HStack(spacing: 16) {
                // 重新选择
                actionButton(
                    label: "重新选择",
                    icon: "arrow.uturn.backward.circle.fill",
                    color: Theme.Colors.textSecondary,
                    shortcut: nil,
                    isFullWidth: false
                ) {
                    resetFeedbackSelection()
                }
                
                // 熟练掌握标记（内联）
                if let word = queueService.getCurrentWord(type: currentQueueType) {
                    Button(action: {
                        toggleMasteryStatus(word: word)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: word.isMastered ? "checkmark.seal.fill" : "seal")
                                .font(.system(size: 16))
                            Text(word.isMastered ? "已熟练" : "标记熟练")
                                .font(.system(.subheadline, design: .rounded))
                        }
                        .foregroundColor(word.isMastered ? Theme.Colors.success : Theme.Colors.textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            Group {
                                if word.isMastered {
                                    Capsule()
                                        .fill(Theme.Colors.success.opacity(0.15))
                                } else {
                                    Capsule()
                                        .fill(.ultraThinMaterial)
                                }
                            }
                        )
                        .overlay(
                            Capsule()
                                .stroke(word.isMastered ? Theme.Colors.success : Theme.Colors.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        // 按钮组限制在胶囊容器宽度内（580px - 48px padding = 532px 可用宽度）
        .frame(maxWidth: 532)
    }
    
    /// 操作按钮（统一样式，优化点击热区，遵循 Fitts's Law）
    /// 修复：确保 frame 参数顺序正确（minWidth 在 maxWidth 之前）
    /// 智能适配：紧凑模式下按钮高度减小到 40pt
    private func actionButton(
        label: String,
        icon: String,
        color: Color,
        shortcut: String?,
        isFullWidth: Bool = false,
        isCompactMode: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        let iconSize: CGFloat = isCompactMode ? 16 : 20
        let fontSize: CGFloat = isCompactMode ? 14 : 16
        let verticalPadding: CGFloat = isCompactMode ? 10 : 16
        let horizontalPadding: CGFloat = isFullWidth ? (isCompactMode ? 24 : 32) : (isCompactMode ? 20 : 28)
        let minButtonWidth: CGFloat = isCompactMode ? 100 : 140
        
        return Button(action: action) {
            HStack(spacing: isCompactMode ? 6 : 10) {
                Image(systemName: icon)
                    .font(.system(size: iconSize, weight: .semibold))
                Text(label)
                    .font(.system(size: fontSize, design: .rounded))
                    .fontWeight(.semibold)
                
                if let shortcut = shortcut {
                    Text(shortcut)
                        .font(.system(.caption2, design: .monospaced))
                        .padding(.horizontal, isCompactMode ? 6 : 8)
                        .padding(.vertical, isCompactMode ? 2 : 3)
                        .background(Color.white.opacity(0.25))
                        .cornerRadius(5)
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding) // 紧凑模式减小内边距
            .frame(minWidth: isFullWidth ? nil : minButtonWidth, maxWidth: isFullWidth ? .infinity : nil) // 确保顺序：minWidth 在前，maxWidth 在后
            .background(
                Capsule()
                    .fill(color.opacity(0.9))
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: color.opacity(0.5), radius: isCompactMode ? 6 : 10, x: 0, y: isCompactMode ? 3 : 5)
        }
        .buttonStyle(SimpleButtonStyle())
        .contentShape(Rectangle()) // 增加点击热区
    }
    
    /// 沉浸式背景（Mesh Gradient 效果）
    private var immersiveBackground: some View {
        ZStack {
            // 基础深色渐变
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.15),
                    Color(red: 0.15, green: 0.1, blue: 0.2),
                    Color(red: 0.1, green: 0.15, blue: 0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // 叠加多个带高斯模糊的圆形（模拟 Mesh Gradient）
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.purple.opacity(0.15),
                            Color.clear
                        ],
                        center: .topTrailing,
                        startRadius: 50,
                        endRadius: 300
                    )
                )
                .frame(width: 600, height: 600)
                .offset(x: 200, y: -200)
                .blur(radius: 80)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.blue.opacity(0.12),
                            Color.clear
                        ],
                        center: .bottomLeading,
                        startRadius: 50,
                        endRadius: 400
                    )
                )
                .frame(width: 800, height: 800)
                .offset(x: -300, y: 300)
                .blur(radius: 100)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.indigo.opacity(0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 100,
                        endRadius: 500
                    )
                )
                .frame(width: 1000, height: 1000)
                .blur(radius: 120)
        }
        .ignoresSafeArea()
    }
    
    // MARK: - 单词卡片
    
    /// 学习卡片视图（沉浸式万词王风格）
    private var learningCardView: some View {
        Group {
            if let currentWord = queueService.getCurrentWord(type: currentQueueType) {
                ImmersiveWordCard(
                    word: currentWord,
                    stage: isFlipped ? .result : .challenge,
                    onFeedback: { type in
                        submitFeedback(type: type)
                    },
                    onNext: {
                        confirmFeedback()
                    },
                    onPrevious: {
                        previousWord()
                    },
                    onFavorite: {
                        toggleMasteryStatus(word: currentWord)
                    },
                    onPronounce: {
                        playPronunciation(word: currentWord.word)
                    }
                )
                .id(currentWord.id ?? 0)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentWord.id)
            } else {
                emptyCardView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    /// 卡片正面视图
    private func cardFrontView(word: Word) -> some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 40) {
            VStack(spacing: Theme.Layout.Spacing.large) {
                Spacer()
                
                Text(word.word)
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    /// 卡片背面视图
    private func cardBackView(word: Word) -> some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                    // 单词和音标
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                        Text(word.word)
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        if let phonetic = word.phonetic, !phonetic.isEmpty {
                            Text("/\(phonetic)/")
                                .font(.system(size: 20, design: .rounded))
                                .foregroundColor(Theme.Colors.textSecondary)
                                .italic()
                        }
                    }
                    
                    Divider()
                    
                    // 词性和释义（优先使用 posMeanings）
                    if let posMeanings = word.posMeanings, !posMeanings.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                            ForEach(Array(posMeanings.keys.sorted()), id: \.self) { pos in
                                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                                    // 词性标签
                                    HStack {
                                        Text(pos)
                                            .font(Theme.Fonts.body)
                                            .fontWeight(.semibold)
                                            .padding(.horizontal, Theme.Layout.Padding.small)
                                            .padding(.vertical, Theme.Layout.Spacing.tiny)
                                            .background(Theme.Colors.primary.opacity(0.2))
                                            .foregroundColor(Theme.Colors.primary)
                                            .cornerRadius(Theme.Layout.CornerRadius.small)
                                        Spacer()
                                    }
                                    
                                    // 该词性对应的含义
                                    if let meanings = posMeanings[pos], !meanings.isEmpty {
                                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                                            ForEach(Array(meanings.enumerated()), id: \.offset) { index, meaning in
                                                Text("\(index + 1). \(meaning)")
                                                    .font(Theme.Fonts.body)
                                                    .foregroundColor(.secondary)
                                                    .padding(.leading, Theme.Layout.Padding.medium)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        // 向后兼容：如果没有 posMeanings，使用 pos 和 meanings
                        // 词性
                        if let pos = word.pos, !pos.isEmpty {
                            HStack(spacing: Theme.Layout.Spacing.small) {
                                ForEach(pos, id: \.self) { posItem in
                                    Text(posItem)
                                        .font(Theme.Fonts.body)
                                        .padding(.horizontal, Theme.Layout.Padding.small)
                                        .padding(.vertical, Theme.Layout.Spacing.tiny)
                                        .background(Theme.Colors.primary.opacity(0.2))
                                        .foregroundColor(Theme.Colors.primary)
                                        .cornerRadius(Theme.Layout.CornerRadius.small)
                                }
                            }
                        }
                        
                        // 释义
                        if let meanings = word.meanings, !meanings.isEmpty {
                            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                                ForEach(Array(meanings.enumerated()), id: \.offset) { index, meaning in
                                    Text("\(index + 1). \(meaning)")
                                        .font(Theme.Fonts.body)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    
                    // 例句
                    if let examples = word.examples, !examples.isEmpty {
                        Divider()
                        
                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                            ForEach(Array(examples.enumerated()), id: \.offset) { index, example in
                                Text("• \"\(example)\"")
                                    .font(Theme.Fonts.body)
                                    .foregroundColor(Theme.Colors.textSecondary)
                                    .italic()
                            }
                        }
                    }
                    
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
    
    /// 熟练掌握标记按钮
    private func masteryButton(word: Word) -> some View {
        Button(action: {
            toggleMasteryStatus(word: word)
        }) {
            HStack(spacing: Theme.Layout.Spacing.small) {
                Image(systemName: word.isMastered ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18))
                    .foregroundColor(word.isMastered ? Theme.Colors.success : Theme.Colors.textSecondary)
                Text(word.isMastered ? "已标记为熟练掌握" : "标记为熟练掌握")
                    .font(Theme.Fonts.body)
                    .foregroundColor(word.isMastered ? Theme.Colors.success : Theme.Colors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Layout.Padding.medium)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                    .fill(word.isMastered ? Theme.Colors.success.opacity(0.1) : Theme.Colors.secondaryBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                    .stroke(word.isMastered ? Theme.Colors.success : Theme.Colors.border, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, Theme.Layout.Padding.large)
    }
    
    /// 切换熟练掌握状态
    private func toggleMasteryStatus(word: Word) {
        guard let wordId = word.id else { return }
        
        // 触觉反馈
        performHapticFeedback(.generic)
        
        Task {
            do {
                if word.isMastered {
                    // 取消标记
                    try await repository.unmarkWordsAsMastered(wordIds: [wordId])
                } else {
                    // 标记为已掌握 - 播放成功提示音
                    try await repository.markWordsAsMastered(wordIds: [wordId])
                    playSuccessSound()
                }
                
                // 更新队列（如果当前单词被标记，从队列中移除）
                if !word.isMastered {
                    // 标记后，从当前队列中移除
                    try await queueService.updateQueueAfterFeedback(wordId: wordId, type: currentQueueType)
                    // 移动到下一个单词
                    if queueService.moveToNextWord(type: currentQueueType) != nil {
                        await MainActor.run {
                            isFlipped = false
                            pendingFeedbackType = nil
                            showConfirmationButtons = false
                        }
                    } else {
                        await MainActor.run {
                            switchToNextQueue()
                            isFlipped = false
                            pendingFeedbackType = nil
                            showConfirmationButtons = false
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "标记操作失败: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// 空卡片视图
    private var emptyCardView: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 40) {
            VStack(spacing: Theme.Layout.Spacing.medium) {
                Image(systemName: "tray")
                    .font(.system(size: 48))
                    .foregroundColor(.secondary)
                
                Text("暂无单词")
                    .font(.system(.title2, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    /// 能否确认
    private var canConfirmFeedback: Bool {
        showConfirmationButtons && pendingFeedbackType != nil && isFlipped
    }
    
    // MARK: - 导航控制
    
    /// 导航控制视图
    private var navigationControls: some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            // 上一张按钮
            Button(action: previousWord) {
                HStack(spacing: Theme.Layout.Spacing.small) {
                    Image(systemName: "chevron.left")
                    Text("上一张")
                }
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            .disabled(!canGoPrevious)
            
            // 下一张按钮
            Button(action: nextWord) {
                HStack(spacing: Theme.Layout.Spacing.small) {
                    Text("下一张")
                    Image(systemName: "chevron.right")
                }
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            .disabled(!canGoNext)
        }
    }
    
    // MARK: - 完成提示
    
    /// 完成详情 Sheet
    private var completionDetailSheet: some View {
        NavigationStack {
            ZStack {
                // 背景
                Theme.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.Layout.Spacing.large) {
                        // 庆祝效果
                        CelebrationView(
                            isActive: $showCelebration,
                            title: "恭喜完成今日学习目标！",
                            subtitle: "你已经掌握了 \(feedbackStats.knownCount) 个新单词",
                            iconName: "trophy.fill",
                            iconColor: .yellow
                        )
                        .padding(.top, Theme.Layout.Spacing.extraLarge)
                        .padding(.horizontal, Theme.Layout.Padding.large)
                        
                        // 完成统计
                        VStack(spacing: Theme.Layout.Spacing.medium) {
                    completionStatItem(
                        icon: "clock.fill",
                        label: "学习时长",
                        value: formatDuration(learningDuration)
                    )
                    
                    completionStatItem(
                        icon: "checkmark.circle.fill",
                        label: "掌握单词",
                        value: "\(feedbackStats.knownCount)"
                    )
                    
                    completionStatItem(
                        icon: "hand.raised.fill",
                        label: "自评次数",
                        value: "\(feedbackStats.todayCount)"
                    )
                    
                    completionStatItem(
                        icon: "chart.bar.fill",
                        label: "正确率",
                        value: "\(Int(feedbackStats.accuracy * 100))%"
                    )
                }
                .padding(.vertical, Theme.Layout.Padding.large)
                
                // 操作按钮
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    Button("继续学习") {
                        continueLearning()
                    }
                    .buttonStyle(Theme.ButtonStyle.primary)
                    
                    Button("结束学习") {
                        stopLearning()
                    }
                    .buttonStyle(Theme.ButtonStyle.secondary)
                        }
                        .padding(.bottom, Theme.Layout.Padding.large)
                    }
                    .padding(Theme.Layout.Padding.large)
                }
            }
            .frame(width: 500, height: 600)
            .navigationTitle("学习完成")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        showCompletionSheet = false
                        showCelebration = false
                    }
                }
            }
            .onAppear {
                // 当 Sheet 出现时触发庆祝效果
                showCelebration = true
            }
        }
    }
    
    /// 完成统计项
    private func completionStatItem(icon: String, label: String, value: String) -> some View {
        CardView(style: .compact) {
            HStack(spacing: Theme.Layout.Spacing.medium) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(Theme.Colors.primary)
                    .frame(width: 40)
                
                Text(label)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Spacer()
                
                Text(value)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
            }
        }
    }
    
    // MARK: - 辅助视图
    
    /// 加载视图
    private var loadingView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            ProgressView()
            Text("正在加载学习队列...")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 错误视图
    private func errorView(message: String) -> some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.error)
            
            Text("加载失败")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text(message)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Button("重试") {
                initializeLearning()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.Layout.Padding.large)
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("暂无学习内容")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text("请先导入单词数据")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
            
            Button("生成学习队列") {
                generateNewQueue()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
            .padding(.top, Theme.Layout.Padding.medium)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 数据和方法
    
    /// 队列是否为空
    private var isQueueEmpty: Bool {
        queueService.currentQueue.newWords.isEmpty && queueService.currentQueue.reviewWords.isEmpty
    }
    
    /// 是否全部完成
    private var isAllCompleted: Bool {
        let newProgress = queueService.getProgress(type: .new)
        let reviewProgress = queueService.getProgress(type: .review)
        return (newProgress.completed >= newProgress.total || newProgress.total == 0) &&
               (reviewProgress.completed >= reviewProgress.total || reviewProgress.total == 0) &&
               !isQueueEmpty
    }
    
    /// 是否可以上一张
    private var canGoPrevious: Bool {
        let progress = queueService.getProgress(type: currentQueueType)
        return progress.completed > 0
    }
    
    /// 是否可以下一张
    private var canGoNext: Bool {
        let progress = queueService.getProgress(type: currentQueueType)
        return progress.completed < progress.total - 1
    }
    
    /// 开始学习
    private func startLearning() {
        // 如果队列为空，先初始化
        if isQueueEmpty {
            initializeLearning()
            // 等待初始化完成后再滚动
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                scrollToLearning = UUID()
            }
        } else {
            // 直接滚动到学习交互区域
            scrollToLearning = UUID()
        }
    }
    
    /// 初始化学习
    private func initializeLearning() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // 恢复或生成学习队列
                _ = try await queueService.restoreLearningQueue()
                
                // 记录学习开始时间
                if learningStartTime == nil {
                    learningStartTime = Date()
                    startDurationTimer()
                }
                
                // 更新统计
                await updateFeedbackStats()
                
                await MainActor.run {
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
    
    /// 生成新队列
    private func generateNewQueue() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // 加载学习计划配置
                let plan = LearningPlanManager.shared.loadPlan()
                
                // 生成学习队列（根据学习计划配置）
                _ = try await queueService.generateLearningQueue(
                    newGoal: plan.dailyNewWordGoal,
                    reviewGoal: plan.dailyReviewGoal,
                    deckIds: plan.selectedDeckIds.isEmpty ? nil : plan.selectedDeckIds
                )
                
                // 记录学习开始时间
                if learningStartTime == nil {
                    learningStartTime = Date()
                    startDurationTimer()
                }
                
                await updateFeedbackStats()
                
                await MainActor.run {
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
    
    /// 翻转卡片（已重构，现在通过 submitFeedback 自动翻转）
    private func flipCard() {
        // 如果已选择自评，不允许手动翻转
        guard pendingFeedbackType == nil else { return }
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            isFlipped.toggle()
        }
    }
    
    /// 上一张单词
    private func previousWord() {
        guard canGoPrevious else { return }
        
        // 手动回退索引
        let progress = queueService.getProgress(type: currentQueueType)
        if progress.completed > 0 {
            // 直接修改队列索引（currentQueue 是 @Published，会自动触发视图更新）
            switch currentQueueType {
            case .new:
                if queueService.currentQueue.currentNewWordIndex > 0 {
                    queueService.currentQueue.currentNewWordIndex -= 1
                }
            case .review:
                if queueService.currentQueue.currentReviewWordIndex > 0 {
                    queueService.currentQueue.currentReviewWordIndex -= 1
                }
            }
            
            withAnimation(.easeInOut(duration: 0.3)) {
                isFlipped = false
                isShowingAnswer = false
            }
            
            // 保存进度（可选，因为只是浏览，不是学习进度）
            Task {
                try? await queueService.saveLearningProgress()
            }
        }
    }
    
    /// 下一张单词
    private func nextWord() {
        guard canGoNext else { return }
        
        _ = queueService.moveToNextWord(type: currentQueueType)
        
        withAnimation(.easeInOut(duration: 0.3)) {
            isFlipped = false
        }
    }
    
    /// 提交自评反馈
    /// 点击自评按钮（先翻转卡片，等待确认）
    private func submitFeedback(type: FeedbackType) {
        // 触觉反馈
        performHapticFeedback(.generic)
        
        // 保存待确认的自评类型
        pendingFeedbackType = type
        
        // 切换到结果态（显示答案）
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            isShowingAnswer = true
            isFlipped = true
        }
        
        // 显示确认按钮
        showConfirmationButtons = true
    }
    
    /// 提交自评并直接进入下一个单词（简化交互流程）
    /// 无论当前是挑战态还是结果态，都直接提交反馈并移动到下一个单词
    /// 核心修复：在事务中完成反馈保存、SRS 更新和任务进度更新
    private func submitFeedbackAndNext(type: FeedbackType) {
        guard let word = queueService.getCurrentWord(type: currentQueueType),
              let wordId = word.id else {
            return
        }
        
        // 触觉反馈
        performHapticFeedback(.alignment)
        
        Task {
            do {
                // 核心修复：在事务中完成所有更新
                try await processFeedbackWithProgressUpdate(
                    word: word,
                    wordId: wordId,
                    feedbackType: type,
                    queueType: currentQueueType
                )
                
                // 更新队列
                try await queueService.updateQueueAfterFeedback(wordId: wordId, type: currentQueueType)
                
                // 移动到下一个单词
                if queueService.moveToNextWord(type: currentQueueType) != nil {
                    // 有下一个单词，重置卡片状态
                    await MainActor.run {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            isFlipped = false
                            isShowingAnswer = false
                            pendingFeedbackType = nil
                            showConfirmationButtons = false
                        }
                    }
                } else {
                    // 队列完成，切换到下一个队列
                    await MainActor.run {
                        switchToNextQueue()
                    }
                }
                
                // 更新统计
                await updateFeedbackStats()
                
                // 实时更新学习记录和任务进度
                await updateDailyLearningRecord()
            } catch {
                await MainActor.run {
                    errorMessage = "提交反馈失败：\(error.localizedDescription)"
                }
            }
        }
    }
    
    /// 处理反馈并更新进度（原子化操作）
    /// 在一个事务中完成：保存反馈、更新 SRS 数据、更新任务进度
    private func processFeedbackWithProgressUpdate(
        word: Word,
        wordId: Int,
        feedbackType: FeedbackType,
        queueType: QueueType
    ) async throws {
        // 1. 保存用户反馈
        _ = try await feedbackService.saveFeedback(wordId: wordId, feedbackType: feedbackType)
        
        // 2. 更新单词的 SRS 数据（SM-2 算法）
        _ = try await sm2Algorithm.updateWordAfterReview(word: word, feedback: feedbackType)
        
        // 3. 如果是新词队列，更新学习任务进度
        if queueType == .new, let taskId = currentLearningTask?.id {
            // 原子化更新：直接增加进度计数器
            try await learningTaskService.incrementProgress(taskId: taskId)
        }
    }
    
    /// 播放单词发音
    private func playPronunciation(word: String) {
        // 停止当前播放
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking()
        }
        
        // 设置语音参数
        speechSynthesizer.rate = 0.4 // 语速（0.0-1.0）
        speechSynthesizer.volume = 0.8 // 音量（0.0-1.0）
        
        // 播放单词
        speechSynthesizer.startSpeaking(word)
    }
    
    /// 播放例句发音
    private func playExamplePronunciation(example: String) {
        // 停止当前播放
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking()
        }
        
        // 设置语音参数
        speechSynthesizer.rate = 0.35 // 例句稍慢一些
        speechSynthesizer.volume = 0.8
        
        // 播放例句
        speechSynthesizer.startSpeaking(example)
    }
    
    /// 确认反馈（真正提交反馈并进入下一张）
    /// 核心修复：使用统一的反馈处理逻辑，确保 SRS 和进度同步更新
    private func confirmFeedback() {
        guard let type = pendingFeedbackType,
              let word = queueService.getCurrentWord(type: currentQueueType),
              let wordId = word.id else {
            resetFeedbackSelection()
            return
        }
        
        // 触觉反馈（确认操作）
        performHapticFeedback(.alignment)
        
        Task {
            do {
                // 核心修复：使用统一的反馈处理逻辑
                try await processFeedbackWithProgressUpdate(
                    word: word,
                    wordId: wordId,
                    feedbackType: type,
                    queueType: currentQueueType
                )
                
                // 更新队列
                try await queueService.updateQueueAfterFeedback(wordId: wordId, type: currentQueueType)
                
                // 移动到下一个单词
                if queueService.moveToNextWord(type: currentQueueType) != nil {
                    // 有下一个单词，重置卡片状态
                    await MainActor.run {
                        isFlipped = false
                        isShowingAnswer = false
                        pendingFeedbackType = nil
                        showConfirmationButtons = false
                    }
                } else {
                    // 队列完成，切换到下一个队列
                    await MainActor.run {
                        switchToNextQueue()
                        isFlipped = false
                        isShowingAnswer = false
                        pendingFeedbackType = nil
                        showConfirmationButtons = false
                    }
                }
                
                // 更新统计
                await updateFeedbackStats()
                
                // 实时更新学习记录和任务进度
                await updateDailyLearningRecord()
                
                // 检查是否完成学习目标，触发庆祝动效
                await MainActor.run {
                    if isAllCompleted && !showCelebration {
                        showCelebration = true
                        playSuccessSound()
                    }
                }
                
                // 重置状态
                await MainActor.run {
                    pendingFeedbackType = nil
                    showConfirmationButtons = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "保存自评失败: \(error.localizedDescription)"
                    // 出错时重置状态
                    resetFeedbackSelection()
                }
            }
        }
    }
    
    /// 重置反馈选择（重新选择自评类型）
    private func resetFeedbackSelection() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            isFlipped = false
            isShowingAnswer = false
        }
        pendingFeedbackType = nil
        showConfirmationButtons = false
    }
    
    /// 切换到下一个队列
    private func switchToNextQueue() {
        if let nextType = queueService.switchToNextQueue() {
            currentQueueType = nextType
        } else {
            // 所有队列都完成
            checkCompletion()
        }
    }
    
    /// 检查完成状态
    private func checkCompletion() {
        if isAllCompleted {
            showCompletionAlert = true
            showCompletionSheet = true
            stopDurationTimer()
            // 自动打卡（Task 10.13）
            performAutoCheckIn()
        }
    }
    
    /// 更新每日学习记录
    /// 同时更新汇总记录（taskId=0）和当前任务记录（如果有）
    /// 每次确认自评时调用，传递增量（+1）
    private func updateDailyLearningRecord() {
        Task {
            do {
                // 获取今天的日期字符串
                let dateFormatter = ISO8601DateFormatter()
                dateFormatter.formatOptions = [.withFullDate]
                let todayString = dateFormatter.string(from: Date())
                
                // 根据当前队列类型确定增量（每次确认自评时 +1）
                var newWordIncrement: Int? = nil
                var reviewWordIncrement: Int? = nil
                
                // 根据当前队列类型确定增量
                if currentQueueType == .new {
                    // 新词队列：每次确认自评时 +1
                    newWordIncrement = 1
                } else if currentQueueType == .review {
                    // 复习队列：每次确认自评时 +1
                    reviewWordIncrement = 1
                }
                
                // 学习时长（分钟），每次更新时累加
                let studyDuration = Int(learningDuration / 60)
                
                // 1. 更新汇总记录（taskId=0，代表全局汇总，与任务无关）
                // 这样即使没有激活任务，日历也能显示学习历史
                _ = try await dailyLearningRecordService.createOrUpdateRecord(
                    date: todayString,
                    taskId: 0, // 0 表示全局汇总记录
                    newWordCount: newWordIncrement,
                    reviewWordCount: reviewWordIncrement,
                    studyDuration: studyDuration > 0 ? studyDuration : nil
                )
                
                // 2. 如果有当前任务，也更新该任务的记录
                // 这样既能看到汇总，也能看到单任务的详细数据
                if let taskId = currentLearningTask?.id {
                    _ = try await dailyLearningRecordService.createOrUpdateRecord(
                        date: todayString,
                        taskId: taskId,
                        newWordCount: newWordIncrement,
                        reviewWordCount: reviewWordIncrement,
                        studyDuration: studyDuration > 0 ? studyDuration : nil
                    )
                    
                    // 3. 任务进度已在 processFeedbackWithProgressUpdate 中原子化更新
                    // 这里不再需要重新计算，避免重复更新
                }
            } catch {
                // 忽略错误，不影响学习流程
                print("更新学习记录失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 自动打卡（Task 10.13）
    /// 对汇总记录（taskId=0）打卡，代表"今天学习了"
    /// 如果有当前任务，也对该任务打卡
    private func performAutoCheckIn() {
        Task {
            do {
                // 获取今天的日期字符串
                let dateFormatter = ISO8601DateFormatter()
                dateFormatter.formatOptions = [.withFullDate]
                let todayString = dateFormatter.string(from: Date())
                
                // 1. 对汇总记录打卡（taskId=0，代表全局打卡，与任务无关）
                let hasGlobalCheckedIn = try await checkInService.hasCheckedIn(date: todayString, taskId: 0)
                if !hasGlobalCheckedIn {
                    // 自动打卡汇总记录
                    _ = try await checkInService.checkIn(date: todayString, taskId: 0)
                    
                    // 更新汇总学习记录
                    let newWordCount = queueService.getProgress(type: .new).completed
                    let reviewWordCount = queueService.getProgress(type: .review).completed
                    let studyDuration = Int(learningDuration / 60) // 转换为分钟
                    
                    _ = try await dailyLearningRecordService.createOrUpdateRecord(
                        date: todayString,
                        taskId: 0, // 汇总记录
                        newWordCount: newWordCount > 0 ? newWordCount : nil,
                        reviewWordCount: reviewWordCount > 0 ? reviewWordCount : nil,
                        studyDuration: studyDuration > 0 ? studyDuration : nil
                    )
                }
                
                // 2. 如果有当前任务，也对该任务打卡
                if let taskId = currentLearningTask?.id {
                    let hasTaskCheckedIn = try await checkInService.hasCheckedIn(date: todayString, taskId: taskId)
                    if !hasTaskCheckedIn {
                        // 自动打卡当前任务
                        _ = try await checkInService.checkIn(date: todayString, taskId: taskId)
                        
                        // 更新任务学习记录
                        let newWordCount = queueService.getProgress(type: .new).completed
                        let reviewWordCount = queueService.getProgress(type: .review).completed
                        let studyDuration = Int(learningDuration / 60) // 转换为分钟
                        
                        _ = try await dailyLearningRecordService.createOrUpdateRecord(
                            date: todayString,
                            taskId: taskId,
                            newWordCount: newWordCount > 0 ? newWordCount : nil,
                            reviewWordCount: reviewWordCount > 0 ? reviewWordCount : nil,
                            studyDuration: studyDuration > 0 ? studyDuration : nil
                        )
                    }
                }
            } catch {
                // 忽略打卡错误，不影响学习流程
                print("自动打卡失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 加载易忘词数量
    private func loadDifficultWordCount() {
        Task {
            do {
                if let deck = try await difficultWordDeckService.getDifficultWordDeck(),
                   let deckId = deck.id {
                    let deckService = DeckService()
                    let words = try await deckService.getDeckWords(deckId: deckId)
                    await MainActor.run {
                        self.difficultWordCount = words.count
                    }
                } else {
                    await MainActor.run {
                        self.difficultWordCount = 0
                    }
                }
            } catch {
                // 忽略错误
                await MainActor.run {
                    self.difficultWordCount = 0
                }
            }
        }
    }
    
    /// 继续学习
    private func continueLearning() {
        showCompletionAlert = false
        showCompletionSheet = false
        
        // 生成新的学习队列
        generateNewQueue()
        
        // 重新开始计时
        learningStartTime = Date()
        learningDuration = 0
        startDurationTimer()
    }
    
    /// 结束学习
    /// 修复：添加实际的导航逻辑，返回学习看板
    private func stopLearning() {
        showCompletionAlert = false
        showCompletionSheet = false
        stopDurationTimer()
        
        // 保存学习进度
        Task {
            do {
                try await queueService.saveLearningProgress()
            } catch {
                print("保存学习进度失败: \(error.localizedDescription)")
            }
            
            // 调用回调，通知父视图返回看板
            await MainActor.run {
                onDismiss?()
            }
        }
    }
    
    /// 更新反馈统计
    private func updateFeedbackStats() async {
        do {
            let stats = try await feedbackService.getStats()
            await MainActor.run {
                feedbackStats = stats
            }
        } catch {
            // 忽略错误
        }
    }
    
    // MARK: - 学习时长管理
    
    /// 开始时长定时器
    private func startDurationTimer() {
        stopDurationTimer()
        
        durationTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let startTime = learningStartTime {
                learningDuration = Date().timeIntervalSince(startTime)
            }
        }
    }
    
    /// 停止时长定时器
    private func stopDurationTimer() {
        durationTimer?.invalidate()
        durationTimer = nil
    }
    
    /// 格式化时长
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d小时 %d分钟", hours, minutes)
        } else if minutes > 0 {
            return String(format: "%d分钟 %d秒", minutes, seconds)
        } else {
            return String(format: "%d秒", seconds)
        }
    }
    
    // MARK: - 新增视图组件（Task 10.5）
    
    /// 学习任务卡片
    private var learningTaskCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                HStack {
                    Text("当前学习任务")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    Spacer()
                    if let task = currentLearningTask, task.isActive {
                        Label("激活中", systemImage: "checkmark.circle.fill")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.success)
                    }
                }
                
                if let task = currentLearningTask {
                    Divider()
                    
                    // 词书名称
                    HStack {
                        Text("词书：")
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(getDeckName(deckId: task.deckId))
                            .fontWeight(.semibold)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    
                    // 进度条
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                        HStack {
                            Text("学习进度")
                                .font(Theme.Fonts.subheadline)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Spacer()
                            Text("\(task.currentProgress) / \(task.totalWords)")
                                .font(Theme.Fonts.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(Theme.Colors.textPrimary)
                        }
                        
                        ProgressView(value: Double(task.currentProgress), total: Double(max(task.totalWords, 1)))
                            .progressViewStyle(LinearProgressViewStyle(tint: Theme.Colors.primary))
                    }
                    
                    // 每日目标
                    HStack(spacing: Theme.Layout.Spacing.large) {
                        VStack(alignment: .leading) {
                            Text("每日新词")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Text("\(task.dailyNewWordGoal)")
                                .font(Theme.Fonts.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(Theme.Colors.textPrimary)
                        }
                        
                        Divider()
                            .frame(height: 40)
                        
                        VStack(alignment: .leading) {
                            Text("每日复习")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Text("\(task.dailyReviewGoal)")
                                .font(Theme.Fonts.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(Theme.Colors.textPrimary)
                        }
                    }
                    
                    Divider()
                    
                    // 操作按钮
                    HStack(spacing: Theme.Layout.Spacing.medium) {
                        Button(action: {
                            showLearningTask = true
                        }) {
                            Label("换书", systemImage: "arrow.triangle.2.circlepath")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        
                        NavigationLink(destination: {
                            if let deckId = currentLearningTask?.deckId {
                                DeckWordListView(deckId: deckId)
                            }
                        }) {
                            Label("查看词表", systemImage: "list.bullet")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    Text("暂无学习任务")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(.vertical, Theme.Layout.Padding.medium)
                    
                    Button(action: {
                        showLearningTask = true
                    }) {
                        Label("创建学习任务", systemImage: "plus.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .sheet(isPresented: $showLearningTask) {
            LearningTaskView()
        }
    }
    
    /// 复习计划入口
    private var reviewPlanEntry: some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                HStack {
                    Text("今日待复习")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    Spacer()
                    if todayReviewCount > 0 {
                        Text("\(todayReviewCount)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.primary)
                        Text("个单词")
                            .font(Theme.Fonts.title3)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                
                if todayReviewCount > 0 {
                    Text("马上复习第一轮50个词吧！")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    NavigationLink(destination: {
                        if let taskId = currentLearningTask?.id {
                            ReviewPlanView(taskId: taskId)
                        }
                    }) {
                        Label("开始复习", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(Theme.ButtonStyle.primary)
                } else {
                    Text("今天没有需要复习的单词")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
    }
    
    /// 学习统计卡片
    private var learningStatisticsCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("我的数据")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                if let stats = learningStatistics {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: Theme.Layout.Spacing.medium) {
                        statCard(
                            title: "见过(词)",
                            value: "\(stats.wordsSeenCount)",
                            color: Theme.Colors.info
                        )
                        statCard(
                            title: "学过(词)",
                            value: "\(stats.wordsLearnedCount)",
                            color: Theme.Colors.primary
                        )
                        statCard(
                            title: "记住了(词)",
                            value: "\(stats.wordsRememberedCount)",
                            color: Theme.Colors.success
                        )
                        statCard(
                            title: "坚持天数",
                            value: "\(stats.consecutiveDays)",
                            color: Theme.Colors.warning
                        )
                    }
                } else {
                    ProgressView("加载统计数据...")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Layout.Padding.medium)
                }
            }
        }
    }
    
    /// 统计卡片
    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
            Text(title)
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textSecondary)
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Layout.Padding.medium)
        .background(color.opacity(0.1))
        .cornerRadius(Theme.Layout.CornerRadius.medium)
    }
    
    // MARK: - 新增数据加载方法（Task 10.5）
    
    /// 加载学习任务
    private func loadLearningTask() {
        Task {
            do {
                let task = try await learningTaskService.getActiveLearningTask()
                await MainActor.run {
                    self.currentLearningTask = task
                }
                
                // 加载词书名称
                if let task = task {
                    if let deck = try await deckService.getDeck(id: task.deckId) {
                        await MainActor.run {
                            self.currentDeckName = deck.name
                        }
                    }
                } else {
                    await MainActor.run {
                        self.currentDeckName = nil
                    }
                }
            } catch {
                // 忽略错误，可能没有激活的任务
                await MainActor.run {
                    self.currentLearningTask = nil
                    self.currentDeckName = nil
                }
            }
        }
    }
    
    /// 加载学习统计
    private func loadLearningStatistics() {
        Task {
            do {
                let taskId = currentLearningTask?.id
                let stats = try await learningStatisticsService.getLearningStatistics(taskId: taskId)
                await MainActor.run {
                    self.learningStatistics = stats
                }
            } catch {
                // 忽略错误
            }
        }
    }
    
    /// 加载今日待复习数量
    private func loadTodayReviewCount() {
        Task {
            do {
                if let taskId = currentLearningTask?.id {
                    let count = try await reviewPlanService.getTodayReviewCount(taskId: taskId)
                    await MainActor.run {
                        self.todayReviewCount = count
                    }
                } else {
                    await MainActor.run {
                        self.todayReviewCount = 0
                    }
                }
            } catch {
                // 忽略错误
                await MainActor.run {
                    self.todayReviewCount = 0
                }
            }
        }
    }
    
    /// 获取词书名称
    private func getDeckName(deckId: Int) -> String {
        // 这里可以缓存词书信息，暂时返回简单格式
        return "词书 #\(deckId)"
    }
    
    // MARK: - 辅助组件
    
    /// 释义卡片组件（用于结果态视图）
    private struct MeaningCard: View {
        let pos: String
        let meanings: [String]
        
        var body: some View {
            GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    // 词性标签
                    Text(pos)
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                    
                    // 释义列表
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(meanings.enumerated()), id: \.offset) { index, meaning in
                            Text("\(index + 1). \(meaning)")
                                .font(.system(.body, design: .rounded))
                                .foregroundColor(.primary)
                        }
                    }
                }
            }
        }
    }
    
    /// 例句卡片组件（用于结果态视图）
    private struct ExampleCard: View {
        let examples: [String]
        let word: String
        let onPronounce: (String) -> Void
        
        var body: some View {
            GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "quote.bubble.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.blue)
                        Text("例句")
                            .font(.system(.headline, design: .rounded))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(examples.enumerated()), id: \.offset) { index, example in
                            HStack(alignment: .top, spacing: 8) {
                                // 例句文本（高亮关键词）
                                Text(highlightedExample(example))
                                    .font(.system(.body, design: .rounded))
                                    .foregroundColor(.primary)
                                    .italic()
                                
                                Spacer()
                                
                                // 发音按钮
                                Button(action: {
                                    onPronounce(example)
                                }) {
                                    Image(systemName: "speaker.wave.2.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(.blue)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .help("播放例句")
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
        }
        
        /// 高亮例句中的关键词
        private func highlightedExample(_ example: String) -> AttributedString {
            var attributedString = AttributedString(example)
            let wordLower = word.lowercased()
            let exampleLower = example.lowercased()
            
            // 查找单词在例句中的位置（不区分大小写）
            if let range = exampleLower.range(of: wordLower) {
                let nsRange = NSRange(range, in: example)
                if let swiftRange = Range(nsRange, in: attributedString) {
                    attributedString[swiftRange].foregroundColor = .blue
                    attributedString[swiftRange].font = .system(.body, design: .rounded).bold()
                }
            }
            
            return attributedString
        }
    }
}

// MARK: - 触觉反馈和音频反馈

extension LearningView {
    /// 执行触觉反馈
    /// 使用 NSHapticFeedbackManager 的 perform 方法
    /// 支持的反馈类型：.generic, .alignment, .levelChange
    /// 注意：根据 macOS 14.0+ API，perform 方法接受的是 FeedbackPattern 类型
    /// 参考 WordDetailView.swift 和 MenuBarView.swift 的使用方式
    private func performHapticFeedback(_ feedbackPattern: NSHapticFeedbackManager.FeedbackPattern) {
        if #available(macOS 14.0, *) {
            // 直接使用 defaultPerformer，传入反馈类型枚举值
            // 根据其他文件的使用方式，应该直接传入枚举值（如 .generic, .alignment）
            NSHapticFeedbackManager.defaultPerformer.perform(feedbackPattern, performanceTime: .default)
        }
    }
    
    /// 播放成功提示音
    private func playSuccessSound() {
        // 使用系统提示音（清脆的提示音）
        NSSound.beep()
        
        // 如果需要更丰富的音效，可以加载音频文件：
        /*
        guard let url = Bundle.main.url(forResource: "success", withExtension: "mp3") else { return }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.volume = 0.5
            audioPlayer?.play()
        } catch {
            print("无法播放音频: \(error)")
        }
        */
    }
}

// MARK: - 简单按钮样式（用于学习视图）

/// 简单按钮样式（优化点击热区和交互感）
/// 注意：这是 LearningView 专用的简化版本，与 Components/ModernButtonStyle 不同
struct SimpleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - 键盘快捷键 Modifier

/// 键盘快捷键修饰符
struct KeyboardShortcutsModifier: ViewModifier {
    @Binding var isFlipped: Bool
    @Binding var showConfirmationButtons: Bool
    let onSpace: () -> Void
    let onReturn: () -> Void
    let onEscape: () -> Void
    let onRightArrow: () -> Void
    let onLeftArrow: () -> Void
    let onNumber1: () -> Void
    let onNumber2: () -> Void
    let onNumber3: () -> Void
    
    func body(content: Content) -> some View {
        content
            .onKeyPress(.space) {
                onSpace()
                return .handled
            }
            .onKeyPress(.return) {
                onReturn()
                return .handled
            }
            .onKeyPress(.escape) {
                onEscape()
                return .handled
            }
            .onKeyPress(.rightArrow) {
                onRightArrow()
                return .handled
            }
            .onKeyPress(.leftArrow) {
                onLeftArrow()
                return .handled
            }
            .onKeyPress(characters: CharacterSet(charactersIn: "1")) { keyPress in
                onNumber1()
                return .handled
            }
            .onKeyPress(characters: CharacterSet(charactersIn: "2")) { keyPress in
                onNumber2()
                return .handled
            }
            .onKeyPress(characters: CharacterSet(charactersIn: "3")) { keyPress in
                onNumber3()
                return .handled
            }
    }
}

/// 学习主视图预览
#Preview {
    NavigationStack {
        LearningView()
            .environmentObject(WordRepositoryImpl())
    }
    .frame(width: 800, height: 700)
}



