//
//  UserFeedbackService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  用户反馈服务，封装自评数据操作
//

import Foundation

/// 用户反馈服务协议
public protocol UserFeedbackServiceProtocol {
    /// 保存用户反馈
    func saveFeedback(wordId: Int, feedbackType: FeedbackType) async throws -> Int64
    
    /// 获取用户反馈（按单词 ID）
    func getFeedback(wordId: Int) async throws -> [UserFeedback]
    
    /// 获取用户反馈统计
    func getStats() async throws -> FeedbackStats
    
    /// 获取所有用户反馈（用于历史记录）
    func getAllFeedback(limit: Int?, offset: Int?) async throws -> [UserFeedback]
}

/// 用户反馈服务实现
@MainActor
public class UserFeedbackService: UserFeedbackServiceProtocol, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// 初始化方法
    /// - Parameter databaseService: DatabaseService 实例（默认使用单例）
    nonisolated public init(databaseService: DatabaseService = DatabaseService.shared) {
        self.databaseService = databaseService
    }
    
    /// 保存用户反馈
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - feedbackType: 反馈类型
    /// - Returns: 插入的反馈 ID
    /// - Throws: DatabaseError 如果插入失败
    public func saveFeedback(wordId: Int, feedbackType: FeedbackType) async throws -> Int64 {
        let feedback = UserFeedback(wordId: wordId, feedbackType: feedbackType)
        return try await Task {
            try databaseService.saveUserFeedback(feedback)
        }.value
    }
    
    /// 获取用户反馈（按单词 ID）
    /// - Parameter wordId: 单词 ID
    /// - Returns: UserFeedback 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getFeedback(wordId: Int) async throws -> [UserFeedback] {
        return try await Task {
            try databaseService.getUserFeedback(wordId: Int64(wordId))
        }.value
    }
    
    /// 获取用户反馈统计
    /// - Returns: FeedbackStats 对象
    /// - Throws: DatabaseError 如果查询失败
    public func getStats() async throws -> FeedbackStats {
        return try await Task {
            try databaseService.getUserFeedbackStats()
        }.value
    }
    
    /// 获取所有用户反馈（用于历史记录）
    /// - Parameters:
    ///   - limit: 限制数量（可选）
    ///   - offset: 偏移量（可选）
    /// - Returns: UserFeedback 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getAllFeedback(limit: Int? = nil, offset: Int? = nil) async throws -> [UserFeedback] {
        return try await Task {
            try databaseService.getAllUserFeedback(limit: limit, offset: offset)
        }.value
    }
}

