//
//  AnyCodable.swift
//  WordApp
//
//  Created by Agent_DataArchitect on 2024-01-15.
//  辅助类型，用于处理 tags 字典中的 Any 类型值（支持 String, Int, Bool）
//

import Foundation

/// 支持多种类型的 Codable 包装类型
/// 用于处理 tags 字典中的值和 tag_schema 中的复杂嵌套结构
/// 支持 String、Int、Bool、Array、Dictionary 类型
public enum AnyCodable: Codable, Equatable {
    case string(String)
    case int(Int)
    case bool(Bool)
    case array([AnyCodable])
    case dictionary([String: AnyCodable])
    
    /// 从 Decoder 解码
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        // 尝试解码为字典
        if let dict = try? container.decode([String: AnyCodable].self) {
            self = .dictionary(dict)
        }
        // 尝试解码为数组
        else if let array = try? container.decode([AnyCodable].self) {
            self = .array(array)
        }
        // 尝试解码为布尔值
        else if let bool = try? container.decode(Bool.self) {
            self = .bool(bool)
        }
        // 尝试解码为整数
        else if let int = try? container.decode(Int.self) {
            self = .int(int)
        }
        // 尝试解码为字符串
        else if let string = try? container.decode(String.self) {
            self = .string(string)
        }
        else {
            throw DecodingError.typeMismatch(
                AnyCodable.self,
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "无法解码为支持的类型（String、Int、Bool、Array、Dictionary）"
                )
            )
        }
    }
    
    /// 编码到 Encoder
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch self {
        case .string(let value):
            try container.encode(value)
        case .int(let value):
            try container.encode(value)
        case .bool(let value):
            try container.encode(value)
        case .array(let value):
            try container.encode(value)
        case .dictionary(let value):
            try container.encode(value)
        }
    }
    
    /// 获取原始值
    public var value: Any {
        switch self {
        case .string(let v): return v
        case .int(let v): return v
        case .bool(let v): return v
        case .array(let v): return v.map { $0.value }
        case .dictionary(let v): return v.mapValues { $0.value }
        }
    }
    
    /// 转换为 String
    public var stringValue: String? {
        if case .string(let value) = self {
            return value
        }
        return nil
    }
    
    /// 转换为 Int
    public var intValue: Int? {
        if case .int(let value) = self {
            return value
        }
        return nil
    }
    
    /// 转换为 Bool
    public var boolValue: Bool? {
        if case .bool(let value) = self {
            return value
        }
        return nil
    }
}

// MARK: - 扩展方法

extension AnyCodable {
    /// 获取字符串值（非可选，用于筛选）
    /// 如果是 int，转换为字符串；如果是 string，直接返回；否则返回空字符串
    public var stringValueForFilter: String {
        switch self {
        case .string(let value):
            return value
        case .int(let value):
            return String(value)
        case .bool(let value):
            return value ? "true" : "false"
        default:
            return ""
        }
    }
}

