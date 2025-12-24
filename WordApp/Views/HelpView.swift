//
//  HelpView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  使用帮助视图，显示应用使用指南
//  Redesigned on 2024-12-23 with modern layout
//

import SwiftUI

/// 使用帮助视图（现代化设计）
public struct HelpView: View {
    /// 帮助文档内容
    @State private var helpContent: String = ""
    
    /// 加载状态
    @State private var isLoading = true
    
    public var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                backgroundGradient
                
                // 主内容
                ScrollView {
                    VStack(spacing: 32) {
                        // 内容容器（响应式最大宽度）
                        VStack(spacing: 32) {
                            if isLoading {
                                // 加载状态
                                ProgressView("加载帮助内容...")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 60)
                            } else {
                                // 欢迎卡片
                                welcomeCard
                                
                                // 功能概览卡片
                                featuresCard
                                
                                // 使用指南卡片
                                guideCard
                                
                                // 常见问题卡片
                                faqCard
                                
                                // 快捷键卡片
                                shortcutsCard
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 32)
                        .frame(maxWidth: 1000) // 限制最大宽度，保持可读性
                    }
                }
            }
            .navigationTitle("使用帮助")
            .onAppear {
                loadHelpContent()
            }
        }
    }
    
    // MARK: - 背景
    
    /// 背景渐变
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
    
    // MARK: - 内容卡片
    
    /// 欢迎卡片
    private var welcomeCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "hand.wave.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("欢迎")
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                Text("欢迎使用 MBA 考研英语背单词 App！本应用专为 MBA 199 英语考试设计，帮助您高效记忆单词。")
                    .font(.system(.body))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .hoverEffect(scale: 1.02, shadowRadius: 8)
    }
    
    /// 功能概览卡片
    private var featuresCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "sparkles")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .purple.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("功能概览")
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    featureItem(
                        number: "1",
                        title: "数据导入",
                        description: "支持导入 JSON 格式的单词数据，批量导入和自动去重",
                        icon: "square.and.arrow.down.fill",
                        color: .blue
                    )
                    
                    featureItem(
                        number: "2",
                        title: "单词学习",
                        description: "单词卡片学习、自评机制、学习队列管理",
                        icon: "book.fill",
                        color: .indigo
                    )
                    
                    featureItem(
                        number: "3",
                        title: "复习功能",
                        description: "遗忘曲线算法、复习调度、复习统计",
                        icon: "arrow.clockwise.circle.fill",
                        color: .green
                    )
                    
                    featureItem(
                        number: "4",
                        title: "熟练掌握标记",
                        description: "单个和批量标记、标记筛选、复习排除",
                        icon: "checkmark.circle.fill",
                        color: .orange
                    )
                    
                    featureItem(
                        number: "5",
                        title: "易忘词功能",
                        description: "自动识别易忘词、易忘词词书、强化学习",
                        icon: "exclamationmark.triangle.fill",
                        color: .red
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .hoverEffect(scale: 1.02, shadowRadius: 8)
    }
    
    /// 功能项
    private func featureItem(number: String, title: String, description: String, icon: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // 编号
            Text(number)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
            
            // 内容
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(color)
                        .symbolRenderingMode(.hierarchical)
                    
                    Text(title)
                        .font(.system(.headline, design: .rounded))
                        .foregroundColor(.primary)
                }
                
                Text(description)
                    .font(.system(.subheadline))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
    
    /// 使用指南卡片
    private var guideCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "book.fill")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.green, .green.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("使用指南")
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    guideStep(
                        step: "1",
                        title: "导入单词数据",
                        description: "点击\"导入\"按钮，选择 JSON 格式的单词数据文件，等待导入完成。"
                    )
                    
                    guideStep(
                        step: "2",
                        title: "配置学习计划",
                        description: "进入\"学习计划\"页面，设置每日新词目标和复习目标，选择要学习的词书。"
                    )
                    
                    guideStep(
                        step: "3",
                        title: "开始学习",
                        description: "进入\"学习\"页面，查看单词卡片，进行自评，完成每日学习目标。"
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .hoverEffect(scale: 1.02, shadowRadius: 8)
    }
    
    /// 指南步骤
    private func guideStep(step: String, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(step)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.headline, design: .rounded))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(.subheadline))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
    
    /// 常见问题卡片
    private var faqCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.orange, .orange.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("常见问题")
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    faqItem(
                        question: "如何导入单词数据？",
                        answer: "点击\"导入\"按钮，选择 JSON 格式的单词数据文件。JSON 文件应包含 word、frequency、tags 等字段。"
                    )
                    
                    faqItem(
                        question: "如何标记单词为已掌握？",
                        answer: "在单词卡片中点击\"标记为已掌握\"按钮，或在词书详情中使用批量标记功能。"
                    )
                    
                    faqItem(
                        question: "已标记的单词还会出现在复习队列中吗？",
                        answer: "不会。已标记为已掌握的单词不会进入复习队列，但可以在新词学习中学习。"
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .hoverEffect(scale: 1.02, shadowRadius: 8)
    }
    
    /// 常见问题项
    private func faqItem(question: String, answer: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "q.circle.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.blue)
                    .symbolRenderingMode(.hierarchical)
                
                Text(question)
                    .font(.system(.headline, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            HStack(spacing: 8) {
                Image(systemName: "a.circle.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.green)
                    .symbolRenderingMode(.hierarchical)
                
                Text(answer)
                    .font(.system(.subheadline))
                    .foregroundColor(.secondary)
            }
            .padding(.leading, 24)
        }
    }
    
    /// 快捷键卡片
    private var shortcutsCard: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "keyboard.fill")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .purple.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("快捷键")
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    shortcutItem(key: "空格键", action: "翻转单词卡片")
                    shortcutItem(key: "左箭头", action: "上一张卡片")
                    shortcutItem(key: "右箭头", action: "下一张卡片")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .hoverEffect(scale: 1.02, shadowRadius: 8)
    }
    
    /// 快捷键项
    private func shortcutItem(key: String, action: String) -> some View {
        HStack(spacing: 16) {
            // 按键
            Text(key)
                .font(.system(.subheadline, design: .monospaced))
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
            
            // 操作
            Text(action)
                .font(.system(.subheadline))
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
    
    // MARK: - 数据加载
    
    /// 加载帮助内容
    private func loadHelpContent() {
        isLoading = true
        
        // 尝试从 Bundle 加载帮助文档
        // 首先尝试 Resources 目录
        if let helpURL = Bundle.main.url(forResource: "Help", withExtension: "md", subdirectory: "Resources"),
           let content = try? String(contentsOf: helpURL) {
            helpContent = content
        } else if let helpURL = Bundle.main.url(forResource: "Help", withExtension: "md"),
                  let content = try? String(contentsOf: helpURL) {
            helpContent = content
        } else {
            // 如果文件不存在，使用默认内容（已在视图中硬编码）
            helpContent = ""
        }
        
        isLoading = false
    }
}

/// 使用帮助视图预览
#Preview {
    HelpView()
        .frame(width: 1000, height: 800)
}

