//
//  DatabaseImportService.swift
//  WordApp
//
//  Created by Agent_IntegrationEngineer on 2024-01-15.
//  数据库导入服务，支持批量插入、去重、标签关联和冲突处理
//

import Foundation
import SQLite

/// 冲突处理策略
public enum ConflictResolution {
    case update    // 更新已存在的数据
    case skip      // 跳过已存在的数据
}

/// 单词冲突信息
public struct WordConflict: CustomStringConvertible {
    let word: String
    let conflictType: String
    let existingWordId: Int64?
    
    public var description: String {
        if let id = existingWordId {
            return "单词 '\(word)' 已存在（ID: \(id)），冲突类型: \(conflictType)"
        } else {
            return "单词 '\(word)' 冲突，冲突类型: \(conflictType)"
        }
    }
}

/// 导入结果
public struct ImportResult {
    var totalWords: Int
    var successCount: Int
    var failureCount: Int
    var skippedCount: Int
    var updatedCount: Int
    var errors: [ImportError]
    var warnings: [String]
    var conflicts: [WordConflict]
    
    /// 是否成功（没有失败）
    var isSuccess: Bool {
        failureCount == 0
    }
    
    /// 成功率和警告信息摘要
    var summary: String {
        var summary = "导入完成：总计 \(totalWords) 个单词，"
        summary += "成功 \(successCount) 个，"
        if failureCount > 0 {
            summary += "失败 \(failureCount) 个，"
        }
        if skippedCount > 0 {
            summary += "跳过 \(skippedCount) 个，"
        }
        if updatedCount > 0 {
            summary += "更新 \(updatedCount) 个"
        }
        return summary
    }
}

/// 数据库导入服务
/// 负责将解析后的 JSON 数据导入到 SQLite 数据库
public class DatabaseImportService {
    /// 单例实例
    public static let shared = DatabaseImportService()
    
    /// 批量插入大小（每批处理的单词数量）
    public var batchSize: Int = 200
    
    /// 私有初始化（单例模式）
    private init() {}
    
    /// 导入单词到数据库
    /// - Parameters:
    ///   - words: 要导入的单词数组
    ///   - repository: WordRepository 实例
    ///   - conflictResolution: 冲突处理策略（默认：更新）
    ///   - progressCallback: 进度回调（可选）
    /// - Returns: ImportResult 导入结果
    public func importWords(
        words: [Word],
        repository: WordRepository,
        conflictResolution: ConflictResolution = .update,
        progressCallback: ProgressCallback? = nil
    ) -> ImportResult {
        var result = ImportResult(
            totalWords: words.count,
            successCount: 0,
            failureCount: 0,
            skippedCount: 0,
            updatedCount: 0,
            errors: [],
            warnings: [],
            conflicts: []
        )
        
        // 1. 自动标记熟练掌握的单词
        progressCallback?(0.0, "检查熟练掌握词库...")
        let wordsWithMastery = autoMarkMasteredWords(words: words, repository: repository)
        progressCallback?(0.05, "熟练掌握标记完成")
        
        // 2. 内存中去重（相同 word 的单词合并）
        progressCallback?(0.05, "去重处理中...")
        let deduplicatedWords = deduplicateWordsInMemory(words: wordsWithMastery)
        progressCallback?(0.1, "去重完成，剩余 \(deduplicatedWords.count) 个单词")
        
        // 3. 查询数据库中已存在的单词
        progressCallback?(0.15, "查询已存在的单词...")
        let existingWordsMap = queryExistingWords(words: deduplicatedWords, repository: repository)
        progressCallback?(0.2, "查询完成，发现 \(existingWordsMap.count) 个已存在的单词")
        
        // 4. 处理冲突和去重
        progressCallback?(0.25, "处理冲突和去重...")
        let (wordsToInsert, wordsToUpdate, wordsToSkip) = processConflicts(
            words: deduplicatedWords,
            existingWords: existingWordsMap,
            conflictResolution: conflictResolution
        )
        
        result.skippedCount = wordsToSkip.count
        result.updatedCount = wordsToUpdate.count
        
        // 记录冲突信息
        for word in wordsToSkip + wordsToUpdate {
            if let existingWord = existingWordsMap[word.word.lowercased()] {
                result.conflicts.append(WordConflict(
                    word: word.word,
                    conflictType: conflictResolution == .update ? "更新" : "跳过",
                    existingWordId: existingWord.id.map { Int64($0) }
                ))
            }
        }
        
        progressCallback?(0.3, "冲突处理完成，将插入 \(wordsToInsert.count) 个新单词，更新 \(wordsToUpdate.count) 个单词")
        
        // 5. 批量插入新单词
        if !wordsToInsert.isEmpty {
            progressCallback?(0.35, "开始批量插入新单词...")
            let insertResult = batchInsertWords(
                words: wordsToInsert,
                repository: repository,
                progressCallback: { progress, status in
                    // 调整进度范围：0.35 - 0.7
                    let adjustedProgress = 0.35 + progress * 0.35
                    progressCallback?(adjustedProgress, status)
                }
            )
            result.successCount += insertResult.successCount
            result.failureCount += insertResult.failureCount
            result.errors.append(contentsOf: insertResult.errors)
            result.warnings.append(contentsOf: insertResult.warnings)
        }
        
        // 6. 批量更新已存在的单词
        if !wordsToUpdate.isEmpty {
            progressCallback?(0.7, "开始批量更新已存在的单词...")
            let updateResult = batchUpdateWords(
                words: wordsToUpdate,
                existingWords: existingWordsMap,
                repository: repository,
                progressCallback: { progress, status in
                    // 调整进度范围：0.7 - 1.0
                    let adjustedProgress = 0.7 + progress * 0.3
                    progressCallback?(adjustedProgress, status)
                }
            )
            result.successCount += updateResult.successCount
            result.failureCount += updateResult.failureCount
            result.errors.append(contentsOf: updateResult.errors)
            result.warnings.append(contentsOf: updateResult.warnings)
        }
        
        progressCallback?(1.0, result.summary)
        return result
    }
    
