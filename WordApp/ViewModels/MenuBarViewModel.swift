//
//  MenuBarViewModel.swift
//  WordApp
//
//  Created by Auto on 2024-12-23.
//  菜单栏视图模型，管理菜单栏的状态和数据
//

import Foundation
import SwiftUI

/// 菜单栏视图模型
/// 管理菜单栏的状态、当前单词和统计数据
@MainActor
public class MenuBarViewModel: ObservableObject {
    /// 学习队列服务
    private let queueService: LearningQueueService
    
    /// 学习统计服务
    private let statisticsService: LearningStatisticsService
    
    /// 学习任务服务
    private let taskService: LearningTaskService
    
    /// 当前单词（下一个要学习的单词）
    @Published public var currentWord: Word? = nil
    
    /// 学习统计
    @Published public var statistics: LearningStatistics? = nil
    
    /// 今日目标（新词 + 复习）
    @Published public var todayGoal: Int = 0
    
    /// 加载状态
    @Published public var isLoading: Bool = false
    
    /// 初始化方法
    /// - Parameters:
    ///   - queueService: 学习队列服务（默认创建新实例）
    ///   - statisticsService: 学习统计服务（默认创建新实例）
    ///   - taskService: 学习任务服务（默认创建新实例）
    public init(
        queueService: LearningQueueService? = nil,
        statisticsService: LearningStatisticsService? = nil,
        taskService: LearningTaskService? = nil
    ) {
        self.queueService = queueService ?? LearningQueueService()
        self.statisticsService = statisticsService ?? LearningStatisticsService()
        self.taskService = taskService ?? LearningTaskService()
    }
    
    /// 加载数据
    public func loadData() {
        isLoading = true
        
        Task { @MainActor in
            do {
                // 获取当前激活的学习任务
                let activeTask = try await taskService.getActiveLearningTask()
                
                // 获取当前单词（优先从新词队列，如果没有则从复习队列）
                let newWord = queueService.getCurrentWord(type: .new)
                let reviewWord = queueService.getCurrentWord(type: .review)
                self.currentWord = newWord ?? reviewWord
                
                // 获取学习统计
                let taskId = activeTask?.id
                let stats = try await statisticsService.getLearningStatistics(taskId: taskId)
                self.statistics = stats
                
                // 计算今日目标（新词目标 + 复习目标）
                if let task = activeTask {
                    self.todayGoal = task.dailyNewWordGoal + task.dailyReviewGoal
                } else {
                    self.todayGoal = 0
                }
            } catch {
                #if DEBUG
                print("⚠️ MenuBarViewModel 加载数据失败: \(error.localizedDescription)")
                #endif
            }
            
            self.isLoading = false
        }
    }
    
    /// 切换到下一个单词
    public func nextWord() {
        // 优先从新词队列获取下一个，如果没有则从复习队列
        if let nextNewWord = queueService.getNextWord(type: .new) {
            currentWord = nextNewWord
            _ = queueService.moveToNextWord(type: .new)
        } else if let nextReviewWord = queueService.getNextWord(type: .review) {
            currentWord = nextReviewWord
            _ = queueService.moveToNextWord(type: .review)
        } else {
            // 如果两个队列都没有下一个单词，重新加载
            loadData()
        }
    }
}

