//
//  ReviewRoundView.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  复习轮次视图，显示当前轮次的复习进度和单词卡片
//

import SwiftUI

public struct ReviewRoundView: View {
    @StateObject private var reviewRoundService = ReviewRoundService()
    @StateObject private var reviewScheduler = ReviewScheduler.shared
    @StateObject private var wordLearningRecordService = WordLearningRecordService()
    
    let roundId: Int
    let taskId: Int
    
    @State private var reviewRound: ReviewRound?
    @State private var words: [Word] = []
    @State private var currentWordIndex: Int = 0
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showCompletionAlert = false
    
    @Environment(\.dismiss) var dismiss
    
    public init(roundId: Int, taskId: Int) {
        self.roundId = roundId
        self.taskId = taskId
    }
    
    public var body: some View {
        VStack(spacing: Theme.Layout.Spacing.large) {
            if isLoading {
                ProgressView("加载复习轮次中...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage {
                Text("错误: \(error)")
                    .foregroundColor(Theme.Colors.error)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let round = reviewRound, !words.isEmpty {
                // 轮次信息
                roundInfoCard(round: round)
                
                // 单词卡片
                if currentWordIndex < words.count {
                    WordCardView(initialIndex: currentWordIndex)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
                // 自评按钮
                feedbackButtons()
                
                // 导航按钮
                navigationButtons()
            }
        }
        .padding()
        .navigationTitle("第 \(reviewRound?.roundNumber ?? 0) 轮复习")
        .onAppear {
            loadReviewRound()
        }
        .alert("完成本轮复习", isPresented: $showCompletionAlert) {
            Button("确定") {
                completeRound()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("恭喜完成本轮复习！")
        }
    }
    
    // MARK: - 轮次信息卡片
    
    private func roundInfoCard(round: ReviewRound) -> some View {
        CardView {
            VStack(spacing: Theme.Layout.Spacing.small) {
                HStack {
                    Text("第 \(round.roundNumber) 轮")
                        .font(Theme.Fonts.title3)
                        .fontWeight(.semibold)
                    Spacer()
                    Text("\(round.completedCount) / \(round.targetCount)")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                ProgressView(value: Double(round.completedCount), total: Double(round.targetCount)) {
                    Text("进度")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .progressViewStyle(.linear)
            }
        }
    }
    
    // MARK: - 自评按钮
    
    private func feedbackButtons() -> some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            Button("不认识") {
                submitFeedback(.unknown)
            }
            .buttonStyle(Theme.ButtonStyle.destructive)
            
            Button("模糊") {
                submitFeedback(.fuzzy)
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            
            Button("认识") {
                submitFeedback(.known)
            }
            .buttonStyle(Theme.ButtonStyle.primary)
        }
    }
    
    // MARK: - 导航按钮
    
    private func navigationButtons() -> some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            Button("上一张") {
                if currentWordIndex > 0 {
                    currentWordIndex -= 1
                }
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            .disabled(currentWordIndex == 0)
            
            Spacer()
            
            Button("下一张") {
                if currentWordIndex < words.count - 1 {
                    currentWordIndex += 1
                }
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            .disabled(currentWordIndex >= words.count - 1)
        }
    }
    
    // MARK: - 辅助方法
    
    private func loadReviewRound() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let round = try await reviewRoundService.getReviewRound(id: roundId)
                await MainActor.run {
                    self.reviewRound = round
                }
                
                // 加载单词
                if let round = round {
                    var loadedWords: [Word] = []
                    let wordRepository = WordRepositoryImpl()
                    
                    for wordId in round.wordIds {
                        if let word = try wordRepository.getWord(id: Int64(wordId)) {
                            loadedWords.append(word)
                        }
                    }
                    
                    await MainActor.run {
                        self.words = loadedWords
                        self.isLoading = false
                    }
                } else {
                    await MainActor.run {
                        self.errorMessage = "复习轮次不存在"
                        self.isLoading = false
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
    
    private func submitFeedback(_ feedbackType: FeedbackType) {
        guard let round = reviewRound,
              currentWordIndex < words.count else {
            return
        }
        
        let word = words[currentWordIndex]
        
        Task {
            do {
                // 更新单词的复习信息
                let updatedWord = try await reviewScheduler.completeReview(word: word, feedback: feedbackType)
                
                // 更新学习记录
                guard let task = try await LearningTaskService().getLearningTask(id: taskId),
                      let wordId = updatedWord.id else {
                    return
                }
                
                // 获取或创建学习记录
                if let record = try await wordLearningRecordService.getLearningRecord(wordId: wordId, deckId: task.deckId) {
                    var updatedRecord = record
                    updatedRecord.familiarityLevel = updatedWord.familiarityLevel
                    updatedRecord.memoryLevel = wordLearningRecordService.calculateMemoryLevel(familiarityLevel: updatedWord.familiarityLevel)
                    updatedRecord.lastReviewedAt = ISO8601DateFormatter().string(from: Date())
                    updatedRecord.reviewCount += 1
                    updatedRecord.isMastered = updatedWord.familiarityLevel >= 5
                    try await wordLearningRecordService.updateLearningRecord(updatedRecord)
                } else {
                    var newRecord = WordLearningRecord(
                        wordId: wordId,
                        deckId: task.deckId,
                        familiarityLevel: updatedWord.familiarityLevel,
                        memoryLevel: wordLearningRecordService.calculateMemoryLevel(familiarityLevel: updatedWord.familiarityLevel)
                    )
                    newRecord.lastReviewedAt = ISO8601DateFormatter().string(from: Date())
                    newRecord.reviewCount = 1
                    newRecord.isMastered = updatedWord.familiarityLevel >= 5
                    _ = try await wordLearningRecordService.createLearningRecord(wordId: wordId, deckId: task.deckId)
                    try await wordLearningRecordService.updateLearningRecord(newRecord)
                }
                
                // 更新轮次进度
                var updatedRound = round
                updatedRound.completedCount += 1
                
                if updatedRound.completedCount >= updatedRound.targetCount {
                    updatedRound.completedAt = ISO8601DateFormatter().string(from: Date())
                }
                
                try await reviewRoundService.updateReviewRound(updatedRound)
                
                await MainActor.run {
                    self.reviewRound = updatedRound
                    
                    // 如果完成，显示完成提示
                    if updatedRound.completedCount >= updatedRound.targetCount {
                        showCompletionAlert = true
                    } else {
                        // 自动切换到下一张
                        if currentWordIndex < words.count - 1 {
                            currentWordIndex += 1
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func completeRound() {
        guard let round = reviewRound else {
            return
        }
        
        Task {
            do {
                try await reviewRoundService.completeReviewRound(id: round.id!)
                dismiss()
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ReviewRoundView(roundId: 1, taskId: 1)
    }
}