    // MARK: - 私有方法：去重
    
    /// 在内存中去重（合并相同 word 的单词）
    /// - Parameter words: 单词数组
    /// - Returns: 去重后的单词数组
    private func deduplicateWordsInMemory(words: [Word]) -> [Word] {
        var wordMap: [String: Word] = [:]
        
        for word in words {
            let key = word.word.lowercased()
            
            if let existingWord = wordMap[key] {
                // 合并单词
                wordMap[key] = mergeWords(existing: existingWord, new: word)
            } else {
                wordMap[key] = word
            }
        }
        
        return Array(wordMap.values)
    }
    
    /// 合并两个单词（保留最高频率，合并标签等）
    /// - Parameters:
    ///   - existing: 已存在的单词
    ///   - new: 新单词
    /// - Returns: 合并后的单词
    private func mergeWords(existing: Word, new: Word) -> Word {
        // 保留最高频率
        let maxFrequency = max(existing.frequency, new.frequency)
        
        // 合并标签
        let mergedTags = mergeTags(existing: existing.tags, new: new.tags)
        
        // 合并 posMeanings（优先使用新数据，如果新数据没有则使用现有数据）
        var mergedPosMeanings: [String: [String]]? = nil
        if let newPosMeanings = new.posMeanings, !newPosMeanings.isEmpty {
            mergedPosMeanings = newPosMeanings
            // 如果现有数据也有 posMeanings，合并它们
            if let existingPosMeanings = existing.posMeanings {
                mergedPosMeanings = existingPosMeanings
                for (pos, meanings) in newPosMeanings {
                    if mergedPosMeanings![pos] != nil {
                        // 合并含义数组（去重）
                        var combined = mergedPosMeanings![pos]!
                        for meaning in meanings {
                            if !combined.contains(meaning) {
                                combined.append(meaning)
                            }
                        }
                        mergedPosMeanings![pos] = combined
                    } else {
                        mergedPosMeanings![pos] = meanings
                    }
                }
            }
        } else if let existingPosMeanings = existing.posMeanings {
            mergedPosMeanings = existingPosMeanings
        }
        
        // 合并其他字段（向后兼容）
        let mergedPos = mergeArrays(existing: existing.pos, new: new.pos)
        let mergedMeanings = mergeArrays(existing: existing.meanings, new: new.meanings)
        let mergedExamples = mergeArrays(existing: existing.examples, new: new.examples)
        
        // 保留音标（优先使用非空的）
        let mergedPhonetic = new.phonetic ?? existing.phonetic
        
        // 掌握状态：如果任一为 true，则保留 true
        let mergedIsMastered = existing.isMastered || new.isMastered
        
        return Word(
            id: existing.id,
            word: existing.word,
            frequency: maxFrequency,
            tags: mergedTags,
            pos: mergedPos,
            meanings: mergedMeanings,
            posMeanings: mergedPosMeanings,
            phonetic: mergedPhonetic,
            examples: mergedExamples,
            isMastered: mergedIsMastered,
            createdAt: existing.createdAt,
            updatedAt: ISO8601DateFormatter().string(from: Date())
        )
    }
    
