//
//  JSONImportService.swift
//  WordApp
//
//  Created by Agent_IntegrationEngineer on 2024-01-15.
//  JSON 文件解析服务，支持从符合 JSON 数据格式规范的 JSON 文件中读取和解析单词数据
//  规范文档：docs/data_format_specification.md
//  与 Phase 2 数据生成脚本（json_generator.py）使用相同的规范
//

import Foundation

/// 导入错误类型
public enum ImportError: LocalizedError {
    case fileNotFound(String)
    case fileReadFailed(String)
    case invalidEncoding
    case jsonParseFailed(String)
    case invalidFormat(String)
    case validationFailed([ValidationError])
    case decodingError(String)
    
    public var errorDescription: String? {
        switch self {
        case .fileNotFound(let path):
            return "文件未找到: \(path)"
        case .fileReadFailed(let reason):
            return "文件读取失败: \(reason)"
        case .invalidEncoding:
            return "文件编码无效，请确保文件使用 UTF-8 编码"
        case .jsonParseFailed(let reason):
            return "JSON 解析失败: \(reason)"
        case .invalidFormat(let reason):
            return "格式错误: \(reason)"
        case .validationFailed(let errors):
            let errorMessages = errors.map { $0.description }.joined(separator: "\n")
            return "数据验证失败:\n\(errorMessages)"
        case .decodingError(let reason):
            return "解码错误: \(reason)"
        }
    }
}

/// 验证错误
public struct ValidationError: CustomStringConvertible {
    let word: String?
    let field: String?
    let message: String
    
    public var description: String {
        if let word = word, let field = field {
            return "单词 '\(word)' 的字段 '\(field)': \(message)"
        } else if let word = word {
            return "单词 '\(word)': \(message)"
        } else {
            return message
        }
    }
}

/// 进度回调类型
/// - Parameters:
///   - progress: 进度百分比（0.0-1.0）
///   - status: 当前状态描述
public typealias ProgressCallback = (Double, String) -> Void

/// JSON 导入数据结构
struct WordImportData: Codable {
    let words: [Word]
    let metadata: Metadata
}

/// Metadata 结构
struct Metadata: Codable {
    let generated_at: String
    let total_words: Int
    let tag_schema: [String: AnyCodable]?
    
    /// 自定义 CodingKeys，明确指定 JSON 键名
    /// 使用下划线格式，与 JSON 文件中的键名完全匹配
    enum CodingKeys: String, CodingKey {
        case generated_at
        case total_words
        case tag_schema
    }
}

/// JSON 导入服务
/// 负责从 JSON 文件中读取和解析单词数据
/// 
/// 遵循的规范：
/// - 规范文档：docs/data_format_specification.md
/// - 与 Phase 2 数据生成脚本（json_generator.py）使用相同的规范
/// - 支持 JSON 根结构：words 数组 + metadata 对象
/// - 支持单词对象的所有必需字段和可选字段
/// - 支持标签体系和 tag_schema 定义
public class JSONImportService {
    /// 单例实例
    public static let shared = JSONImportService()
    
    /// 私有初始化（单例模式）
    private init() {}
    
    /// 从文件路径导入 JSON 数据
    /// - Parameters:
    ///   - filePath: JSON 文件路径
    ///   - progressCallback: 进度回调（可选）
    /// - Returns: Result<[Word], ImportError>，成功时返回 Word 数组，失败时返回错误
    public func importFromFile(
        filePath: String,
        progressCallback: ProgressCallback? = nil
    ) -> Result<[Word], ImportError> {
        // 1. 读取文件
        progressCallback?(0.0, "读取文件中...")
        guard let fileData = readFile(atPath: filePath) else {
            return .failure(.fileNotFound(filePath))
        }
        
        let fileSize = fileData.count
        progressCallback?(0.1, "文件读取完成 (\(fileSize) 字节)")
        
        // 2. 解析 JSON
        progressCallback?(0.2, "解析 JSON...")
        let parseResult = parseJSON(data: fileData, progressCallback: progressCallback)
        
        switch parseResult {
        case .success(let words):
            progressCallback?(1.0, "导入完成，共 \(words.count) 个单词")
            return .success(words)
        case .failure(let error):
            return .failure(error)
        }
    }
    
    /// 从 URL 导入 JSON 数据
    /// - Parameters:
    ///   - url: JSON 文件 URL
    ///   - progressCallback: 进度回调（可选）
    /// - Returns: Result<[Word], ImportError>，成功时返回 Word 数组，失败时返回错误
    public func importFromURL(
        url: URL,
        progressCallback: ProgressCallback? = nil
    ) -> Result<[Word], ImportError> {
        return importFromFile(filePath: url.path, progressCallback: progressCallback)
    }
    
    /// 从 Data 导入 JSON 数据
    /// - Parameters:
    ///   - data: JSON 数据
    ///   - progressCallback: 进度回调（可选）
    /// - Returns: Result<[Word], ImportError>，成功时返回 Word 数组，失败时返回错误
    public func importFromData(
        data: Data,
        progressCallback: ProgressCallback? = nil
    ) -> Result<[Word], ImportError> {
        progressCallback?(0.2, "解析 JSON...")
        return parseJSON(data: data, progressCallback: progressCallback)
    }
    
