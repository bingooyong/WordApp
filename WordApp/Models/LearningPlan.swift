//
//  LearningPlan.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习计划数据模型，存储学习计划配置
//

import Foundation

/// 学习计划结构体
/// 存储学习计划配置，包括每日目标和选中的词书
public struct LearningPlan: Codable, Equatable {
    /// 每日新词目标
    public var dailyNewWordGoal: Int
    
    /// 每日复习目标
    public var dailyReviewGoal: Int
    
    /// 选中的词书 ID 列表
    public var selectedDeckIds: [Int]
    
    /// 最后更新时间（ISO 8601 格式）
    public var lastUpdated: String
    
    /// 初始化方法
    /// - Parameters:
    ///   - dailyNewWordGoal: 每日新词目标（默认 20）
    ///   - dailyReviewGoal: 每日复习目标（默认 30）
    ///   - selectedDeckIds: 选中的词书 ID 列表（默认空数组）
    ///   - lastUpdated: 最后更新时间（默认当前时间）
    public init(
        dailyNewWordGoal: Int = 20,
        dailyReviewGoal: Int = 30,
        selectedDeckIds: [Int] = [],
        lastUpdated: String? = nil
    ) {
        self.dailyNewWordGoal = dailyNewWordGoal
        self.dailyReviewGoal = dailyReviewGoal
        self.selectedDeckIds = selectedDeckIds
        let now = ISO8601DateFormatter().string(from: Date())
        self.lastUpdated = lastUpdated ?? now
    }
    
    /// 默认学习计划
    public static let `default` = LearningPlan()
}

/// 学习计划管理器
/// 负责学习计划的保存和加载
@MainActor
public class LearningPlanManager: ObservableObject {
    /// 单例实例
    public static let shared = LearningPlanManager()
    
    /// 当前学习计划
    @Published public var currentPlan: LearningPlan
    
    /// UserDefaults key
    private let planKey = "LearningPlan"
    
    /// 私有初始化方法（单例模式）
    private init() {
        // 尝试加载学习计划
        if let plan = Self.loadPlanFromUserDefaults() {
            self.currentPlan = plan
        } else {
            self.currentPlan = LearningPlan.default
        }
    }
    
    /// 保存学习计划
    /// - Parameter plan: 学习计划对象
    /// - Returns: 是否保存成功
    public func savePlan(_ plan: LearningPlan) -> Bool {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(plan)
            UserDefaults.standard.set(data, forKey: planKey)
            
            // 更新当前计划
            self.currentPlan = plan
            
            return true
        } catch {
            print("保存学习计划失败: \(error.localizedDescription)")
            return false
        }
    }
    
    /// 加载学习计划
    /// - Returns: 学习计划对象，如果不存在返回默认计划
    public func loadPlan() -> LearningPlan {
        if let plan = Self.loadPlanFromUserDefaults() {
            self.currentPlan = plan
            return plan
        } else {
            let defaultPlan = LearningPlan.default
            self.currentPlan = defaultPlan
            return defaultPlan
        }
    }
    
    /// 从 UserDefaults 加载学习计划（静态方法）
    /// - Returns: 学习计划对象，如果不存在返回 nil
    private static func loadPlanFromUserDefaults() -> LearningPlan? {
        guard let data = UserDefaults.standard.data(forKey: "LearningPlan") else {
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            let plan = try decoder.decode(LearningPlan.self, from: data)
            return plan
        } catch {
            print("加载学习计划失败: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// 清除学习计划（恢复默认值）
    public func clearPlan() {
        let defaultPlan = LearningPlan.default
        _ = savePlan(defaultPlan)
    }
}

