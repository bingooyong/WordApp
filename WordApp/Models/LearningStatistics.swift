//
//  LearningStatistics.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  学习统计数据模型
//

import Foundation

/// 学习统计结构体
public struct LearningStatistics: Codable, Equatable {
    /// 见过(词)数量（有学习记录的单词数量）
    public let wordsSeenCount: Int
    
    /// 学过(词)数量（有自评记录的单词数量）
    public let wordsLearnedCount: Int
    
    /// 记住了(词)数量（已掌握的单词数量）
    public let wordsRememberedCount: Int
    
    /// 坚持天数（连续打卡天数）
    public let consecutiveDays: Int
    
    public init(
        wordsSeenCount: Int = 0,
        wordsLearnedCount: Int = 0,
        wordsRememberedCount: Int = 0,
        consecutiveDays: Int = 0
    ) {
        self.wordsSeenCount = wordsSeenCount
        self.wordsLearnedCount = wordsLearnedCount
        self.wordsRememberedCount = wordsRememberedCount
        self.consecutiveDays = consecutiveDays
    }
}