    /// 合并标签字典
    /// - Parameters:
    ///   - existing: 已存在的标签
    ///   - new: 新标签
    /// - Returns: 合并后的标签字典
    private func mergeTags(existing: [String: [AnyCodable]], new: [String: [AnyCodable]]) -> [String: [AnyCodable]] {
        var merged = existing
        
        for (tagType, newValues) in new {
            if let existingValues = merged[tagType] {
                // 合并数组标签值（去重）
                var combinedValues = existingValues
                for newValue in newValues {
                    if !combinedValues.contains(newValue) {
                        combinedValues.append(newValue)
                    }
                }
                merged[tagType] = combinedValues
            } else {
                merged[tagType] = newValues
            }
        }
        
        return merged
    }
    
    /// 合并数组（去重）
    /// - Parameters:
    ///   - existing: 已存在的数组
    ///   - new: 新数组
    /// - Returns: 合并后的数组
    private func mergeArrays(existing: [String]?, new: [String]?) -> [String]? {
        var result: [String] = []
        
        if let existing = existing {
            result.append(contentsOf: existing)
        }
        
        if let new = new {
            for item in new {
                if !result.contains(item) {
                    result.append(item)
                }
            }
        }
        
        return result.isEmpty ? nil : result
    }
    
    /// 查询数据库中已存在的单词
    /// - Parameters:
    ///   - words: 要查询的单词数组
    ///   - repository: WordRepository 实例
    /// - Returns: 单词字典（key: word.lowercased(), value: Word）
    private func queryExistingWords(words: [Word], repository: WordRepository) -> [String: Word] {
        var existingWordsMap: [String: Word] = [:]
        
        // 使用 DatabaseService 直接查询（更高效）
        let databaseService = DatabaseService.shared
        
        // 批量查询已存在的单词
        let wordKeys = Set(words.map { $0.word.lowercased() })
        
        // 查询所有单词，然后在内存中过滤（对于小数据集更简单）
        // 如果数据量大，可以考虑优化为批量查询
        do {
            let allWords = try databaseService.getAllWords()
            for existingWord in allWords {
                let key = existingWord.word.lowercased()
                if wordKeys.contains(key) {
                    existingWordsMap[key] = existingWord
                }
            }
        } catch {
            // 查询失败，返回空字典
        }
        
        return existingWordsMap
    }
    
    /// 获取熟练掌握词库中的单词集合
    /// - Parameter repository: WordRepository 实例（未使用，保留以保持接口一致性）
    /// - Returns: 熟练掌握单词的集合（小写）
    private func getMasteredWordsSet(repository: WordRepository) -> Set<String> {
        do {
            // 直接使用 DatabaseService 查询，避免 MainActor 隔离问题
            let databaseService = DatabaseService.shared
            let connection = try databaseService.getConnection()
            let words = Table("words")
            let wordCol = Expression<String>("word")
            let isMasteredCol = Expression<Int>("is_mastered")
            
            var masteredWordsSet = Set<String>()
            let query = words.filter(isMasteredCol == 1)
            for row in try connection.prepare(query) {
                let word = row[wordCol].lowercased()
                masteredWordsSet.insert(word)
            }
            return masteredWordsSet
        } catch {
            // 查询失败，返回空集合
            return Set<String>()
        }
    }
    
    /// 自动标记熟练掌握的单词
    /// - Parameters:
    ///   - words: 要处理的单词数组
    ///   - repository: WordRepository 实例
    /// - Returns: 处理后的单词数组（已标记熟练掌握的单词）
    private func autoMarkMasteredWords(words: [Word], repository: WordRepository) -> [Word] {
        let masteredWordsSet = getMasteredWordsSet(repository: repository)
        
        return words.map { word in
            let wordKey = word.word.lowercased()
            // 如果单词在熟练掌握词库中，自动标记为已掌握
            if masteredWordsSet.contains(wordKey) {
                // 创建新的 Word 对象，设置 isMastered = true
                return Word(
                    id: word.id,
                    word: word.word,
                    frequency: word.frequency,
                    tags: word.tags,
                    pos: word.pos,
                    meanings: word.meanings,
                    phonetic: word.phonetic,
                    examples: word.examples,
                    isMastered: true,
                    createdAt: word.createdAt,
                    updatedAt: word.updatedAt,
                    familiarityLevel: word.familiarityLevel,
                    interval: word.interval,
                    easeFactor: word.easeFactor,
                    nextReviewTime: word.nextReviewTime,
                    consecutiveFailures: word.consecutiveFailures,
                    boxIndex: word.boxIndex
                )
            }
            return word
        }
    }
    
