//
//  DataManagementView.swift
//  WordApp
//
//  Created by Agent_IntegrationEngineer on 2024-01-15.
//  数据管理界面，支持删除所有单词、重置数据库和清空数据
//

import SwiftUI

/// 数据管理视图
public struct DataManagementView: View {
    /// 数据库服务（使用单例）
    private let databaseService = DatabaseService.shared
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 数据统计
    @State private var statistics = DataStatistics()
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 成功消息
    @State private var successMessage: String? = nil
    
    /// 显示删除所有单词确认
    @State private var showDeleteAllWordsAlert = false
    
    /// 显示重置数据库确认
    @State private var showResetDatabaseAlert = false
    
    /// 显示清空数据选项
    @State private var showClearDataOptions = false
    
    /// 清空数据选项
    @State private var clearOptions = ClearDataOptions()
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(spacing: Theme.Layout.Spacing.large) {
                // 数据统计区域
                statisticsView
                
                // 删除所有单词
                deleteAllWordsSection
                
                // 重置数据库
                resetDatabaseSection
                
                // 清空数据选项
                clearDataSection
            }
            .padding(Theme.Layout.Padding.large)
        }
        .background(Theme.Colors.background)
        .navigationTitle("数据管理")
        .onAppear {
            loadStatistics()
        }
        .alert("确认删除所有单词", isPresented: $showDeleteAllWordsAlert) {
            Button("取消", role: .cancel) {}
            Button("确认删除", role: .destructive) {
                deleteAllWords()
            }
        } message: {
            Text("此操作将删除所有单词数据，无法恢复。关联的标签也会被删除。")
        }
        .alert("确认重置数据库", isPresented: $showResetDatabaseAlert) {
            Button("取消", role: .cancel) {}
            Button("确认重置", role: .destructive) {
                resetDatabase()
            }
        } message: {
            Text("此操作将清空所有数据并重置数据库，无法恢复。")
        }
        .sheet(isPresented: $showClearDataOptions) {
            ClearDataOptionsSheet(
                options: $clearOptions,
                onConfirm: {
                    clearData()
                }
            )
        }
        .toast(
            isPresenting: Binding(
                get: { successMessage != nil },
                set: { if !$0 { successMessage = nil } }
            ),
            type: .success,
            message: successMessage ?? "",
            duration: 3.0
        )
        .toast(
            isPresenting: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            ),
            type: .error,
            message: errorMessage ?? "",
            duration: 5.0
        )
    }
    
    // MARK: - 数据统计视图
    
    /// 数据统计视图
    private var statisticsView: some View {
        CardView(style: .default) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("数据统计")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    HStack(spacing: Theme.Layout.Spacing.large) {
                        // 单词数量
                        statItem(
                            icon: "book.fill",
                            label: "单词",
                            value: "\(statistics.wordCount)",
                            color: Theme.Colors.primary
                        )
                        
                        Divider()
                            .frame(height: 40)
                        
                        // 标签数量
                        statItem(
                            icon: "tag.fill",
                            label: "标签",
                            value: "\(statistics.tagCount)",
                            color: Theme.Colors.info
                        )
                        
                        Divider()
                            .frame(height: 40)
                        
                        // 学习记录数量
                        statItem(
                            icon: "checkmark.circle.fill",
                            label: "学习记录",
                            value: "\(statistics.learningRecordCount)",
                            color: Theme.Colors.success
                        )
                        
                        Divider()
                            .frame(height: 40)
                        
                        // 学习进度数量
                        statItem(
                            icon: "chart.bar.fill",
                            label: "学习进度",
                            value: "\(statistics.learningProgressCount)",
                            color: Theme.Colors.warning
                        )
                    }
                }
            }
        }
    }
    
    /// 统计项
    private func statItem(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
            HStack(spacing: Theme.Layout.Spacing.small) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                Text(value)
                    .font(Theme.Fonts.title3)
                    .foregroundColor(Theme.Colors.textPrimary)
            }
            Text(label)
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    // MARK: - 删除所有单词
    
    /// 删除所有单词区域
    private var deleteAllWordsSection: some View {
        CardView(style: .default) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("删除所有单词")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Text("删除所有单词数据，包括关联的标签。此操作无法恢复。")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Button(action: {
                    showDeleteAllWordsAlert = true
                }) {
                    HStack {
                        Image(systemName: "trash.fill")
                        Text("删除所有单词")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(Theme.ButtonStyle.destructive)
                .disabled(isLoading || statistics.wordCount == 0)
            }
        }
    }
    
    // MARK: - 重置数据库
    
    /// 重置数据库区域
    private var resetDatabaseSection: some View {
        CardView(style: .default) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("重置数据库")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Text("清空所有数据并重置数据库结构。此操作无法恢复。")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Button(action: {
                    showResetDatabaseAlert = true
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise.circle.fill")
                        Text("重置数据库")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(Theme.ButtonStyle.destructive)
                .disabled(isLoading)
            }
        }
    }
    
    // MARK: - 清空数据
    
    /// 清空数据区域
    private var clearDataSection: some View {
        CardView(style: .default) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("选择性清空数据")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Text("选择要清空的数据类型，保留其他数据。")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Button(action: {
                    showClearDataOptions = true
                }) {
                    HStack {
                        Image(systemName: "slider.horizontal.3")
                        Text("清空数据选项")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(Theme.ButtonStyle.secondary)
                .disabled(isLoading)
            }
        }
    }
    
    // MARK: - 数据操作
    
    /// 加载数据统计
    private func loadStatistics() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let stats = try await Task {
                    try databaseService.getDataStatistics()
                }.value
                
                await MainActor.run {
                    self.statistics = stats
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 删除所有单词
    private func deleteAllWords() {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        Task {
            do {
                try await Task {
                    try databaseService.deleteAllWords()
                }.value
                
                await MainActor.run {
                    self.successMessage = "所有单词已删除"
                    self.isLoading = false
                    // 重新加载统计
                    loadStatistics()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "删除失败: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 重置数据库
    private func resetDatabase() {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        Task {
            do {
                try await Task {
                    try databaseService.resetDatabase()
                }.value
                
                await MainActor.run {
                    self.successMessage = "数据库已重置"
                    self.isLoading = false
                    // 重新加载统计
                    loadStatistics()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "重置失败: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 清空数据
    private func clearData() {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        Task {
            do {
                if clearOptions.clearWords {
                    try await Task {
                        try databaseService.deleteAllWords()
                    }.value
                }
                
                if clearOptions.clearLearningRecords {
                    try await Task {
                        try databaseService.deleteAllLearningRecords()
                    }.value
                }
                
                if clearOptions.clearTags {
                    try await Task {
                        try databaseService.deleteAllTags()
                    }.value
                }
                
                if clearOptions.clearAll {
                    try await Task {
                        try databaseService.resetDatabase()
                    }.value
                }
                
                await MainActor.run {
                    self.successMessage = "数据已清空"
                    self.isLoading = false
                    // 重新加载统计
                    loadStatistics()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "清空失败: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}

/// 清空数据选项
struct ClearDataOptions {
    var clearWords: Bool = false
    var clearLearningRecords: Bool = false
    var clearTags: Bool = false
    var clearAll: Bool = false
}

/// 清空数据选项 Sheet
struct ClearDataOptionsSheet: View {
    @Binding var options: ClearDataOptions
    let onConfirm: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("选择要清空的数据类型")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                List {
                    Toggle("只清空单词", isOn: $options.clearWords)
                        .disabled(options.clearAll)
                    
                    Toggle("只清空学习记录", isOn: $options.clearLearningRecords)
                        .disabled(options.clearAll)
                    
                    Toggle("只清空标签", isOn: $options.clearTags)
                        .disabled(options.clearAll)
                    
                    Divider()
                    
                    Toggle("清空所有数据（重置数据库）", isOn: $options.clearAll)
                        .onChange(of: options.clearAll) { newValue in
                            if newValue {
                                options.clearWords = false
                                options.clearLearningRecords = false
                                options.clearTags = false
                            }
                        }
                }
                .listStyle(.plain)
                
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    Button("取消") {
                        dismiss()
                    }
                    .buttonStyle(Theme.ButtonStyle.secondary)
                    
                    Button("确认清空") {
                        onConfirm()
                        dismiss()
                    }
                    .buttonStyle(Theme.ButtonStyle.destructive)
                    .disabled(!hasSelection)
                }
                .padding(Theme.Layout.Padding.medium)
            }
            .padding(Theme.Layout.Padding.medium)
            .navigationTitle("清空数据选项")
            .frame(width: 500, height: 400)
        }
    }
    
    private var hasSelection: Bool {
        options.clearWords || options.clearLearningRecords || options.clearTags || options.clearAll
    }
}

/// 数据管理视图预览
#Preview {
    NavigationStack {
        DataManagementView()
            .environmentObject(WordRepositoryImpl())
    }
    .frame(width: 800, height: 600)
}

