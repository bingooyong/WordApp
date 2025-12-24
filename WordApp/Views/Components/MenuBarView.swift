//
//  MenuBarView.swift
//  WordApp
//
//  Created by Auto on 2024-12-23.
//  菜单栏视图，符合现代化布局设计规范 v1.2.0
//

import SwiftUI
import AppKit

/// 菜单栏视图
/// 显示下一个要学习的单词、统计数据和快捷操作
public struct MenuBarView: View {
    /// 视图模型
    @ObservedObject var viewModel: MenuBarViewModel
    
    /// 悬停状态（用于单词卡片）
    @State private var isWordCardHovered = false
    
    /// 初始化方法
    /// - Parameter viewModel: 菜单栏视图模型
    public init(viewModel: MenuBarViewModel) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
        ZStack {
            // 背景渐变
            backgroundGradient
            
            // 主内容
            VStack(spacing: 16) {
                // 1. 迷你统计网格（1行3列）
                miniStatisticsGrid
                
                // 2. 核心单词卡片
                wordCard
                
                // 3. 底部快捷操作
                actionButtons
            }
            .padding(16)
            .frame(width: 300, height: 400)
        }
        .background(Material.ultraThinMaterial)
        .onAppear {
            viewModel.loadData()
        }
    }
    
    // MARK: - 背景渐变
    
    /// 背景渐变（符合设计规范）
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(NSColor.controlBackgroundColor),
                Color(NSColor.controlBackgroundColor).opacity(0.8),
                Color.blue.opacity(0.03),
                Color.purple.opacity(0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    // MARK: - 迷你统计网格
    
    /// 迷你统计网格（1行3列）
    private var miniStatisticsGrid: some View {
        HStack(spacing: 12) {
            // Streak（坚持天数）
            miniStatCard(
                title: "坚持",
                value: viewModel.statistics?.consecutiveDays ?? 0,
                icon: "flame.fill",
                color: .orange
            )
            
            // Total Words（总词数）
            miniStatCard(
                title: "总词数",
                value: viewModel.statistics?.wordsSeenCount ?? 0,
                icon: "book.fill",
                color: .blue
            )
            
            // Today's Goal（今日目标）
            miniStatCard(
                title: "今日目标",
                value: viewModel.todayGoal,
                icon: "target",
                color: .green
            )
        }
    }
    
    /// 迷你统计卡片
    private func miniStatCard(title: String, value: Int, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        colors: [color, color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
            
            Text("\(value)")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Material.regularMaterial)
        )
    }
    
    // MARK: - 单词卡片
    
    /// 单词卡片
    @ViewBuilder
    private var wordCard: some View {
        if let word = viewModel.currentWord {
                GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        // 单词
                        Text(word.word)
                            .font(.system(.title2, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        // 音标
                        if let phonetic = word.phonetic {
                            Text(phonetic)
                                .font(.system(.caption, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        
                        // 释义
                        if let meanings = word.meanings, !meanings.isEmpty {
                            Text(meanings.joined(separator: "；"))
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.primary)
                                .lineLimit(2)
                        } else if let posMeanings = word.posMeanings {
                            // 使用 posMeanings（推荐格式）
                            let allMeanings = posMeanings.values.flatMap { $0 }
                            if !allMeanings.isEmpty {
                                Text(allMeanings.joined(separator: "；"))
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundColor(.primary)
                                    .lineLimit(2)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .hoverEffect(scale: 1.02, shadowRadius: 8)
            } else {
                // 空状态
                GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 16) {
                    VStack(spacing: 8) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.secondary)
                        Text("暂无单词")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
    }
    
    // MARK: - 操作按钮
    
    /// 操作按钮
    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button("下一个") {
                // 触觉反馈（macOS 14.0+）
                if #available(macOS 14.0, *) {
                    NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .default)
                }
                
                // 切换到下一个单词
                viewModel.nextWord()
            }
            .buttonStyle(ModernButtonStyle(icon: "arrow.right.circle.fill"))
            
            Button("主界面") {
                openMainWindow()
            }
            .buttonStyle(ModernButtonStyle(color: .indigo, icon: "macwindow"))
        }
    }
    
    // MARK: - 窗口管理
    
    /// 打开主窗口
    /// 查找主应用窗口，将其激活并置于最前，同时关闭菜单栏弹窗
    private func openMainWindow() {
        // 激活应用
        NSApp.activate(ignoringOtherApps: true)
        
        // 查找主窗口（WindowGroup 创建的窗口）
        // 优先查找可见的主窗口
        if let mainWindow = NSApp.windows.first(where: { window in
            window.isVisible && !window.isFloatingPanel
        }) {
            mainWindow.makeKeyAndOrderFront(nil)
            mainWindow.orderFrontRegardless()
        } else if let anyWindow = NSApp.windows.first {
            // 如果找不到可见窗口，使用第一个窗口
            anyWindow.makeKeyAndOrderFront(nil)
            anyWindow.orderFrontRegardless()
        } else {
            // 如果没有找到窗口，SwiftUI 会自动创建新窗口
            // 通过激活应用来触发窗口创建
            #if DEBUG
            print("⚠️ 未找到主窗口，将创建新窗口")
            #endif
        }
    }
}
