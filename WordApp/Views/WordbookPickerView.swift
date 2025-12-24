//
//  WordbookPickerView.swift
//  WordApp
//
//  Created by Senior macOS Product Designer on 2024-12-23.
//  词书选择器视图，让用户从已导入的词书中选择创建学习任务
//

import SwiftUI

/// 词书选择器视图
/// 让用户从已导入的词书中选择一本或多本创建学习任务
public struct WordbookPickerView: View {
    /// 词书服务
    @StateObject private var deckService = DeckService()
    
    /// 学习任务服务
    @StateObject private var learningTaskService = LearningTaskService()
    
    /// 所有词书
    @State private var decks: [Deck] = []
    
    /// 选中的词书 ID 集合
    @State private var selectedDeckIds: Set<Int> = []
    
    /// 每日新词目标
    @State private var dailyNewWordGoal: Int = 20
    
    /// 每日复习目标
    @State private var dailyReviewGoal: Int = 30
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String?
    
    /// 完成回调（返回创建的任务）
    let onComplete: (LearningTask) -> Void
    
    /// 取消回调
    let onCancel: () -> Void
    
    public init(
        onComplete: @escaping (LearningTask) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onComplete = onComplete
        self.onCancel = onCancel
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                backgroundGradient
                
                if isLoading {
                    loadingView
                } else if decks.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            // 目标设置卡片
                            goalsCard
                            
                            // 词书选择网格
                            deckSelectionGrid
                        }
                        .padding(24)
                        .frame(maxWidth: 1000)
                    }
                }
            }
            .navigationTitle("从词书创建任务")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        onCancel()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("创建任务") {
                        createTasks()
                    }
                    .disabled(selectedDeckIds.isEmpty || isLoading)
                    .buttonStyle(ModernButtonStyle(icon: "plus.circle.fill"))
                }
            }
            .onAppear {
                loadDecks()
            }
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
    
    // MARK: - 目标设置卡片
    
    private var goalsCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 20) {
                Text("每日学习目标")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                HStack(spacing: 32) {
                    // 每日新词目标
                    VStack(alignment: .leading, spacing: 8) {
                        Label("每日新词", systemImage: "sparkles")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Stepper(value: $dailyNewWordGoal, in: 5...100, step: 5) {
                            Text("\(dailyNewWordGoal) 个")
                                .font(.system(.title2, design: .rounded))
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                        }
                    }
                    
                    Divider()
                        .frame(height: 60)
                    
                    // 每日复习目标
                    VStack(alignment: .leading, spacing: 8) {
                        Label("每日复习", systemImage: "arrow.clockwise")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Stepper(value: $dailyReviewGoal, in: 10...200, step: 10) {
                            Text("\(dailyReviewGoal) 个")
                                .font(.system(.title2, design: .rounded))
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - 词书选择网格
    
    private var deckSelectionGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("选择词书")
                .font(.system(.title3, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3), spacing: 16) {
                ForEach(decks) { deck in
                    DeckSelectionCard(
                        deck: deck,
                        isSelected: selectedDeckIds.contains(deck.id ?? 0),
                        onToggle: {
                            toggleDeckSelection(deckId: deck.id ?? 0)
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - 空状态视图
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "book.closed")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
            
            VStack(spacing: 8) {
                Text("还没有词书")
                    .font(.system(.title2, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("请先导入单词数据")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 加载视图
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("加载词书...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 方法
    
    private func loadDecks() {
        isLoading = true
        
        Task {
            do {
                let loadedDecks = try await deckService.getAllDecks()
                
                // 获取每个词书的单词数量
                var decksWithCount: [Deck] = []
                for deck in loadedDecks {
                    if let deckId = deck.id {
                        let words = try await deckService.getDeckWords(deckId: deckId)
                        var deckWithCount = deck
                        deckWithCount.wordCount = words.count
                        decksWithCount.append(deckWithCount)
                    }
                }
                
                await MainActor.run {
                    self.decks = decksWithCount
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
    
    private func toggleDeckSelection(deckId: Int) {
        if selectedDeckIds.contains(deckId) {
            selectedDeckIds.remove(deckId)
        } else {
            selectedDeckIds.insert(deckId)
        }
    }
    
    private func createTasks() {
        guard !selectedDeckIds.isEmpty else { return }
        
        isLoading = true
        
        Task {
            do {
                // 为每个选中的词书创建任务
                var createdTasks: [LearningTask] = []
                for deckId in selectedDeckIds {
                    let createdTask = try await learningTaskService.createLearningTask(
                        deckId: deckId,
                        dailyNewWordGoal: dailyNewWordGoal,
                        dailyReviewGoal: dailyReviewGoal
                    )
                    
                    createdTasks.append(createdTask)
                }
                
                // 激活第一个创建的任务
                if let firstTask = createdTasks.first, let taskId = firstTask.id {
                    try await learningTaskService.activateLearningTask(id: taskId)
                    await MainActor.run {
                        isLoading = false
                        onComplete(firstTask)
                    }
                } else {
                    await MainActor.run {
                        isLoading = false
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
}

/// 词书选择卡片
private struct DeckSelectionCard: View {
    let deck: Deck
    let isSelected: Bool
    let onToggle: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 16,
            padding: 20
        ) {
            VStack(alignment: .leading, spacing: 12) {
                // 词书图标和名称
                HStack(spacing: 12) {
                    Image(systemName: "book.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(deck.name)
                            .font(.system(.headline, design: .rounded))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        if let wordCount = deck.wordCount {
                            Text("\(wordCount) 个单词")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    // 选中指示器
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundColor(isSelected ? .blue : .secondary)
                }
                
                // 描述（如果有）
                if let description = deck.description, !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .onTapGesture {
            onToggle()
        }
    }
}

// MARK: - 预览

#Preview {
    WordbookPickerView(
        onComplete: { _ in },
        onCancel: { }
    )
    .frame(width: 800, height: 600)
}

