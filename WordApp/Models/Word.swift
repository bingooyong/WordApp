//
//  Word.swift
//  WordApp
//
//  Created by Agent_DataArchitect on 2024-01-15.
//  Word 结构体，表示单词及其相关信息
//  实现 Codable 协议，支持 JSON 序列化/反序列化
//  对应 JSON 格式规范中的单词对象和数据库中的 words 表
//

import Foundation

/// 单词结构体
/// 表示一个单词及其相关信息，包括词性、释义、音标、例句和标签
/// 完全兼容 Task 1.1 定义的 JSON 格式规范
public struct Word: Codable, Equatable, Identifiable {
    /// 单词 ID（数据库主键，JSON 中不存在）
    public var id: Int?
    
    /// 单词本身（小写）
    /// 对应 JSON 格式规范中的 word 字段（必需）
    public let word: String
    
    /// 单词出现频率（总次数）
    /// 对应 JSON 格式规范中的 frequency 字段（必需）
    public let frequency: Int
    
    /// 标签对象，支持多维度标签
    /// 键为标签类型（String），值为标签值数组（Array<AnyCodable>）
    /// 对应 JSON 格式规范中的 tags 字段（必需）
    /// 示例：["year": [.int(2018), .int(2019)], "question_type": [.string("reading")]]
    public var tags: [String: [AnyCodable]]
    
    /// 词性数组（向后兼容字段，建议使用 posMeanings）
    /// 对应 JSON 格式规范中的 pos 字段（可选）
    /// 示例：["n.", "adj."]
    public var pos: [String]?
    
    /// 中文释义数组（向后兼容字段，建议使用 posMeanings）
    /// 对应 JSON 格式规范中的 meanings 字段（可选）
    /// 示例：["能量", "活力"]
    public var meanings: [String]?
    
    /// 按词性分组的含义字典（推荐使用）
    /// 对应 JSON 格式规范中的 pos_meanings 字段（可选）
    /// 示例：["n.": ["能量", "活力"], "v.": ["使充满活力"]]
    public var posMeanings: [String: [String]]?
    
    /// 音标（支持英式/美式）
    /// 对应 JSON 格式规范中的 phonetic 字段（可选）
    /// 示例："/ˈɛnəd͡ʒi/"
    public var phonetic: String?
    
    /// 例句数组
    /// 对应 JSON 格式规范中的 examples 字段（可选）
    /// 示例：["The energy is important."]
    public var examples: [String]?
    
    /// 熟练掌握标记
    /// 对应 JSON 格式规范中的 is_mastered 字段（必需，默认 false）
    /// 在数据库中存储为 INTEGER (0=false, 1=true)
    public var isMastered: Bool
    
    /// 创建时间（ISO 8601 格式）
    /// 数据库字段，JSON 中不存在
    public var createdAt: String?
    
    /// 更新时间（ISO 8601 格式）
    /// 数据库字段，JSON 中不存在
    public var updatedAt: String?
    
    /// SM-2 算法相关字段
    
    /// 熟悉度等级（0-5，默认 0）
    /// 数据库字段，JSON 中不存在
    public var familiarityLevel: Int
    
    /// 间隔时间（天数，默认 1）
    /// 数据库字段，JSON 中不存在
    public var interval: Int
    
    /// 难度因子（1.3-2.5，默认 2.5）
    /// 数据库字段，JSON 中不存在
    public var easeFactor: Double
    
    /// 下次复习时间（ISO 8601 格式，可选）
    /// 数据库字段，JSON 中不存在
    public var nextReviewTime: String?
    
    /// 连续失败次数（默认 0）
    /// 数据库字段，JSON 中不存在
    public var consecutiveFailures: Int
    
