//
//  EnhancedWordSearchService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  增强的单词搜索服务，支持标签筛选、组合筛选和实时搜索
//

import Foundation

/// 增强的单词搜索服务协议
@MainActor
public protocol EnhancedWordSearchServiceProtocol {
    /// 搜索单词（支持文本搜索、标签筛选和掌握程度筛选）
    /// - Parameters:
    ///   - query: 搜索关键词（可选）
    ///   - tags: 标签筛选字典（可选）
    ///   - masteryStatus: 掌握程度筛选（可选）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 或其他错误
    func searchWords(query: String?, tags: [String: [String]]?, masteryStatus: Bool?) async throws -> [Word]
    
    /// 按标签筛选单词
    /// - Parameters:
    ///   - words: 单词数组
    ///   - tags: 标签筛选字典
    /// - Returns: 筛选后的单词数组
    func filterByTags(words: [Word], tags: [String: [String]]) -> [Word]
    
    /// 按掌握程度筛选单词
    /// - Parameters:
    ///   - words: 单词数组
    ///   - isMastered: 是否已掌握（true=已掌握，false=未掌握）
    /// - Returns: 筛选后的单词数组
    func filterByMasteryStatus(words: [Word], isMastered: Bool) -> [Word]
}

/// 增强的单词搜索服务实现
@MainActor
public class EnhancedWordSearchService: EnhancedWordSearchServiceProtocol, ObservableObject {
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// 搜索结果缓存（可选，提升性能）
    private var searchCache: [String: [Word]] = [:]
    private let cacheQueue = DispatchQueue(label: "com.mba.wordapp.searchCache")
    
    /// 初始化方法
    /// - Parameter wordRepository: WordRepository 实例（默认创建新实例）
    public init(wordRepository: WordRepository? = nil) {
        self.wordRepository = wordRepository ?? WordRepositoryImpl()
    }
    
    /// 搜索单词（支持文本搜索、标签筛选和掌握程度筛选）
    /// - Parameters:
    ///   - query: 搜索关键词（可选）
    ///   - tags: 标签筛选字典（可选）
    ///   - masteryStatus: 掌握程度筛选（可选）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 或其他错误
    public func searchWords(query: String?, tags: [String: [String]]?, masteryStatus: Bool?) async throws -> [Word] {
        // 使用 WordRepository 的 searchWordsWithFilters 方法
        return try wordRepository.searchWordsWithFilters(
            query: query,
            tags: tags,
            masteryStatus: masteryStatus
        )
    }
    
    /// 按标签筛选单词
    /// - Parameters:
    ///   - words: 单词数组
    ///   - tags: 标签筛选字典
    /// - Returns: 筛选后的单词数组
    public func filterByTags(words: [Word], tags: [String: [String]]) -> [Word] {
        var result = words
        
        // 按年份筛选
        if let years = tags["year"], !years.isEmpty {
            let yearInts = years.compactMap { Int($0) }
            result = result.filter { word in
                word.tags["year"]?.contains { tagValue in
                    if case .int(let year) = tagValue {
                        return yearInts.contains(year)
                    } else if case .string(let yearStr) = tagValue, let year = Int(yearStr) {
                        return yearInts.contains(year)
                    }
                    return false
                } ?? false
            }
        }
        
        // 按题型筛选
        if let questionTypes = tags["question_type"], !questionTypes.isEmpty {
            result = result.filter { word in
                word.tags["question_type"]?.contains { tagValue in
                    let tagStr = tagValue.stringValueForFilter
                    return questionTypes.contains(tagStr)
                } ?? false
            }
        }
        
        // 按难度筛选（如果支持）
        if let difficulties = tags["difficulty"], !difficulties.isEmpty {
            result = result.filter { word in
                word.tags["difficulty"]?.contains { tagValue in
                    let tagStr = tagValue.stringValueForFilter
                    return difficulties.contains(tagStr)
                } ?? false
            }
        }
        
        return result
    }
    
    /// 按掌握程度筛选单词
    /// - Parameters:
    ///   - words: 单词数组
    ///   - isMastered: 是否已掌握（true=已掌握，false=未掌握）
    /// - Returns: 筛选后的单词数组
    public func filterByMasteryStatus(words: [Word], isMastered: Bool) -> [Word] {
        return words.filter { $0.isMastered == isMastered }
    }
}

// MARK: - AnyCodable 扩展（用于标签值筛选）
// 注意：stringValueForFilter 已在 AnyCodable.swift 中定义，这里不再重复定义