    // MARK: - 私有方法
    
    /// 读取文件
    /// - Parameter filePath: 文件路径
    /// - Returns: 文件数据，如果读取失败返回 nil
    private func readFile(atPath filePath: String) -> Data? {
        guard FileManager.default.fileExists(atPath: filePath) else {
            return nil
        }
        
        guard let data = FileManager.default.contents(atPath: filePath) else {
            return nil
        }
        
        return data
    }
    
    /// 解析 JSON 数据
    /// - Parameters:
    ///   - data: JSON 数据
    ///   - progressCallback: 进度回调
    /// - Returns: Result<[Word], ImportError>
    private func parseJSON(
        data: Data,
        progressCallback: ProgressCallback?
    ) -> Result<[Word], ImportError> {
        // 检查数据是否为空
        guard !data.isEmpty else {
            return .failure(.invalidFormat("JSON 数据为空"))
        }
        
        // 尝试解码 JSON
        // 注意：不使用 .convertFromSnakeCase，因为 Metadata 和 WordImportData 的 CodingKeys 已明确指定 JSON 键名
        let decoder = JSONDecoder()
        
        do {
            // 解码为 WordImportData
            progressCallback?(0.3, "解码 JSON 数据...")
            let importData = try decoder.decode(WordImportData.self, from: data)
            
            // 验证格式
            progressCallback?(0.5, "验证数据格式...")
            if let formatError = validateFormat(importData: importData) {
                return .failure(formatError)
            }
            
            // 验证数据
            progressCallback?(0.6, "验证数据内容...")
            let validationResult = validateWords(words: importData.words, progressCallback: progressCallback)
            
            if !validationResult.isEmpty {
                return .failure(.validationFailed(validationResult))
            }
            
            // 返回成功
            progressCallback?(0.9, "数据验证通过")
            return .success(importData.words)
            
        } catch let error as DecodingError {
            // 处理解码错误
            return .failure(.decodingError(formatDecodingError(error)))
        } catch {
            // 处理其他错误
            return .failure(.jsonParseFailed(error.localizedDescription))
        }
    }
    
    /// 验证 JSON 格式
    /// - Parameter importData: 导入的数据
    /// - Returns: 如果格式无效返回错误，否则返回 nil
    private func validateFormat(importData: WordImportData) -> ImportError? {
        // 检查 words 是否为数组（已经在解码时检查）
        // 检查 metadata 是否包含必需字段
        if importData.metadata.generated_at.isEmpty {
            return .invalidFormat("metadata.generated_at 字段不能为空")
        }
        
        if importData.metadata.total_words < 0 {
            return .invalidFormat("metadata.total_words 必须大于等于 0")
        }
        
        // 检查 words 数量是否与 metadata 中的 total_words 一致
        if importData.words.count != importData.metadata.total_words {
            return .invalidFormat(
                "words 数组长度 (\(importData.words.count)) 与 metadata.total_words (\(importData.metadata.total_words)) 不一致"
            )
        }
        
        return nil
    }
    
    /// 验证单词数据
    /// - Parameters:
    ///   - words: 单词数组
    ///   - progressCallback: 进度回调
    /// - Returns: 验证错误数组，如果验证通过返回空数组
    private func validateWords(
        words: [Word],
        progressCallback: ProgressCallback?
    ) -> [ValidationError] {
        var errors: [ValidationError] = []
        let totalWords = words.count
        
        for (index, word) in words.enumerated() {
            // 更新进度
            let progress = 0.6 + (Double(index) / Double(totalWords)) * 0.3
            progressCallback?(progress, "验证单词 \(index + 1)/\(totalWords): \(word.word)")
            
            // 使用 Word.validate() 方法验证
            do {
                try word.validate()
            } catch let validationError as Word.ValidationError {
                errors.append(ValidationError(
                    word: word.word,
                    field: nil,
                    message: validationError.localizedDescription
                ))
            } catch {
                errors.append(ValidationError(
                    word: word.word,
                    field: nil,
                    message: error.localizedDescription
                ))
            }
        }
        
        return errors
    }
    
    /// 格式化解码错误信息
    /// - Parameter error: DecodingError
    /// - Returns: 友好的错误信息
    private func formatDecodingError(_ error: DecodingError) -> String {
        switch error {
        case .typeMismatch(let type, let context):
            let path = context.codingPath.map { $0.stringValue }.joined(separator: ".")
            return "类型不匹配: 期望 \(type)，路径: \(path)"
            
        case .valueNotFound(let type, let context):
            let path = context.codingPath.map { $0.stringValue }.joined(separator: ".")
            return "值未找到: 期望 \(type)，路径: \(path)"
            
        case .keyNotFound(let key, let context):
            let path = context.codingPath.map { $0.stringValue }.joined(separator: ".")
            return "键未找到: '\(key.stringValue)'，路径: \(path)"
            
        case .dataCorrupted(let context):
            let path = context.codingPath.map { $0.stringValue }.joined(separator: ".")
            let description = context.debugDescription
            return "数据损坏: \(description)，路径: \(path)"
            
        @unknown default:
            return "未知解码错误: \(error.localizedDescription)"
        }
    }
}

