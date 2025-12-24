//
//  TaskManagementView.swift
//  WordApp
//
//  Created by Senior macOS Product Designer on 2024-12-23.
//  任务管理视图，允许用户修改任务目标、挂起任务等
//

import SwiftUI

/// 任务管理视图
/// 允许用户修改每日学习目标、挂起任务、重新选择练习范围等
public struct TaskManagementView: View {
    /// 学习任务（包含词书信息）
    let taskWithDeck: LearningTaskWithDeck
    
    /// 每日新词目标
    @State private var dailyNewWordGoal: Int
    
    /// 每日复习目标
    @State private var dailyReviewGoal: Int
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String?
    
    /// 显示成功提示
    @State private var showSuccessAlert = false
    
    /// 完成回调
    let onComplete: () -> Void
    
    /// 取消回调
    let onCancel: () -> Void
    
    /// 学习任务服务
    @StateObject private var learningTaskService = LearningTaskService()
    
    public init(
        taskWithDeck: LearningTaskWithDeck,
        onComplete: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.taskWithDeck = taskWithDeck
        self._dailyNewWordGoal = State(initialValue: taskWithDeck.task.dailyNewWordGoal)
        self._dailyReviewGoal = State(initialValue: taskWithDeck.task.dailyReviewGoal)
        self.onComplete = onComplete
        self.onCancel = onCancel
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                backgroundGradient
                
                ScrollView {
                    VStack(spacing: 24) {
                        // 任务信息卡片
                        taskInfoCard
                        
                        // 目标设置卡片
                        goalsCard
                        
                        // 操作按钮
                        actionsCard
                    }
                    .padding(24)
                    .frame(maxWidth: 800)
                }
            }
            .navigationTitle("管理任务")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        onCancel()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveChanges()
                    }
                    .disabled(isLoading)
                    .buttonStyle(ModernButtonStyle(icon: "checkmark.circle.fill"))
                }
            }
            .alert("保存成功", isPresented: $showSuccessAlert) {
                Button("确定") {
                    onComplete()
                }
            } message: {
                Text("任务设置已更新")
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
    
    // MARK: - 任务信息卡片
    
    private var taskInfoCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    // 词书图标
                    Image(systemName: "book.fill")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .frame(width: 56, height: 56)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(taskWithDeck.deck.name)
                            .font(.system(.title2, design: .rounded))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        if let description = taskWithDeck.deck.description, !description.isEmpty {
                            Text(description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    // 激活状态
                    if taskWithDeck.task.isActive {
                        Label("激活中", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundColor(.green)
                    }
                }
                
                Divider()
                
                // 进度信息
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("学习进度")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(taskWithDeck.progressText)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                    
                    // 进度条
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .frame(height: 8)
                            
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: geometry.size.width * CGFloat(taskWithDeck.progress),
                                    height: 8
                                )
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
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
    
    // MARK: - 操作按钮卡片
    
    private var actionsCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 16) {
                Text("操作")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                VStack(spacing: 12) {
                    // 挂起任务按钮
                    Button(action: {
                        suspendTask()
                    }) {
                        HStack {
                            Image(systemName: "pause.circle.fill")
                                .font(.system(size: 18))
                            Text("挂起此任务")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                        }
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.orange.opacity(0.1))
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // 删除任务按钮
                    Button(action: {
                        deleteTask()
                    }) {
                        HStack {
                            Image(systemName: "trash.circle.fill")
                                .font(.system(size: 18))
                            Text("删除此任务")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                        }
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.red.opacity(0.1))
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
    
    // MARK: - 方法
    
    private func saveChanges() {
        guard let taskId = taskWithDeck.task.id else { return }
        
        isLoading = true
        
        Task {
            do {
                var updatedTask = taskWithDeck.task
                updatedTask.dailyNewWordGoal = dailyNewWordGoal
                updatedTask.dailyReviewGoal = dailyReviewGoal
                
                try await learningTaskService.updateLearningTask(updatedTask)
                
                await MainActor.run {
                    isLoading = false
                    showSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
    
    private func suspendTask() {
        guard let taskId = taskWithDeck.task.id else { return }
        
        Task {
            do {
                try await learningTaskService.deactivateLearningTask(id: taskId)
                await MainActor.run {
                    onComplete()
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func deleteTask() {
        guard let taskId = taskWithDeck.task.id else { return }
        
        Task {
            do {
                try await learningTaskService.deleteLearningTask(id: taskId)
                await MainActor.run {
                    onComplete()
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

// MARK: - 预览

#Preview {
    TaskManagementView(
        taskWithDeck: LearningTaskWithDeck(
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
        onComplete: { },
        onCancel: { }
    )
    .frame(width: 700, height: 600)
}

