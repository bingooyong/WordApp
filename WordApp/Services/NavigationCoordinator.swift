//
//  NavigationCoordinator.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  导航管理器，使用 NavigationStack 管理应用导航状态
//

import Foundation
import SwiftUI

/// 应用路由枚举
/// 定义应用中的所有导航路由
public enum AppRoute: Hashable, Identifiable {
    case learning          // 学习页面
    case wordList         // 单词列表
    case wordDetail(wordId: Int64, wordIds: [Int64]?, currentIndex: Int?)  // 单词详情（带参数和单词ID列表）
    case statistics       // 统计页面
    case settings         // 设置页面
    
    public var id: String {
        switch self {
        case .learning:
            return "learning"
        case .wordList:
            return "wordList"
        case .wordDetail(let wordId, _, _):
            return "wordDetail_\(wordId)"
        case .statistics:
            return "statistics"
        case .settings:
            return "settings"
        }
    }
    
    /// 路由标题（用于导航栏）
    public var title: String {
        switch self {
        case .learning:
            return "学习"
        case .wordList:
            return "单词列表"
        case .wordDetail:
            return "单词详情"
        case .statistics:
            return "统计"
        case .settings:
            return "设置"
        }
    }
    
    // MARK: - Hashable 实现
    
    /// Hashable 实现（手动实现以确保正确性）
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .learning:
            hasher.combine("learning")
        case .wordList:
            hasher.combine("wordList")
        case .wordDetail(let wordId, let wordIds, let currentIndex):
            hasher.combine("wordDetail")
            hasher.combine(wordId)
            hasher.combine(wordIds)
            hasher.combine(currentIndex)
        case .statistics:
            hasher.combine("statistics")
        case .settings:
            hasher.combine("settings")
        }
    }
    
    /// Equatable 实现（手动实现以确保正确性）
    public static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case (.learning, .learning):
            return true
        case (.wordList, .wordList):
            return true
        case (.statistics, .statistics):
            return true
        case (.settings, .settings):
            return true
        case (.wordDetail(let lhsWordId, let lhsWordIds, let lhsIndex),
              .wordDetail(let rhsWordId, let rhsWordIds, let rhsIndex)):
            return lhsWordId == rhsWordId &&
                   lhsWordIds == rhsWordIds &&
                   lhsIndex == rhsIndex
        default:
            return false
        }
    }
}

/// 导航协调器
/// 管理应用的导航状态，使用 NavigationStack（macOS 14+）
@MainActor
public class NavigationCoordinator: ObservableObject {
    /// 导航路径（NavigationStack 使用）
    @Published public var path: NavigationPath = NavigationPath()
    
    /// 当前路由（用于状态追踪）
    @Published public var currentRoute: AppRoute? = nil
    
    /// 单例实例
    public static let shared = NavigationCoordinator()
    
    /// 初始化
    private init() {
        // 私有初始化，确保单例模式
    }
    
    /// 导航到指定路由
    /// - Parameter route: 目标路由
    /// 
    /// 使用示例：
    /// ```swift
    /// navigationCoordinator.navigate(to: .wordList)
    /// navigationCoordinator.navigate(to: .wordDetail(wordId: 123))
    /// ```
    public func navigate(to route: AppRoute) {
        currentRoute = route
        path.append(route)
    }
    
    /// 返回上一页
    /// 
    /// 使用示例：
    /// ```swift
    /// Button("返回") {
    ///     navigationCoordinator.navigateBack()
    /// }
    /// ```
    public func navigateBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
        
        // 更新当前路由（如果路径为空，则设为 nil）
        if path.isEmpty {
            currentRoute = nil
        }
    }
    
    /// 导航到根页面（清空导航栈）
    /// 
    /// 使用示例：
    /// ```swift
    /// Button("回到首页") {
    ///     navigationCoordinator.navigateToRoot()
    /// }
    /// ```
    public func navigateToRoot() {
        path.removeLast(path.count)
        currentRoute = nil
    }
    
    /// 导航到指定路由，并清空之前的导航栈
    /// - Parameter route: 目标路由
    /// 
    /// 使用示例：
    /// ```swift
    /// navigationCoordinator.replace(with: .learning)
    /// ```
    public func replace(with route: AppRoute) {
        navigateToRoot()
        navigate(to: route)
    }
    
    /// 检查是否可以返回
    public var canGoBack: Bool {
        !path.isEmpty
    }
}

/// NavigationStack 扩展
/// 提供便捷的导航绑定方法
extension View {
    /// 绑定导航协调器到视图
    /// - Parameter coordinator: 导航协调器实例
    /// - Returns: 配置了导航环境的视图
    public func navigationCoordinator(_ coordinator: NavigationCoordinator) -> some View {
        self.environmentObject(coordinator)
    }
}

