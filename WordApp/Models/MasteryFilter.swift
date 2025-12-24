//
//  MasteryFilter.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  掌握程度筛选枚举
//

import Foundation

/// 掌握程度筛选枚举
public enum MasteryFilter: String, CaseIterable, CustomStringConvertible {
    case all = "全部"
    case mastered = "已掌握"
    case unmastered = "未掌握"
    
    public var description: String {
        return rawValue
    }
}

