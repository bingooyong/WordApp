//
//  StudyViewModel.swift
//  WordApp
//
//  Created by Senior macOS Product Designer on 2024-12-23.
//  学习看板 ViewModel，管理学习任务状态和词书数据
//

import SwiftUI
import Combine

/// 学习看板 ViewModel
/// 管理学习任务状态、词书数据、任务切换等业务逻辑
@MainActor
public class StudyViewModel: ObservableObject {
    /// 学习任务服务
    private let learningTaskService: LearningTaskService
    
    /// 词书服务
    private let deckService: DeckService
    
    /// 所有学习任务（包含关联的词书信息）
    @Published public var learningTasks: [LearningTaskWithDeck] = []
    
    /// 当前选中的任务 ID（使用 AppStorage 持久化）
    @AppStorage("selectedTaskID") public var selectedTaskID: Int?
    
    /// 加载状态
    @Published public var isLoading = false
    
    /// 错误信息
    @Published public var errorMessage: String?
    
    /// 初始化方法
    public init(
        learningTaskService: LearningTaskService = LearningTaskService(),
        deckService: DeckService = DeckService()
    ) {
        self.learningTaskService = learningTaskService
        self.deckService = deckService
    }
    
    /// 加载所有学习任务（包含词书信息）
    public func loadLearningTasks() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let tasks = try await learningTaskService.getAllLearningTasks()
            var tasksWithDeck: [LearningTaskWithDeck] = []
            
            for task in tasks {
                if let deckId = task.id {
                    // 获取词书信息
                    if let deck = try await deckService.getDeck(id: task.deckId) {
                        // 获取词书单词数量
                        let words = try await deckService.getDeckWords(deckId: task.deckId)
                        var deckWithCount = deck
                        deckWithCount.wordCount = words.count
                        
                        tasksWithDeck.append(LearningTaskWithDeck(
                            task: task,
                            deck: deckWithCount
                        ))
                    }
                }
            }
            
            // 按最后学习时间排序（激活的任务优先）
            tasksWithDeck.sort { task1, task2 in
                if task1.task.isActive && !task2.task.isActive {
                    return true
                } else if !task1.task.isActive && task2.task.isActive {
                    return false
                }
                // 如果都是激活或都不是激活，按更新时间排序
                return task1.task.updatedAt > task2.task.updatedAt
            }
            
            self.learningTasks = tasksWithDeck
            
            // 如果没有选中的任务，选择第一个激活的任务
            if selectedTaskID == nil, let firstActive = tasksWithDeck.first(where: { $0.task.isActive }) {
                selectedTaskID = firstActive.task.id
            }
            
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    /// 获取当前选中的任务
    public var currentTask: LearningTaskWithDeck? {
        guard let selectedTaskID = selectedTaskID else { return nil }
        return learningTasks.first { $0.task.id == selectedTaskID }
    }
    
    /// 切换到指定任务
    public func selectTask(taskId: Int) {
        selectedTaskID = taskId
    }
    
    /// 激活任务（停用其他任务）
    public func activateTask(taskId: Int) async throws {
        try await learningTaskService.activateLearningTask(id: taskId)
        await loadLearningTasks()
    }
    
    /// 创建新任务
    public func createTask(deckId: Int, dailyNewWordGoal: Int, dailyReviewGoal: Int) async throws -> LearningTask {
        // 获取词书单词数量
        let words = try await deckService.getDeckWords(deckId: deckId)
        let totalWords = words.count
        
        // 创建任务
        let task = try await learningTaskService.createLearningTask(
            deckId: deckId,
            dailyNewWordGoal: dailyNewWordGoal,
            dailyReviewGoal: dailyReviewGoal
        )
        
        // 如果创建成功，激活它
        if let taskId = task.id {
            try await learningTaskService.activateLearningTask(id: taskId)
            await loadLearningTasks()
            selectedTaskID = taskId
        }
        
        return task
    }
    
    /// 更新任务目标
    public func updateTaskGoals(taskId: Int, dailyNewWordGoal: Int, dailyReviewGoal: Int) async throws {
        guard var task = learningTasks.first(where: { $0.task.id == taskId })?.task else {
            throw NSError(domain: "StudyViewModel", code: 404, userInfo: [NSLocalizedDescriptionKey: "任务不存在"])
        }
        
        task.dailyNewWordGoal = dailyNewWordGoal
        task.dailyReviewGoal = dailyReviewGoal
        
        try await learningTaskService.updateLearningTask(task)
        await loadLearningTasks()
    }
    
    /// 停用任务
    public func deactivateTask(taskId: Int) async throws {
        try await learningTaskService.deactivateLearningTask(id: taskId)
        await loadLearningTasks()
    }
}

/// 学习任务与词书的组合模型
public struct LearningTaskWithDeck: Identifiable, Equatable, Hashable {
    public let task: LearningTask
    public let deck: Deck
    
    /// 唯一标识符（使用任务 ID 和词书 ID 组合，确保唯一性）
    public var id: String {
        "\(task.id ?? 0)-\(deck.id ?? 0)"
    }
    
    /// 进度百分比（0.0 - 1.0）
    public var progress: Double {
        guard task.totalWords > 0 else { return 0.0 }
        return Double(task.currentProgress) / Double(task.totalWords)
    }
    
    /// 进度文本
    public var progressText: String {
        "\(task.currentProgress) / \(task.totalWords)"
    }
    
    // Hashable 实现
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    // Equatable 实现
    public static func == (lhs: LearningTaskWithDeck, rhs: LearningTaskWithDeck) -> Bool {
        lhs.id == rhs.id
    }
}