    /// Leitner 盒子索引（0-4，默认 0）
    /// 数据库字段，JSON 中不存在
    public var boxIndex: Int
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 单词 ID（可选，用于数据库操作）
    ///   - word: 单词本身
    ///   - frequency: 单词出现频率
    ///   - tags: 标签对象
    ///   - pos: 词性数组（可选）
    ///   - meanings: 中文释义数组（可选）
    ///   - phonetic: 音标（可选）
    ///   - examples: 例句数组（可选）
    ///   - isMastered: 熟练掌握标记（默认 false）
    ///   - createdAt: 创建时间（可选）
    ///   - updatedAt: 更新时间（可选）
    ///   - familiarityLevel: 熟悉度等级（默认 0）
    ///   - interval: 间隔时间（默认 1）
    ///   - easeFactor: 难度因子（默认 2.5）
    ///   - nextReviewTime: 下次复习时间（可选）
    ///   - consecutiveFailures: 连续失败次数（默认 0）
    ///   - boxIndex: Leitner 盒子索引（默认 0）
    public init(
        id: Int? = nil,
        word: String,
        frequency: Int,
        tags: [String: [AnyCodable]],
        pos: [String]? = nil,
        meanings: [String]? = nil,
        posMeanings: [String: [String]]? = nil,
        phonetic: String? = nil,
        examples: [String]? = nil,
        isMastered: Bool = false,
        createdAt: String? = nil,
        updatedAt: String? = nil,
        familiarityLevel: Int = 0,
        interval: Int = 1,
        easeFactor: Double = 2.5,
        nextReviewTime: String? = nil,
        consecutiveFailures: Int = 0,
        boxIndex: Int = 0
    ) {
        self.id = id
        self.word = word
        self.frequency = frequency
        self.tags = tags
        self.pos = pos
        self.meanings = meanings
        self.posMeanings = posMeanings
        self.phonetic = phonetic
        self.examples = examples
        self.isMastered = isMastered
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.familiarityLevel = familiarityLevel
        self.interval = interval
        self.easeFactor = easeFactor
        self.nextReviewTime = nextReviewTime
        self.consecutiveFailures = consecutiveFailures
        self.boxIndex = boxIndex
    }
}

// MARK: - Codable 实现

extension Word {
    /// 自定义 CodingKeys，处理 JSON 字段名与 Swift 属性名的映射
    private enum CodingKeys: String, CodingKey {
        case id
        case word
        case frequency
        case tags
        case pos
        case meanings
        case posMeanings = "pos_meanings"
        case phonetic
        case examples
        case isMastered = "is_mastered"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    /// 从 Decoder 解码（自定义实现以处理 tags 字典中的复杂类型）
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // 解码必需字段
        id = try container.decodeIfPresent(Int.self, forKey: .id)
        word = try container.decode(String.self, forKey: .word)
        frequency = try container.decode(Int.self, forKey: .frequency)
        isMastered = try container.decodeIfPresent(Bool.self, forKey: .isMastered) ?? false
        
        // 解码可选字段
        pos = try container.decodeIfPresent([String].self, forKey: .pos)
        meanings = try container.decodeIfPresent([String].self, forKey: .meanings)
        posMeanings = try container.decodeIfPresent([String: [String]].self, forKey: .posMeanings)
        phonetic = try container.decodeIfPresent(String.self, forKey: .phonetic)
        examples = try container.decodeIfPresent([String].self, forKey: .examples)
        createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        updatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt)
        
        // 如果存在 posMeanings，自动填充 pos 和 meanings（向后兼容）
        if let posMeanings = posMeanings {
            // 填充 pos 数组
            if pos == nil {
                pos = Array(posMeanings.keys).sorted()
            }
            // 填充 meanings 数组（合并所有词性的含义）
            if meanings == nil {
                var allMeanings: [String] = []
                for meaningsList in posMeanings.values {
                    allMeanings.append(contentsOf: meaningsList)
                }
                meanings = Array(Set(allMeanings)) // 去重
            }
        }
        
        // 解码 tags 字典（需要特殊处理，因为值可能是数组或布尔值）
        let tagsContainer = try container.nestedContainer(keyedBy: DynamicCodingKeys.self, forKey: .tags)
        var tagsDict: [String: [AnyCodable]] = [:]
        
        for key in tagsContainer.allKeys {
            // 尝试解码为数组
            if let array = try? tagsContainer.decode([AnyCodable].self, forKey: key) {
                tagsDict[key.stringValue] = array
            }
            // 尝试解码为布尔值（is_high_frequency）
            else if let bool = try? tagsContainer.decode(Bool.self, forKey: key) {
                tagsDict[key.stringValue] = [.bool(bool)]
            }
            // 尝试解码为整数（单个年份值，虽然规范中是数组，但兼容处理）
            else if let int = try? tagsContainer.decode(Int.self, forKey: key) {
                tagsDict[key.stringValue] = [.int(int)]
            }
            // 尝试解码为字符串（单个值，虽然规范中是数组，但兼容处理）
            else if let string = try? tagsContainer.decode(String.self, forKey: key) {
                tagsDict[key.stringValue] = [.string(string)]
            }
        }
        
        self.tags = tagsDict
        
