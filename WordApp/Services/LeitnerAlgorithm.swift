//
//  LeitnerAlgorithm.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Advanced on 2024-01-15.
//  Leitner 盒子系统实现，作为 SM-2 算法的备选方案
//

import Foundation

/// 算法类型枚举
public enum AlgorithmType: String, Codable, CaseIterable {
    case sm2 = "sm2"
    case leitner = "leitner"
    
    /// 显示名称
    public var displayName: String {
        switch self {
        case .sm2:
            return "SM-2 算法"
        case .leitner:
            return "Leitner 系统"
        }
    }
}

/// 算法配置管理器
@MainActor
public class AlgorithmConfigManager: ObservableObject {
    /// 单例实例
    public static let shared = AlgorithmConfigManager()
    
    /// 当前选择的算法
    @Published public var selectedAlgorithm: AlgorithmType
    
    /// UserDefaults key
    private let algorithmKey = "SelectedAlgorithm"
    
    /// 私有初始化方法（单例模式）
    private init() {
        // 尝试加载配置
        if let savedAlgorithm = UserDefaults.standard.string(forKey: algorithmKey),
           let algorithm = AlgorithmType(rawValue: savedAlgorithm) {
            self.selectedAlgorithm = algorithm
        } else {
            // 默认使用 SM-2 算法
            self.selectedAlgorithm = .sm2
        }
    }
    
    /// 获取当前选择的算法
    /// - Returns: AlgorithmType
    public func getSelectedAlgorithm() -> AlgorithmType {
        return selectedAlgorithm
    }
    
    /// 设置选择的算法
    /// - Parameter algorithm: 算法类型
    public func setSelectedAlgorithm(_ algorithm: AlgorithmType) {
        self.selectedAlgorithm = algorithm
        UserDefaults.standard.set(algorithm.rawValue, forKey: algorithmKey)
    }
}

/// Leitner 算法实现
/// 实现 5 个盒子的复习间隔系统，支持盒子升级、降级和调度逻辑
@MainActor
public class LeitnerAlgorithm {
    /// 单例实例
    public static let shared = LeitnerAlgorithm()
    
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// 盒子间隔配置（天数）
    /// 盒子 0：1 天
    /// 盒子 1：3 天
    /// 盒子 2：7 天
    /// 盒子 3：14 天
    /// 盒子 4：30 天
    private let boxIntervals: [Int] = [1, 3, 7, 14, 30]
    
    /// 私有初始化方法（单例模式）
    private init(
        databaseService: DatabaseService = DatabaseService.shared,
        wordRepository: WordRepository? = nil
    ) {
        self.databaseService = databaseService
        self.wordRepository = wordRepository ?? WordRepositoryImpl(databaseService: databaseService)
    }
    
    // MARK: - 盒子间隔配置
    
    /// 获取盒子间隔（天数）
    /// - Parameter boxIndex: 盒子索引（0-4）
    /// - Returns: 盒子间隔（天数）
    public func getBoxInterval(boxIndex: Int) -> Int {
        guard boxIndex >= 0 && boxIndex < boxIntervals.count else {
            // 如果索引超出范围，返回默认值（1 天）
            return 1
        }
        return boxIntervals[boxIndex]
    }
    
    // MARK: - 盒子升级逻辑
    
    /// 升级盒子
    /// - Parameter word: 单词对象
    /// - Returns: 更新后的单词对象
    /// - Throws: DatabaseError 或其他错误
    public func upgradeBox(word: Word) async throws -> Word {
        var updatedWord = word
        
        // 如果 box_index < 4：box_index + 1
        if updatedWord.boxIndex < 4 {
            updatedWord.boxIndex += 1
        }
        // 如果 box_index >= 4：保持不变（最高盒子）
        
        // 计算新的 next_review_time = current_time + box_interval
        let now = Date()
        let interval = getBoxInterval(boxIndex: updatedWord.boxIndex)
        let calendar = Calendar.current
        
        guard let nextReviewDate = calendar.date(byAdding: .day, value: interval, to: now) else {
            throw DatabaseError.updateFailed("计算下次复习时间失败")
        }
        
        updatedWord.nextReviewTime = ISO8601DateFormatter().string(from: nextReviewDate)
        updatedWord.updatedAt = ISO8601DateFormatter().string(from: now)
        
        // 保存到数据库
        try await wordRepository.updateWordReviewInfo(updatedWord)
        
        return updatedWord
    }
    
