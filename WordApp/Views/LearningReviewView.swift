//
//  LearningReviewView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习回顾视图，显示某一天的学习详情
//

import SwiftUI

/// 学习回顾数据模型
public struct LearningReview: Codable, Equatable {
    public let date: String
    public let newWords: [Word]
    public let reviewWords: [Word]
    public let newWordCount: Int
    public let reviewWordCount: Int
    
    public init(
        date: String,
        newWords: [Word] = [],
        reviewWords: [Word] = [],
        newWordCount: Int = 0,
        reviewWordCount: Int = 0
    ) {
        self.date = date
        self.newWords = newWords
        self.reviewWords = reviewWords
        self.newWordCount = newWordCount
        self.reviewWordCount = reviewWordCount
    }
}

public struct LearningReviewView: View {
    @StateObject private var dailyLearningRecordService = DailyLearningRecordService()
    
    let date: String
    let taskId: Int
    
    @State private var learningReview: LearningReview?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedWord: Word?
    @State private var showWordDetail = false
    
    public init(date: String, taskId: Int) {
        self.date = date
        self.taskId = taskId
    }
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.large) {
                if isLoading {
                    ProgressView("加载学习回顾中...")
                        .padding()
                } else if let error = errorMessage {
                    Text("错误: \(error)")
                        .foregroundColor(Theme.Colors.error)
                        .padding()
                } else if let review = learningReview {
                    // 日期标题
                    dateTitle(date: review.date)
                    
                    // 新学的词部分
                    if !review.newWords.isEmpty {
                        newWordsSection(words: review.newWords)
                    }
                    
                    // 复习的词部分
                    if !review.reviewWords.isEmpty {
                        reviewWordsSection(words: review.reviewWords)
                    }
                    
                    // 如果没有数据
                    if review.newWords.isEmpty && review.reviewWords.isEmpty {
                        Text("该日期没有学习记录")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("学习回顾")
        .onAppear {
            loadLearningReview()
        }
        .sheet(isPresented: $showWordDetail) {
            if let word = selectedWord, let wordId = word.id {
                WordDetailView(wordId: Int64(wordId))
            }
        }
    }
    
    // MARK: - 日期标题
    
    private func dateTitle(date: String) -> some View {
        Text(formatDateTitle(date))
            .font(Theme.Fonts.title)
            .fontWeight(.bold)
            .padding(.bottom, Theme.Layout.Spacing.medium)
    }
    
    // MARK: - 新学的词部分
    
    private func newWordsSection(words: [Word]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
            Text("新学的词 (\(words.count))")
                .font(Theme.Fonts.title3)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: Theme.Layout.Spacing.small) {
                ForEach(words) { word in
                    wordRow(word: word)
                }
            }
        }
    }
    
    // MARK: - 复习的词部分
    
    private func reviewWordsSection(words: [Word]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
            Text("复习的词 (\(words.count))")
                .font(Theme.Fonts.title3)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: Theme.Layout.Spacing.small) {
                ForEach(words) { word in
                    wordRow(word: word)
                }
            }
        }
    }
    
    // MARK: - 单词行
    
    private func wordRow(word: Word) -> some View {
        CardView(style: .compact) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    Text(word.word)
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    // 优先使用 posMeanings
                    if let posMeanings = word.posMeanings, !posMeanings.isEmpty {
                        let firstPos = posMeanings.keys.sorted().first ?? ""
                        if !firstPos.isEmpty {
                            Text(firstPos)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        if let firstMeanings = posMeanings[firstPos], !firstMeanings.isEmpty {
                            Text(firstMeanings.joined(separator: ", "))
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.textSecondary)
                                .lineLimit(2)
                        }
                    } else {
                        // 向后兼容
                        if let pos = word.pos?.first {
                            Text(pos)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        
                        if let meanings = word.meanings, !meanings.isEmpty {
                            Text(meanings.joined(separator: ", "))
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.textSecondary)
                                .lineLimit(2)
                        }
                    }
                }
                
                Spacer()
                
                HStack(spacing: Theme.Layout.Spacing.small) {
                    // 发音按钮
                    Button(action: {
                        // TODO: 播放发音
                    }) {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundColor(Theme.Colors.primary)
                    }
                    .buttonStyle(.plain)
                    
                    // 详情按钮
                    Button("详情") {
                        selectedWord = word
                        showWordDetail = true
                    }
                    .buttonStyle(Theme.ButtonStyle.secondary)
                }
            }
        }
    }
    
    // MARK: - 辅助方法
    
    private func loadLearningReview() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let newWords = try await dailyLearningRecordService.getNewWords(date: date, taskId: taskId)
                let reviewWords = try await dailyLearningRecordService.getReviewWords(date: date, taskId: taskId)
                
                let review = LearningReview(
                    date: date,
                    newWords: newWords,
                    reviewWords: reviewWords,
                    newWordCount: newWords.count,
                    reviewWordCount: reviewWords.count
                )
                
                await MainActor.run {
                    self.learningReview = review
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
    
    private func formatDateTitle(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        guard let date = formatter.date(from: dateString) else {
            return dateString
        }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "M.d日学习回顾"
        return displayFormatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        LearningReviewView(date: "2024-01-15", taskId: 1)
    }
}