        // 初始化 SM-2 和 Leitner 相关字段（使用默认值，因为 JSON 中不存在这些字段）
        self.familiarityLevel = 0
        self.interval = 1
        self.easeFactor = 2.5
        self.nextReviewTime = nil
        self.consecutiveFailures = 0
        self.boxIndex = 0
    }
    
    /// 编码到 Encoder（自定义实现以确保 JSON 输出正确）
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        // 编码字段（id, createdAt, updatedAt 仅在数据库操作时使用，JSON 中不包含）
        try container.encode(word, forKey: .word)
        try container.encode(frequency, forKey: .frequency)
        try container.encode(isMastered, forKey: .isMastered)
        
        if let pos = pos {
            try container.encode(pos, forKey: .pos)
        }
        if let meanings = meanings {
            try container.encode(meanings, forKey: .meanings)
        }
        if let posMeanings = posMeanings {
            try container.encode(posMeanings, forKey: .posMeanings)
        }
        if let phonetic = phonetic {
            try container.encode(phonetic, forKey: .phonetic)
        }
        if let examples = examples {
            try container.encode(examples, forKey: .examples)
        }
        
        // 编码 tags 字典
        var tagsContainer = container.nestedContainer(keyedBy: DynamicCodingKeys.self, forKey: .tags)
        
        for (key, values) in tags {
            let codingKey = DynamicCodingKeys(stringValue: key)!
            
            // 如果只有一个值且是布尔值，直接编码为布尔值（is_high_frequency）
            if values.count == 1, case .bool(let boolValue) = values[0] {
                try tagsContainer.encode(boolValue, forKey: codingKey)
            }
            // 否则编码为数组
            else {
                try tagsContainer.encode(values, forKey: codingKey)
            }
        }
    }
}

// MARK: - 动态 CodingKeys（用于处理 tags 字典中的动态键）

private struct DynamicCodingKeys: CodingKey {
    var stringValue: String
    var intValue: Int?
    
    init?(stringValue: String) {
        self.stringValue = stringValue
    }
    
    init?(intValue: Int) {
        return nil
    }
}

// MARK: - 数据库操作辅助方法扩展

extension Word {
    /// 从数据库行创建 Word
    /// - Parameters:
    ///   - row: 数据库行数据（包含 words 表的所有字段）
    ///   - tags: 该单词的标签列表（从 word_tags 表关联查询得到）
    public init?(fromDatabaseRow row: [String: Any], tags: [Tag] = []) {
        guard let word = row["word"] as? String,
              let frequency = row["frequency"] as? Int else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.word = word
        self.frequency = frequency
        self.isMastered = (row["is_mastered"] as? Int ?? 0) == 1
        self.createdAt = row["created_at"] as? String
        self.updatedAt = row["updated_at"] as? String
        
        // SM-2 算法相关字段
        self.familiarityLevel = row["familiarity_level"] as? Int ?? 0
        self.interval = row["interval"] as? Int ?? 1
        self.easeFactor = row["ease_factor"] as? Double ?? 2.5
        self.nextReviewTime = row["next_review_time"] as? String
        self.consecutiveFailures = row["consecutive_failures"] as? Int ?? 0
        
        // Leitner 系统相关字段
        self.boxIndex = row["box_index"] as? Int ?? 0
        
        // 解析 JSON 字符串字段
        if let posJson = row["pos"] as? String, let data = posJson.data(using: .utf8) {
            self.pos = try? JSONDecoder().decode([String].self, from: data)
        }
        
        if let meaningsJson = row["meanings"] as? String, let data = meaningsJson.data(using: .utf8) {
            self.meanings = try? JSONDecoder().decode([String].self, from: data)
        }
        
        // 解析 pos_meanings 字段（优先使用）
        if let posMeaningsJson = row["pos_meanings"] as? String, let data = posMeaningsJson.data(using: .utf8) {
            self.posMeanings = try? JSONDecoder().decode([String: [String]].self, from: data)
            // 如果存在 posMeanings，自动填充 pos 和 meanings（向后兼容）
            if let posMeanings = self.posMeanings {
                if self.pos == nil {
                    self.pos = Array(posMeanings.keys).sorted()
                }
                if self.meanings == nil {
                    var allMeanings: [String] = []
                    for meaningsList in posMeanings.values {
                        allMeanings.append(contentsOf: meaningsList)
                    }
                    self.meanings = Array(Set(allMeanings)) // 去重
                }
            }
        }
        
        if let examplesJson = row["examples"] as? String, let data = examplesJson.data(using: .utf8) {
            self.examples = try? JSONDecoder().decode([String].self, from: data)
        }
        
        self.phonetic = row["phonetic"] as? String
        
        // 将标签列表转换为 tags 字典
        var tagsDict: [String: [AnyCodable]] = [:]
        for tag in tags {
            if tagsDict[tag.type] == nil {
                tagsDict[tag.type] = []
            }
            
            // 根据标签类型和值类型添加 AnyCodable
            if let intValue = tag.intValue {
                tagsDict[tag.type]?.append(.int(intValue))
            } else if let boolValue = tag.boolValue {
                tagsDict[tag.type]?.append(.bool(boolValue))
            } else {
                tagsDict[tag.type]?.append(.string(tag.stringValue))
            }
        }
        
        self.tags = tagsDict
    }
    
    /// 将 Word 转换为数据库行数据
    /// - Returns: 数据库行字典
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [:]
        
