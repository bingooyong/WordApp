//
//  DifficultWordLearningView.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Advanced on 2024-01-15.
//  易忘词学习界面，提供易忘词强化学习功能
//

import SwiftUI

/// 易忘词学习视图
/// 从易忘词词书获取单词，优先学习易忘词，提供学习进度统计
public struct DifficultWordLearningView: View {
    /// 学习队列服务
    @StateObject private var queueService: LearningQueueService
    
    /// 易忘词词书服务
    @StateObject private var difficultWordDeckService = DifficultWordDeckService.shared
    
    /// 用户反馈服务
    @StateObject private var feedbackService = UserFeedbackService()
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 环境值：用于关闭 sheet
    @Environment(\.dismiss) private var dismiss
    
    /// 当前队列类型
    @State private var currentQueueType: QueueType = .new
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 易忘词词书
    @State private var difficultWordDeck: Deck? = nil
    
    /// 易忘词统计
    @State private var statistics: DifficultWordDeckStatistics? = nil
    
    /// 学习开始时间
    @State private var learningStartTime: Date? = nil
    
    /// 显示完成提示
    @State private var showCompletionAlert = false
    
    /// 卡片翻转状态
    @State private var isFlipped = false
    
    /// 每日易忘词学习目标
    @State private var dailyGoal: Int = 20
    
