//
//  WordListViewModel.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  单词列表视图模型，处理排序、分组、分页逻辑
//

import Foundation
import SwiftUI

/// 排序方式枚举
public enum WordSortOption: String, CaseIterable, CustomStringConvertible {
    case frequency = "高频优先"
    case familiarity = "生词优先"
    case alphabetical = "字母顺序"
    case timeline = "最近添加"
    
    public var description: String {
        return rawValue
    }
    
    /// 排序图标
    public var icon: String {
        switch self {
        case .frequency:
            return "flame.fill"
        case .familiarity:
            return "star.fill"
        case .alphabetical:
            return "textformat.abc"
        case .timeline:
            return "clock.fill"
        }
    }
}

/// 单词分组
public struct WordGroup: Identifiable, Equatable {
    public let id: String
    let title: String
    let words: [Word]
    
    public init(id: String, title: String, words: [Word]) {
        self.id = id
        self.title = title
        self.words = words
    }
    
    public static func == (lhs: WordGroup, rhs: WordGroup) -> Bool {
        lhs.id == rhs.id && lhs.title == rhs.title && lhs.words.count == rhs.words.count
    }
}

/// 单词列表统计信息
public struct WordListStatistics {
    let totalCount: Int
    let highFrequencyCount: Int  // 频率 > 5
    let masteredCount: Int
    let masteredPercentage: Double
    
    public init(totalCount: Int, highFrequencyCount: Int, masteredCount: Int) {
        self.totalCount = totalCount
        self.highFrequencyCount = highFrequencyCount
        self.masteredCount = masteredCount
        self.masteredPercentage = totalCount > 0 ? Double(masteredCount) / Double(totalCount) * 100 : 0
    }
}

/// 单词列表视图模型
@MainActor
public class WordListViewModel: ObservableObject {
    /// 原始单词列表
    @Published var allWords: [Word] = []
    
    /// 排序方式
    @Published var sortOption: WordSortOption = .frequency
    
    /// 当前加载的单词数量（用于无限滚动）
    @Published var loadedCount: Int = 50
    
    /// 批次大小
    let batchSize: Int = 50
    
    /// 初始化
    public init() {}
    
    /// 设置单词列表
    func setWords(_ words: [Word]) {
        allWords = words
        loadedCount = min(batchSize, words.count)
    }
    
    /// 加载更多单词（无限滚动）
    func loadMore() {
        let sortedWords = getSortedWords()
        if loadedCount < sortedWords.count {
            loadedCount = min(loadedCount + batchSize, sortedWords.count)
        }
    }
    
    /// 重置加载数量
    func resetLoadedCount() {
        loadedCount = min(batchSize, allWords.count)
    }
    
    /// 获取排序后的单词列表
    func getSortedWords() -> [Word] {
        switch sortOption {
        case .frequency:
            // 高频优先：按频率降序，然后按掌握程度升序（未掌握在前）
            return allWords.sorted { word1, word2 in
                if word1.frequency != word2.frequency {
                    return word1.frequency > word2.frequency
                }
                // 频率相同时，未掌握的在前
                if word1.isMastered != word2.isMastered {
                    return !word1.isMastered && word2.isMastered
                }
                return word1.word < word2.word
            }
        case .familiarity:
            // 生词优先：按掌握程度升序（未掌握在前），然后按频率降序
            return allWords.sorted { word1, word2 in
                if word1.isMastered != word2.isMastered {
                    return !word1.isMastered && word2.isMastered
                }
                // 掌握程度相同时，频率高的在前
                if word1.frequency != word2.frequency {
                    return word1.frequency > word2.frequency
                }
                return word1.word < word2.word
            }
        case .alphabetical:
            // 字母顺序：A-Z
            return allWords.sorted { word1, word2 in
                word1.word.lowercased() < word2.word.lowercased()
            }
        case .timeline:
            // 最近添加：按创建时间降序（需要从数据库获取，这里暂时按 ID 降序）
            return allWords.sorted { word1, word2 in
                (word1.id ?? 0) > (word2.id ?? 0)
            }
        }
    }
    
    /// 获取分组后的单词列表
    func getGroupedWords() -> [WordGroup] {
        let sortedWords = getSortedWords()
        let displayedWords = Array(sortedWords.prefix(loadedCount))
        
        switch sortOption {
        case .frequency:
            return groupByFrequency(displayedWords)
        case .alphabetical:
            return groupByAlphabet(displayedWords)
        default:
            // 其他排序方式不分组
            return [WordGroup(id: "all", title: "全部", words: displayedWords)]
        }
    }
    
    /// 按频率分组
    private func groupByFrequency(_ words: [Word]) -> [WordGroup] {
        var groups: [WordGroup] = []
        
        let coreWords = words.filter { $0.frequency > 5 }
        let highFreqWords = words.filter { $0.frequency >= 2 && $0.frequency <= 5 }
        let normalWords = words.filter { $0.frequency < 2 }
        
        if !coreWords.isEmpty {
            groups.append(WordGroup(id: "core", title: "核心词汇 (频率 > 5)", words: coreWords))
        }
        if !highFreqWords.isEmpty {
            groups.append(WordGroup(id: "high", title: "高频词汇 (频率 2-5)", words: highFreqWords))
        }
        if !normalWords.isEmpty {
            groups.append(WordGroup(id: "normal", title: "普通词汇", words: normalWords))
        }
        
        return groups
    }
    
    /// 按字母分组
    private func groupByAlphabet(_ words: [Word]) -> [WordGroup] {
        var groups: [String: [Word]] = [:]
        
        for word in words {
            let firstLetter = String(word.word.prefix(1)).uppercased()
            if groups[firstLetter] == nil {
                groups[firstLetter] = []
            }
            groups[firstLetter]?.append(word)
        }
        
        return groups.keys.sorted().map { letter in
            WordGroup(id: letter, title: letter, words: groups[letter] ?? [])
        }
    }
    
    /// 获取统计信息
    func getStatistics() -> WordListStatistics {
        let sortedWords = getSortedWords()
        let highFrequencyCount = sortedWords.filter { $0.frequency > 5 }.count
        let masteredCount = sortedWords.filter { $0.isMastered }.count
        
        return WordListStatistics(
            totalCount: sortedWords.count,
            highFrequencyCount: highFrequencyCount,
            masteredCount: masteredCount
        )
    }
    
    /// 获取字母索引（用于快速导航）
    func getAlphabetIndex() -> [String] {
        guard sortOption == .alphabetical else { return [] }
        
        let sortedWords = getSortedWords()
        let firstLetters = Set(sortedWords.map { String($0.word.prefix(1)).uppercased() })
        return Array(firstLetters).sorted()
    }
    
    /// 滚动到指定字母
    func scrollToLetter(_ letter: String) -> String {
        return letter
    }
    
    /// 检查是否还有更多数据
    func hasMore() -> Bool {
        let sortedWords = getSortedWords()
        return loadedCount < sortedWords.count
    }
}