    /// 处理冲突
    /// - Parameters:
    ///   - words: 要导入的单词数组
    ///   - existingWords: 已存在的单词字典
    ///   - conflictResolution: 冲突处理策略
    /// - Returns: (要插入的单词, 要更新的单词, 要跳过的单词)
    private func processConflicts(
        words: [Word],
        existingWords: [String: Word],
        conflictResolution: ConflictResolution
    ) -> ([Word], [Word], [Word]) {
        var wordsToInsert: [Word] = []
        var wordsToUpdate: [Word] = []
        var wordsToSkip: [Word] = []
        
        for word in words {
            let key = word.word.lowercased()
            
            if let existingWord = existingWords[key] {
                // 单词已存在
                if conflictResolution == .update {
                    // 合并已存在的单词和新单词
                    let mergedWord = mergeWords(existing: existingWord, new: word)
                    wordsToUpdate.append(mergedWord)
                } else {
                    // 跳过
                    wordsToSkip.append(word)
                }
            } else {
                // 新单词，需要插入
                wordsToInsert.append(word)
            }
        }
        
        return (wordsToInsert, wordsToUpdate, wordsToSkip)
    }
    
    // MARK: - 私有方法：批量操作
    
    /// 批量插入单词
    /// - Parameters:
    ///   - words: 要插入的单词数组
    ///   - repository: WordRepository 实例
    ///   - progressCallback: 进度回调
    /// - Returns: 插入结果统计
    private func batchInsertWords(
        words: [Word],
        repository: WordRepository,
        progressCallback: ProgressCallback?
    ) -> (successCount: Int, failureCount: Int, errors: [ImportError], warnings: [String]) {
        var successCount = 0
        var failureCount = 0
        var errors: [ImportError] = []
        let warnings: [String] = []  // 未使用，改为 let
        
        let batches = words.chunked(into: batchSize)
        let totalBatches = batches.count
        
        for (batchIndex, batch) in batches.enumerated() {
            let progress = Double(batchIndex) / Double(totalBatches)
            progressCallback?(progress, "插入批次 \(batchIndex + 1)/\(totalBatches)（\(batch.count) 个单词）...")
            
            for word in batch {
                do {
                    // 直接使用 DatabaseService 避免 MainActor 隔离问题
                    _ = try DatabaseService.shared.insertWord(word)
                    successCount += 1
                } catch {
                    failureCount += 1
                    errors.append(.decodingError("插入单词 '\(word.word)' 失败: \(error.localizedDescription)"))
                }
            }
        }
        
        progressCallback?(1.0, "批量插入完成")
        return (successCount, failureCount, errors, warnings)
    }
    
    /// 批量更新单词
    /// - Parameters:
    ///   - words: 要更新的单词数组
    ///   - existingWords: 已存在的单词字典
    ///   - repository: WordRepository 实例
    ///   - progressCallback: 进度回调
    /// - Returns: 更新结果统计
    private func batchUpdateWords(
        words: [Word],
        existingWords: [String: Word],
        repository: WordRepository,
        progressCallback: ProgressCallback?
    ) -> (successCount: Int, failureCount: Int, errors: [ImportError], warnings: [String]) {
        var successCount = 0
        var failureCount = 0
        var errors: [ImportError] = []
        var warnings: [String] = []
        
        let batches = words.chunked(into: batchSize)
        let totalBatches = batches.count
        
        for (batchIndex, batch) in batches.enumerated() {
            let progress = Double(batchIndex) / Double(totalBatches)
            progressCallback?(progress, "更新批次 \(batchIndex + 1)/\(totalBatches)（\(batch.count) 个单词）...")
            
            for word in batch {
                do {
                    // 直接使用 DatabaseService 避免 MainActor 隔离问题
                    try DatabaseService.shared.updateWord(word)
                    successCount += 1
                    
                    // 检查是否有字段更新（生成警告）
                    let key = word.word.lowercased()
                    if let existing = existingWords[key] {
                        if word.frequency > existing.frequency {
                            warnings.append("单词 '\(word.word)' 的频率已更新：\(existing.frequency) -> \(word.frequency)")
                        }
                    }
                } catch {
                    failureCount += 1
                    errors.append(.decodingError("更新单词 '\(word.word)' 失败: \(error.localizedDescription)"))
                }
            }
        }
        
        progressCallback?(1.0, "批量更新完成")
        return (successCount, failureCount, errors, warnings)
    }
}

// MARK: - Array Extension

extension Array {
    /// 将数组分块
    /// - Parameter size: 每块的大小
    /// - Returns: 分块后的数组
    func chunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}