    /// 初始化方法
    public init() {
        let service = LearningQueueService()
        _queueService = StateObject(wrappedValue: service)
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            if isLoading {
                loadingView
            } else if let error = errorMessage {
                errorView(message: error)
            } else if difficultWordDeck == nil {
                emptyStateView
            } else if isQueueEmpty {
                completionView
            } else {
                // 主要内容
                ScrollView {
                    VStack(spacing: Theme.Layout.Spacing.large) {
                        // 易忘词统计
                        statisticsView
                        
                        // 学习进度
                        learningProgressView
                        
                        // 单词卡片
                        learningCardView
                        
                        // 自评按钮
                        feedbackButtonsView
                        
                        // 导航控制
                        navigationControls
                    }
                    .padding(Theme.Layout.Padding.large)
                }
            }
        }
        .background(Theme.Colors.background)
        .navigationTitle("易忘词强化学习")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("关闭") {
                    dismiss()
                }
            }
        }
        .onAppear {
            initializeLearning()
        }
        .alert("学习完成", isPresented: $showCompletionAlert) {
            Button("更新词书") {
                updateDifficultWordDeck()
            }
            Button("继续学习", role: .cancel) {}
        } message: {
            Text("恭喜！今日易忘词学习目标已完成。是否更新易忘词词书？")
        }
    }
    
    // MARK: - 视图组件
    
    /// 加载视图
    private var loadingView: some View {
        ProgressView()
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
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("暂无易忘词")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text("当前没有需要重点学习的易忘词")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
            
            Button("生成易忘词词书") {
                generateDifficultWordDeck()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 完成视图
    private var completionView: some View {
        VStack(spacing: Theme.Layout.Spacing.large) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(Theme.Colors.success)
            
            Text("今日易忘词学习完成")
                .font(Theme.Fonts.title)
                .foregroundColor(Theme.Colors.textPrimary)
            
            if let stats = statistics {
                Text("已学习 \(stats.wordCount) 个易忘词")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Button("更新易忘词词书") {
                updateDifficultWordDeck()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 统计视图
    private var statisticsView: some View {
        CardView(style: .compact) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                if let stats = statistics {
                    HStack(spacing: Theme.Layout.Spacing.large) {
                        // 易忘词数量
                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                            Text("易忘词数量")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Text("\(stats.wordCount)")
                                .font(Theme.Fonts.title3)
                                .foregroundColor(Theme.Colors.textPrimary)
                        }
                        
                        Divider()
                            .frame(height: 30)
                        
                        // 已掌握数量
                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                            Text("已掌握")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Text("\(stats.masteredCount)")
                                .font(Theme.Fonts.title3)
                                .foregroundColor(Theme.Colors.success)
                        }
                        
                        Divider()
                            .frame(height: 30)
                        
                        // 平均易忘程度
                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                            Text("平均易忘程度")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Text("\(Int(stats.averageDifficulty))")
                                .font(Theme.Fonts.title3)
                                .foregroundColor(Theme.Colors.warning)
                        }
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
    
    /// 学习进度视图
    private var learningProgressView: some View {
        CardView(style: .compact) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                HStack {
                    Text("学习进度")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    Spacer()
                    
                    Text("\(completedCount) / \(totalCount)")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                ProgressView(value: Double(completedCount), total: Double(totalCount))
                    .tint(Theme.Colors.primary)
                    .frame(height: 8)
            }
        }
    }
    
    /// 学习卡片视图
    private var learningCardView: some View {
        Group {
            if let currentWord = getCurrentWord() {
                // 使用简化的卡片视图显示单词
                CardView(style: .rounded) {
                    VStack(spacing: Theme.Layout.Spacing.medium) {
                        Text(currentWord.word)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        if let meanings = currentWord.meanings, !meanings.isEmpty {
                            Text(meanings[0])
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    .frame(height: 350)
                }
            } else {
                CardView(style: .rounded) {
                    Text("暂无单词")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .frame(height: 350)
                }
            }
        }
    }
    
    /// 自评按钮视图
    private var feedbackButtonsView: some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            feedbackButton(type: .known, label: "认识", color: Theme.Colors.success)
            feedbackButton(type: .fuzzy, label: "模糊", color: Theme.Colors.warning)
            feedbackButton(type: .unknown, label: "不认识", color: Theme.Colors.error)
        }
    }
    
    /// 自评按钮
    private func feedbackButton(type: FeedbackType, label: String, color: Color) -> some View {
        Button(action: {
            submitFeedback(type: type)
        }) {
            HStack(spacing: Theme.Layout.Spacing.small) {
                Image(systemName: type.iconName)
                    .font(.system(size: 20))
                Text(label)
                    .font(Theme.Fonts.body)
            }
            .foregroundColor(.white)
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(color)
            .cornerRadius(Theme.Layout.CornerRadius.medium)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    /// 导航控制视图
    private var navigationControls: some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            Button("跳过") {
                skipCurrentWord()
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            
            Spacer()
            
            Button("下一个") {
                nextWord()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
            .disabled(isQueueEmpty)
        }
    }
    
    // MARK: - 计算属性
    
    /// 队列是否为空
    private var isQueueEmpty: Bool {
        queueService.currentQueue.isQueueEmpty(type: currentQueueType)
    }
    
    /// 已完成数量
    private var completedCount: Int {
        let queue = queueService.currentQueue
        if currentQueueType == .new {
            return queue.currentNewWordIndex
        } else {
            return queue.currentReviewWordIndex
        }
    }
    
    /// 总数量
    private var totalCount: Int {
        let queue = queueService.currentQueue
        if currentQueueType == .new {
            return queue.newWords.count
        } else {
            return queue.reviewWords.count
        }
    }
    
    /// 获取当前单词
    private func getCurrentWord() -> Word? {
        return queueService.getCurrentWord(type: currentQueueType)
    }
    
    // MARK: - 方法
    
    /// 初始化学习
    private func initializeLearning() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // 获取易忘词词书
                let deck = try await difficultWordDeckService.getDifficultWordDeck()
                
                if let deck = deck, let deckId = deck.id {
                    await MainActor.run {
                        self.difficultWordDeck = deck
                    }
                    
                    // 生成学习队列
                    let queue = try await queueService.generateLearningQueue(
                        newGoal: dailyGoal,
                        reviewGoal: 0, // 易忘词学习只关注新词
                        deckIds: [deckId]
                    )
                    
                    // 加载统计信息
                    let stats = try await difficultWordDeckService.getDifficultWordDeckStatistics()
                    
                    await MainActor.run {
                        self.isLoading = false
                        self.learningStartTime = Date()
                        self.statistics = stats
                    }
                } else {
                    await MainActor.run {
                        self.isLoading = false
                        self.difficultWordDeck = nil
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 生成易忘词词书
    private func generateDifficultWordDeck() {
        isLoading = true
        
        Task {
            do {
                let deck = try await difficultWordDeckService.generateDifficultWordDeck()
                
                await MainActor.run {
                    self.difficultWordDeck = deck
                    self.isLoading = false
                }
                
                // 重新初始化学习
                initializeLearning()
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 提交自评反馈
    private func submitFeedback(type: FeedbackType) {
        guard let word = getCurrentWord(), let wordId = word.id else { return }
        
        Task {
            do {
                // 保存反馈
                _ = try await feedbackService.saveFeedback(wordId: wordId, feedbackType: type)
                
                // 更新队列
                try await queueService.updateQueueAfterFeedback(wordId: wordId, type: currentQueueType)
                
                // 检查是否完成
                await MainActor.run {
                    if isQueueEmpty {
                        showCompletionAlert = true
                    }
                    
                    // 更新统计
                    loadStatistics()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "保存反馈失败: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// 跳过当前单词
    private func skipCurrentWord() {
        guard let word = getCurrentWord(), let wordId = word.id else { return }
        
        Task {
            do {
                try await queueService.updateQueueAfterFeedback(wordId: wordId, type: currentQueueType)
            } catch {
                await MainActor.run {
                    errorMessage = "跳过失败: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// 下一个单词
    private func nextWord() {
        _ = queueService.getNextWord(type: currentQueueType)
    }
    
    /// 加载统计信息
    private func loadStatistics() {
        Task {
            do {
                let stats = try await difficultWordDeckService.getDifficultWordDeckStatistics()
                await MainActor.run {
                    self.statistics = stats
                }
            } catch {
                // 忽略错误
            }
        }
    }
    
    /// 更新易忘词词书
    private func updateDifficultWordDeck() {
        isLoading = true
        
        Task {
            do {
                _ = try await difficultWordDeckService.updateDifficultWordDeck()
                
                // 重新加载统计信息
                let stats = try await difficultWordDeckService.getDifficultWordDeckStatistics()
                
                await MainActor.run {
                    self.isLoading = false
                    self.statistics = stats
                }
                
                // 重新初始化学习
                initializeLearning()
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}

