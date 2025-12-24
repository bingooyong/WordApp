//
//  TagTypes.swift
//  WordApp
//
//  Created by Agent_DataArchitect on 2024-01-15.
//  标签类型枚举定义，支持 Codable 协议
//

import Foundation

/// 题型枚举
/// 对应 JSON 格式规范中的 question_type 标签类型
public enum QuestionType: String, Codable, CaseIterable {
    case reading = "reading"
    case translation = "translation"
    case cloze = "cloze"
    
    /// 显示名称
    public var displayName: String {
        switch self {
        case .reading: return "阅读"
        case .translation: return "翻译"
        case .cloze: return "完形填空"
        }
    }
}

/// 难度等级枚举
/// 对应 JSON 格式规范中的 difficulty 标签类型
public enum Difficulty: String, Codable, CaseIterable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
    
    /// 显示名称
    public var displayName: String {
        switch self {
        case .easy: return "简单"
        case .medium: return "中等"
        case .hard: return "困难"
        }
    }
}

/// 标签类型标识枚举
/// 对应 JSON 格式规范中的标签类型名称
public enum TagType: String, Codable, CaseIterable {
    case year = "year"
    case questionType = "question_type"
    case difficulty = "difficulty"
    case isHighFrequency = "is_high_frequency"
    
    /// 显示名称
    public var displayName: String {
        switch self {
        case .year: return "年份"
        case .questionType: return "题型"
        case .difficulty: return "难度"
        case .isHighFrequency: return "高频词"
        }
    }
}

