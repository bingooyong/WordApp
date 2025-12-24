//
//  WordbookCarousel.swift
//  WordApp
//
//  Created by Senior macOS Product Designer on 2024-12-23.
//  词书切换卡片组件，水平滑动展示多个学习任务
//

import SwiftUI

/// 词书切换卡片组件
/// 水平滑动展示多个学习任务，类似 Apple Music 的专辑选择
public struct WordbookCarousel: View {
    /// 学习任务列表（包含词书信息）
    let tasks: [LearningTaskWithDeck]
    
    /// 当前选中的任务 ID
    @Binding var selectedTaskID: Int?
    
    /// 继续学习回调
    let onContinueLearning: (LearningTaskWithDeck) -> Void
    
    /// 滚动位置
    @State private var scrollPosition: Int? = nil
    
    public init(
        tasks: [LearningTaskWithDeck],
        selectedTaskID: Binding<Int?>,
        onContinueLearning: @escaping (LearningTaskWithDeck) -> Void
    ) {
        self.tasks = tasks
        self._selectedTaskID = selectedTaskID
        self.onContinueLearning = onContinueLearning
    }
    
    public var body: some View {
        if tasks.isEmpty {
            emptyStateView
                .frame(maxWidth: .infinity)
        } else {
            // 如果只有一个任务，直接显示卡片（不滑动，填满宽度）
            if tasks.count == 1, let task = tasks.first {
                WordbookCard(
                    taskWithDeck: task,
                    isSelected: true,
                    onTap: { },
                    onContinueLearning: {
                        onContinueLearning(task)
                    }
                )
                .frame(maxWidth: .infinity)
            } else {
                // 多个任务时使用水平滑动
                // 第一个卡片与统计网格对齐（通过调整 padding）
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(tasks) { taskWithDeck in
                                WordbookCard(
                                    taskWithDeck: taskWithDeck,
                                    isSelected: selectedTaskID == taskWithDeck.task.id,
                                    onTap: {
                                        selectedTaskID = taskWithDeck.task.id
                                    },
                                    onContinueLearning: {
                                        onContinueLearning(taskWithDeck)
                                    }
                                )
                                .id(taskWithDeck.task.id)
                            }
                        }
                        .padding(.horizontal, 0)  // 移除水平 padding，让第一个卡片与统计网格对齐
                        .padding(.vertical, 8)
                    }
                    .onChange(of: selectedTaskID) { newID in
                        if let newID = newID {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                proxy.scrollTo(newID, anchor: .leading)
                            }
                        }
                    }
                }
            }
        }
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 40) {
            VStack(spacing: 16) {
                Image(systemName: "book.closed")
                    .font(.system(size: 48))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
                
                Text("还没有学习任务")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("从词书创建任务开始学习吧")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 单个词书卡片
private struct WordbookCard: View {
    let taskWithDeck: LearningTaskWithDeck
    let isSelected: Bool
    let onTap: () -> Void
    let onContinueLearning: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 20,
            padding: 24
        ) {
            HStack(spacing: 20) {
                // 左侧：词书图标与名称
                VStack(alignment: .leading, spacing: 12) {
                    // 词书图标
                    Image(systemName: "book.fill")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .frame(width: 48, height: 48)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                        )
                    
                    // 词书名称
                    VStack(alignment: .leading, spacing: 4) {
                        Text(taskWithDeck.deck.name)
                            .font(.system(.title3, design: .rounded))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        if let description = taskWithDeck.deck.description, !description.isEmpty {
                            Text(description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                
                Spacer()
                
                // 中间：进度条（响应式，使用 maxWidth: .infinity）
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("学习进度")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(taskWithDeck.progressText)
                            .font(.system(.subheadline, design: .rounded))
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    
                    // 进度条（高饱和度渐变色）
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // 背景轨道
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .frame(height: 10)
                            
                            // 进度（高饱和度紫色到蓝色渐变）
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.6, green: 0.2, blue: 1.0),  // 高饱和度紫色
                                            Color(red: 0.2, green: 0.4, blue: 1.0)    // 高饱和度蓝色
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: geometry.size.width * CGFloat(taskWithDeck.progress),
                                    height: 10
                                )
                                .shadow(color: .purple.opacity(0.5), radius: 4, x: 0, y: 2)
                        }
                    }
                    .frame(height: 10)
                    
                    // 统计摘要（今日新词 · 待复习）
                    HStack(spacing: 12) {
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.blue)
                            Text("今日新词 \(taskWithDeck.task.dailyNewWordGoal)")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                        }
                        
                        Text("·")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.orange)
                            Text("待复习 \(taskWithDeck.task.dailyReviewGoal)")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                
                Spacer()
                
                // 右侧：继续学习按钮
                Button(action: onContinueLearning) {
                    HStack(spacing: 8) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                        Text("继续学习")
                            .font(.system(.headline, design: .rounded))
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(PlainButtonStyle())
                .scaleEffect(isHovered ? 1.05 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 140)
        .overlay(
            // 选中边框（发光效果）
            Group {
                if isSelected {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .shadow(color: .blue.opacity(0.6), radius: 12, x: 0, y: 0)
                        .shadow(color: .purple.opacity(0.4), radius: 8, x: 0, y: 0)
                }
            }
        )
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .onTapGesture {
            onTap()
        }
    }
}

// MARK: - 预览

#Preview {
    WordbookCarousel(
        tasks: [
            LearningTaskWithDeck(
                task: LearningTask(
                    id: 1,
                    deckId: 1,
                    dailyNewWordGoal: 20,
                    dailyReviewGoal: 30,
                    currentProgress: 150,
                    totalWords: 500,
                    isActive: true
                ),
                deck: Deck(id: 1, name: "2018年真题", description: "MBA考研英语真题")
            ),
            LearningTaskWithDeck(
                task: LearningTask(
                    id: 2,
                    deckId: 2,
                    dailyNewWordGoal: 15,
                    dailyReviewGoal: 25,
                    currentProgress: 80,
                    totalWords: 300,
                    isActive: false
                ),
                deck: Deck(id: 2, name: "CET-6核心词汇", description: "大学英语六级")
            )
        ],
        selectedTaskID: .constant(1),
        onContinueLearning: { _ in }
    )
    .frame(height: 180)
    .padding()
    .background(
        LinearGradient(
            colors: [.blue.opacity(0.05), .purple.opacity(0.05)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
}


