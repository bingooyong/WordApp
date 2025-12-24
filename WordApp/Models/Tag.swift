//
//  Tag.swift
//  WordApp
//
//  Created by Agent_DataArchitect on 2024-01-15.
//  Tag 结构体，表示标签类型和值的组合
//  用于数据库操作和标签管理
//

import Foundation

/// 标签结构体
/// 表示一个标签类型及其值，用于数据库操作
/// 对应数据库中的 tags 表和 word_tags 表
public struct Tag: Codable, Equatable, Identifiable {
    /// 标签 ID（数据库主键）
    public let id: Int?
    
    /// 标签类型名称（如 "year", "question_type"）
    public let name: String
    
    /// 标签类型标识（与 name 相同，用于查询优化）
    public let type: String
    
    /// 标签类型描述
    public let description: String?
    
    /// 标签值（支持多种类型：String, Int, Bool）
    /// 在数据库中存储为 TEXT，在 Swift 中根据标签类型进行类型转换
    public var value: String
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 标签 ID（可选，用于数据库操作）
    ///   - name: 标签类型名称
    ///   - type: 标签类型标识
    ///   - description: 标签类型描述（可选）
    ///   - value: 标签值（字符串形式）
    public init(id: Int? = nil, name: String, type: String, description: String? = nil, value: String) {
        self.id = id
        self.name = name
        self.type = type
        self.description = description
        self.value = value
    }
    
    /// 从数据库行创建 Tag
    /// - Parameters:
    ///   - tagRow: tags 表的行数据（id, name, type, description）
    ///   - value: word_tags 表的 value 字段
    public init(tagRow: (id: Int, name: String, type: String, description: String?), value: String) {
        self.id = tagRow.id
        self.name = tagRow.name
        self.type = tagRow.type
        self.description = tagRow.description
        self.value = value
    }
}

// MARK: - 辅助方法扩展

extension Tag {
    /// 将标签值转换为整数（适用于 year 标签）
    public var intValue: Int? {
        return Int(value)
    }
    
    /// 将标签值转换为布尔值（适用于 is_high_frequency 标签）
    public var boolValue: Bool? {
        if value.lowercased() == "true" || value == "1" {
            return true
        } else if value.lowercased() == "false" || value == "0" {
            return false
        }
        return nil
    }
    
    /// 将标签值转换为字符串（适用于 question_type, difficulty 标签）
    public var stringValue: String {
        return value
    }
}

// MARK: - 模型验证扩展

extension Tag {
    /// 验证错误类型
    public enum ValidationError: LocalizedError {
        case nameEmpty
        case typeEmpty
        case valueEmpty
        case nameTypeMismatch
        
        public var errorDescription: String? {
            switch self {
            case .nameEmpty:
                return "标签名称不能为空"
            case .typeEmpty:
                return "标签类型不能为空"
            case .valueEmpty:
                return "标签值不能为空"
            case .nameTypeMismatch:
                return "标签名称和类型必须相同"
            }
        }
    }
    
    /// 验证 Tag 对象的数据完整性
    /// - Returns: 如果验证通过返回 true，否则抛出 ValidationError
    /// - Throws: ValidationError 如果验证失败
    public func validate() throws {
        // 验证 name 字段
        guard !name.isEmpty else {
            throw ValidationError.nameEmpty
        }
        
        // 验证 type 字段
        guard !type.isEmpty else {
            throw ValidationError.typeEmpty
        }
        
        // 验证 name 和 type 是否一致（通常应该相同）
        // 注意：这不是强制要求，但通常应该一致
        // 如果需要严格验证，可以取消注释下面的代码
        // guard name == type else {
        //     throw ValidationError.nameTypeMismatch
        // }
        
        // 验证 value 字段
        guard !value.isEmpty else {
            throw ValidationError.valueEmpty
        }
    }
    
    /// 验证 Tag 对象的数据完整性（返回 Bool）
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