    // MARK: - 盒子降级逻辑
    
    /// 降级盒子
    /// - Parameter word: 单词对象
    /// - Returns: 更新后的单词对象
    /// - Throws: DatabaseError 或其他错误
    public func downgradeBox(word: Word) async throws -> Word {
        var updatedWord = word
        
        // 如果 box_index > 0：box_index - 1
        if updatedWord.boxIndex > 0 {
            updatedWord.boxIndex -= 1
        }
        // 如果 box_index <= 0：保持不变（最低盒子）
        
        // 计算新的 next_review_time = current_time + box_interval
        let now = Date()
        let interval = getBoxInterval(boxIndex: updatedWord.boxIndex)
        let calendar = Calendar.current
        
        guard let nextReviewDate = calendar.date(byAdding: .day, value: interval, to: now) else {
            throw DatabaseError.updateFailed("计算下次复习时间失败")
        }
        
        updatedWord.nextReviewTime = ISO8601DateFormatter().string(from: nextReviewDate)
        updatedWord.updatedAt = ISO8601DateFormatter().string(from: now)
        
        // 保存到数据库
        try await wordRepository.updateWordReviewInfo(updatedWord)
        
        return updatedWord
    }
    
    // MARK: - 盒子调度逻辑
    
    /// 生成复习队列
    /// - Parameter beforeDate: 截止日期（默认为当前时间）
    /// - Returns: 需要复习的单词数组（按 box_index 排序）
    /// - Throws: DatabaseError 或其他错误
    public func generateReviewQueue(beforeDate: Date = Date()) async throws -> [Word] {
        do {
            // 使用 WordRepository 查询需要复习的单词
            let words = try wordRepository.getWordsForReview(beforeDate: beforeDate)
            
            // 按 box_index 排序（越小越优先）
            let sortedWords = words.sorted { word1, word2 in
                return word1.boxIndex < word2.boxIndex
            }
            
            return sortedWords
        } catch {
            throw DatabaseError.queryFailed("生成复习队列失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 单词更新逻辑
    
    /// 更新单词（根据用户反馈）
    /// - Parameters:
    ///   - word: 单词对象
    ///   - feedback: 用户反馈类型（known/fuzzy/unknown）
    /// - Returns: 更新后的单词对象
    /// - Throws: DatabaseError 或其他错误
    public func updateWordAfterReview(word: Word, feedback: FeedbackType) async throws -> Word {
        var updatedWord: Word
        
        switch feedback {
        case .known:
            // 认识：升级盒子
            updatedWord = try await upgradeBox(word: word)
        case .fuzzy:
            // 模糊：保持当前盒子（不升级也不降级）
            updatedWord = word
            // 更新 next_review_time（使用当前盒子的间隔）
            let now = Date()
            let interval = getBoxInterval(boxIndex: updatedWord.boxIndex)
            let calendar = Calendar.current
            
            if let nextReviewDate = calendar.date(byAdding: .day, value: interval, to: now) {
                updatedWord.nextReviewTime = ISO8601DateFormatter().string(from: nextReviewDate)
                updatedWord.updatedAt = ISO8601DateFormatter().string(from: now)
            }
            
            // 保存到数据库
            try await wordRepository.updateWordReviewInfo(updatedWord)
        case .unknown:
            // 不认识：降级盒子
            updatedWord = try await downgradeBox(word: word)
        }
        
        return updatedWord
    }
}

