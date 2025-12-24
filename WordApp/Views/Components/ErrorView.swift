//
//  ErrorView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  统一的错误提示组件
//

import SwiftUI

/// 错误视图组件
/// 提供统一的错误显示样式，支持重试操作
public struct ErrorView: View {
    /// 错误消息
    let message: String
    
    /// 错误图标
    let icon: String
    
    /// 重试操作（可选）
    let onRetry: (() -> Void)?
    
    /// 是否显示重试按钮
    var showRetryButton: Bool {
        onRetry != nil
    }
    
    public init(
        message: String,
        icon: String = "exclamationmark.triangle.fill",
        onRetry: (() -> Void)? = nil
    ) {
        self.message = message
        self.icon = icon
        self.onRetry = onRetry
    }
    
    public var body: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.error)
            
            Text("出错了")
                .font(Theme.Fonts.title)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text(message)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Layout.Padding.large)
            
            if showRetryButton {
                Button("重试") {
                    onRetry?()
                }
                .buttonStyle(Theme.ButtonStyle.primary)
                .padding(.top, Theme.Layout.Padding.small)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.Layout.Padding.large)
    }
}

/// 成功消息视图组件
public struct SuccessView: View {
    /// 成功消息
    let message: String
    
    /// 成功图标
    let icon: String
    
    public init(
        message: String,
        icon: String = "checkmark.circle.fill"
    ) {
        self.message = message
        self.icon = icon
    }
    
    public var body: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.success)
            
            Text(message)
                .font(Theme.Fonts.title)
                .foregroundColor(Theme.Colors.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.Layout.Padding.large)
    }
}