        if let id = id {
            row["id"] = id
        }
        row["word"] = word
        row["frequency"] = frequency
        row["is_mastered"] = isMastered ? 1 : 0
        row["created_at"] = createdAt ?? ISO8601DateFormatter().string(from: Date())
        row["updated_at"] = updatedAt ?? ISO8601DateFormatter().string(from: Date())
        
        // 将数组字段序列化为 JSON 字符串
        if let pos = pos, let data = try? JSONEncoder().encode(pos) {
            row["pos"] = String(data: data, encoding: .utf8)
        }
        
        if let meanings = meanings, let data = try? JSONEncoder().encode(meanings) {
            row["meanings"] = String(data: data, encoding: .utf8)
        }
        
        // 存储 pos_meanings 字段（优先）
        if let posMeanings = posMeanings, let data = try? JSONEncoder().encode(posMeanings) {
            row["pos_meanings"] = String(data: data, encoding: .utf8)
        }
        
        if let examples = examples, let data = try? JSONEncoder().encode(examples) {
            row["examples"] = String(data: data, encoding: .utf8)
        }
        
        if let phonetic = phonetic {
            row["phonetic"] = phonetic
        }
        
        // SM-2 算法相关字段
        row["familiarity_level"] = familiarityLevel
        row["interval"] = interval
        row["ease_factor"] = easeFactor
        if let nextReviewTime = nextReviewTime {
            row["next_review_time"] = nextReviewTime
        }
        row["consecutive_failures"] = consecutiveFailures
        
        // Leitner 系统相关字段
        row["box_index"] = boxIndex
        
        return row
    }
}

// MARK: - 模型验证扩展

extension Word {
    /// 验证错误类型
    public enum ValidationError: LocalizedError {
        case wordEmpty
        case wordNotLowercase
        case wordContainsNonLetters
        case frequencyInvalid
        case tagsEmpty
        case tagsInvalidFormat
        case posInvalidFormat
        case meaningsInvalidFormat
        case examplesInvalidFormat
        
        public var errorDescription: String? {
            switch self {
            case .wordEmpty:
                return "单词不能为空"
            case .wordNotLowercase:
                return "单词必须是小写"
            case .wordContainsNonLetters:
                return "单词只能包含字母（a-z）"
            case .frequencyInvalid:
                return "频率必须是正整数（≥ 1）"
            case .tagsEmpty:
                return "标签对象不能为空"
            case .tagsInvalidFormat:
                return "标签格式无效"
            case .posInvalidFormat:
                return "词性数组格式无效"
            case .meaningsInvalidFormat:
                return "中文释义数组格式无效"
            case .examplesInvalidFormat:
                return "例句数组格式无效"
            }
        }
    }
    
    /// 验证 Word 对象的数据完整性
    /// - Returns: 如果验证通过返回 true，否则抛出 ValidationError
    /// - Throws: ValidationError 如果验证失败
    public func validate() throws {
        // 验证 word 字段
        guard !word.isEmpty else {
            throw ValidationError.wordEmpty
        }
        
        guard word == word.lowercased() else {
            throw ValidationError.wordNotLowercase
        }
        
        guard word.allSatisfy({ $0.isLetter }) else {
            throw ValidationError.wordContainsNonLetters
        }
        
        // 验证 frequency 字段
        guard frequency >= 1 else {
            throw ValidationError.frequencyInvalid
        }
        
        // 验证 tags 字段
        guard !tags.isEmpty else {
            throw ValidationError.tagsEmpty
        }
        
        // 验证 tags 字典的格式
        for (tagType, tagValues) in tags {
            guard !tagType.isEmpty else {
                throw ValidationError.tagsInvalidFormat
            }
            
            // tagValues 应该是数组，可以为空数组
            // 这里只检查类型，不检查内容（因为内容验证在标签层面）
        }
        
        // 验证 pos 数组（如果存在）
        if let pos = pos {
            for p in pos {
                guard !p.isEmpty else {
                    throw ValidationError.posInvalidFormat
                }
            }
        }
        
        // 验证 meanings 数组（如果存在）
        if let meanings = meanings {
            for meaning in meanings {
                guard !meaning.isEmpty else {
                    throw ValidationError.meaningsInvalidFormat
                }
            }
        }
        
        // 验证 examples 数组（如果存在）
        if let examples = examples {
            for example in examples {
                guard !example.isEmpty else {
                    throw ValidationError.examplesInvalidFormat
                }
            }
        }
    }
    
    /// 验证 Word 对象的数据完整性（返回 Bool）
    /// - Returns: 如果验证通过返回 true，否则返回 false
    public func isValid() -> Bool {
        do {
            try validate()
            return true
        } catch {
            return false
        }
    }
}

