//
//  WordImportService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  单词导入服务，支持按分隔符导入单词列表，验证单词存在性并批量添加到词书
//

import Foundation

/// 单词导入结果
public struct WordImportResult {
    /// 成功添加的单词数量
    public let successCount: Int
    
    /// 失败的单词数量
    public let failureCount: Int
    
    /// 不存在的单词列表
    public let invalidWords: [String]
    
    /// 重复的单词数量
    public let duplicateCount: Int
    
    public init(
        successCount: Int = 0,
        failureCount: Int = 0,
        invalidWords: [String] = [],
        duplicateCount: Int = 0
    ) {
        self.successCount = successCount
        self.failureCount = failureCount
        self.invalidWords = invalidWords
        self.duplicateCount = duplicateCount
    }
}

/// 单词导入服务协议
@MainActor
public protocol WordImportServiceProtocol {
    /// 解析单词列表
    /// - Parameter text: 输入的文本（支持多种分隔符）
    /// - Returns: 单词数组
    func parseWordList(text: String) -> [String]
    
    /// 规范化单词
    /// - Parameter word: 原始单词
    /// - Returns: 规范化后的单词
    func normalizeWord(_ word: String) -> String
    
    /// 验证单词是否存在
    /// - Parameter wordList: 单词列表
    /// - Returns: 验证结果（存在的单词、不存在的单词）
    func validateWords(wordList: [String]) async throws -> (validWords: [String], invalidWords: [String])
    
    /// 去重处理
    /// - Parameter words: 单词数组
    /// - Returns: 去重后的单词数组
    func deduplicateWords(_ words: [String]) -> [String]
    
    /// 导入单词到词书
    /// - Parameters:
    ///   - deckId: 词书 ID
    ///   - text: 输入的文本
    /// - Returns: 导入结果
    func importWordsToDeck(deckId: Int, text: String) async throws -> WordImportResult
}

/// 单词导入服务实现
@MainActor
public class WordImportService: WordImportServiceProtocol, ObservableObject {
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// DeckService 依赖
    private let deckService: DeckService
    
    /// 初始化方法
    /// - Parameters:
    ///   - wordRepository: WordRepository 实例（默认创建新实例）
    ///   - deckService: DeckService 实例（默认创建新实例）
    public init(
        wordRepository: WordRepository? = nil,
        deckService: DeckService? = nil
    ) {
        self.wordRepository = wordRepository ?? WordRepositoryImpl()
        self.deckService = deckService ?? DeckService()
    }
    
    /// 解析单词列表
    /// - Parameter text: 输入的文本（支持多种分隔符）
    /// - Returns: 单词数组
    public func parseWordList(text: String) -> [String] {
        // 支持的分隔符：空格、换行、逗号、分号
        let separators = CharacterSet(charactersIn: " \n,\t;")
        let components = text.components(separatedBy: separators)
        
        // 过滤空字符串并规范化
        return components
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { normalizeWord($0) }
    }
    
    /// 规范化单词
    /// - Parameter word: 原始单词
    /// - Returns: 规范化后的单词
    public func normalizeWord(_ word: String) -> String {
        // 去除前后空格
        var normalized = word.trimmingCharacters(in: .whitespaces)
        
        // 转换为小写
        normalized = normalized.lowercased()
        
        // 去除常见的标点符号（可选，保留连字符）
        let punctuationToRemove = CharacterSet.punctuationCharacters.subtracting(CharacterSet(charactersIn: "-'"))
        normalized = normalized.components(separatedBy: punctuationToRemove).joined()
        
        return normalized
    }
    
    /// 验证单词是否存在
    /// - Parameter wordList: 单词列表
    /// - Returns: 验证结果（存在的单词、不存在的单词）
    public func validateWords(wordList: [String]) async throws -> (validWords: [String], invalidWords: [String]) {
        // 获取所有单词（用于验证）
        let allWords = try await Task {
            try wordRepository.getAllWords()
        }.value
        
        // 创建单词名称到单词对象的映射（小写）
        let wordMap: [String: Word] = Dictionary(uniqueKeysWithValues: allWords.compactMap { word in
            guard let wordText = word.word.lowercased() as String? else { return nil }
            return (wordText, word)
        })
        
        var validWords: [String] = []
        var invalidWords: [String] = []
        
        for word in wordList {
            if wordMap[word] != nil {
                validWords.append(word)
            } else {
                invalidWords.append(word)
            }
        }
        
        return (validWords: validWords, invalidWords: invalidWords)
    }
    
    /// 去重处理
    /// - Parameter words: 单词数组
    /// - Returns: 去重后的单词数组
    public func deduplicateWords(_ words: [String]) -> [String] {
        // 使用 Set 去重，保持顺序
        var seen = Set<String>()
        var result: [String] = []
        
        for word in words {
            if !seen.contains(word) {
                seen.insert(word)
                result.append(word)
            }
        }
        
        return result
    }
    
    /// 导入单词到词书
    /// - Parameters:
    ///   - deckId: 词书 ID
    ///   - text: 输入的文本
    /// - Returns: 导入结果
    public func importWordsToDeck(deckId: Int, text: String) async throws -> WordImportResult {
        // 1. 解析单词列表
        let parsedWords = parseWordList(text: text)
        
        // 2. 去重处理
        let uniqueWords = deduplicateWords(parsedWords)
        let duplicateCount = parsedWords.count - uniqueWords.count
        
        // 3. 验证单词
        let validationResult = try await validateWords(wordList: uniqueWords)
        let validWords = validationResult.validWords
        let invalidWords = validationResult.invalidWords
        
        // 4. 批量添加到词书
        var successCount = 0
        var failureCount = 0
        
        if !validWords.isEmpty {
            // 将单词名称转换为单词 ID
            let allWords = try await Task {
                try wordRepository.getAllWords()
            }.value
            
            let wordMap: [String: Int] = Dictionary(uniqueKeysWithValues: allWords.compactMap { word in
                guard let wordText = word.word.lowercased() as String?,
                      let wordId = word.id else { return nil }
                return (wordText, wordId)
            })
            
            let wordIds = validWords.compactMap { wordMap[$0] }
            
            if !wordIds.isEmpty {
                do {
                    // 检查词书中的现有单词，避免重复添加
                    let existingWords = try await deckService.getDeckWords(deckId: deckId)
                    let existingWordIds = Set(existingWords.compactMap { $0.id })
                    
                    // 过滤掉已存在的单词
                    let newWordIds = wordIds.filter { !existingWordIds.contains($0) }
                    
                    if !newWordIds.isEmpty {
                        try await deckService.addWordsToDeck(deckId: deckId, wordIds: newWordIds)
                        successCount = newWordIds.count
                    } else {
                        // 所有单词都已存在
                        successCount = 0
                    }
                    
                    // 计算失败数量（已存在的单词不算失败）
                    failureCount = wordIds.count - newWordIds.count
                } catch {
                    failureCount = wordIds.count
                    throw error
                }
            }
        }
        
        return WordImportResult(
            successCount: successCount,
            failureCount: failureCount,
            invalidWords: invalidWords,
            duplicateCount: duplicateCount
        )
    }
}

