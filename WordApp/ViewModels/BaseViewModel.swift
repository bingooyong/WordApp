//
//  BaseViewModel.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  ViewModel 基类，提供通用属性和方法
//

import Foundation
import SwiftUI
import Combine

/// BaseViewModel 协议
/// 定义所有 ViewModel 应遵循的通用接口
public protocol BaseViewModelProtocol: ObservableObject {
    /// 加载状态
    var isLoading: Bool { get set }
    
    /// 错误信息（用户友好的错误消息）
    var errorMessage: String? { get set }
    
    /// 错误对象（原始错误）
    var error: Error? { get set }
    
    /// 处理错误
    /// - Parameter error: 要处理的错误对象
    func handleError(_ error: Error)
    
    /// 清除错误状态
    func clearError()
}

/// BaseViewModel 基类
/// 所有 ViewModel 应继承此类，获得通用的状态管理和错误处理能力
open class BaseViewModel: ObservableObject, BaseViewModelProtocol {
    /// 加载状态
    @Published public var isLoading: Bool = false
    
    /// 错误信息（用户友好的错误消息）
    @Published public var errorMessage: String? = nil
    
    /// 错误对象（原始错误）
    @Published public var error: Error? = nil
    
    /// 初始化
    public init() {
        // 基类初始化
    }
    
    /// 处理错误
    /// - Parameter error: 要处理的错误对象
    /// 
    /// 使用示例：
    /// ```swift
    /// do {
    ///     try someOperation()
    /// } catch {
    ///     handleError(error)
    /// }
    /// ```
    public func handleError(_ error: Error) {
        self.error = error
        
        // 根据错误类型生成用户友好的错误消息
        if let dbError = error as? DatabaseError {
            switch dbError {
            case .connectionFailed:
                errorMessage = "数据库连接失败，请检查数据库文件"
            case .initializationFailed(let message):
                errorMessage = "数据库初始化失败：\(message)"
            case .schemaFileNotFound:
                errorMessage = "数据库架构文件未找到"
            case .schemaExecutionFailed(let message):
                errorMessage = "数据库架构执行失败：\(message)"
            case .migrationFailed(let message):
                errorMessage = "数据库迁移失败：\(message)"
            case .queryFailed(let message):
                errorMessage = "查询失败：\(message)"
            case .insertFailed(let message):
                errorMessage = "插入失败：\(message)"
            case .updateFailed(let message):
                errorMessage = "更新失败：\(message)"
            case .deleteFailed(let message):
                errorMessage = "删除失败：\(message)"
            case .transactionFailed(let message):
                errorMessage = "事务处理失败：\(message)"
            }
        } else if let validationError = error as? Word.ValidationError {
            errorMessage = validationError.localizedDescription
        } else if let validationError = error as? Tag.ValidationError {
            errorMessage = validationError.localizedDescription
        } else {
            // 通用错误消息
            errorMessage = error.localizedDescription
        }
        
        // 打印错误日志（开发时使用）
        #if DEBUG
        print("❌ Error: \(error.localizedDescription)")
        if let underlyingError = (error as NSError).userInfo[NSUnderlyingErrorKey] as? Error {
            print("   Underlying error: \(underlyingError.localizedDescription)")
        }
        #endif
    }
    
    /// 清除错误状态
    /// 
    /// 使用示例：
    /// ```swift
    /// .onTapGesture {
    ///     viewModel.clearError()
    /// }
    /// ```
    public func clearError() {
        errorMessage = nil
        error = nil
    }
    
    /// 执行异步操作，自动管理加载状态和错误处理
    /// - Parameter operation: 要执行的异步操作
    /// 
    /// 使用示例：
    /// ```swift
    /// await executeAsync {
    ///     let words = try await repository.getAllWords()
    ///     self.words = words
    /// }
    /// ```
    @MainActor
    public func executeAsync<T>(
        operation: @escaping () async throws -> T
    ) async -> T? {
        isLoading = true
        clearError()
        
        defer {
            isLoading = false
        }
        
        do {
            return try await operation()
        } catch {
            handleError(error)
            return nil
        }
    }
    
    /// 执行同步操作，自动管理加载状态和错误处理
    /// - Parameter operation: 要执行的同步操作
    /// 
    /// 使用示例：
    /// ```swift
    /// executeSync {
    ///     let words = try repository.getAllWords()
    ///     self.words = words
    /// }
    /// ```
    @MainActor
    public func executeSync<T>(
        operation: @escaping () throws -> T
    ) -> T? {
        isLoading = true
        clearError()
        
        defer {
            isLoading = false
        }
        
        do {
            return try operation()
        } catch {
            handleError(error)
            return nil
        }
    }
}

