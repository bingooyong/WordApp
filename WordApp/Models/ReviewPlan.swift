//
//  ReviewPlan.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  复习计划数据模型，表示未来几天的复习计划
//

import Foundation

/// 每日复习计划结构体
public struct DailyReviewPlan: Codable, Identifiable, Equatable {
    /// 日期（ISO 8601 格式，YYYY-MM-DD）
    public let date: String
    
    /// 总复习数量
    public let totalCount: Int
    
    /// 记忆度≥80的数量（绿色，基本认识）
    public let highMemoryCount: Int
    
    /// 60≤记忆度<80的数量（黄色，即将遗忘）
    public let mediumMemoryCount: Int
    
    /// 记忆度<60的数量（红色，经常出错/复习逾期）
    public let lowMemoryCount: Int
    
    /// Identifiable 协议
    public var id: String { date }
    
    public init(
        date: String,
        totalCount: Int = 0,
        highMemoryCount: Int = 0,
        mediumMemoryCount: Int = 0,
        lowMemoryCount: Int = 0
    ) {
        self.date = date
        self.totalCount = totalCount
        self.highMemoryCount = highMemoryCount
        self.mediumMemoryCount = mediumMemoryCount
        self.lowMemoryCount = lowMemoryCount
    }
}

/// 复习计划结构体
public struct ReviewPlan: Codable, Equatable {
    /// 学习任务 ID
    public let taskId: Int
    
    /// 每日复习计划列表
    public let dailyPlans: [DailyReviewPlan]
    
    /// 今日待复习总数
    public let totalReviewCount: Int
    
    public init(
        taskId: Int,
        dailyPlans: [DailyReviewPlan] = [],
        totalReviewCount: Int = 0
    ) {
        self.taskId = taskId
        self.dailyPlans = dailyPlans
        self.totalReviewCount = totalReviewCount
    }
}

