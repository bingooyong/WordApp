//
//  BatchMarkView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  批量标记界面，支持多选和批量标记操作
//

import SwiftUI

/// 批量标记视图
public struct BatchMarkView: View {
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 单词列表
    let words: [Word]
    
    /// 选中的单词 ID 集合
    @State private var selectedWordIds: Set<Int> = []
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 成功提示
    @State private var successMessage: String? = nil
    
    /// 是否显示确认对话框
    @State private var showConfirmDialog = false
    
    /// 待执行的操作类型（标记或取消标记）
    @State private var pendingAction: MarkAction? = nil
    
    /// 标记操作类型
    enum MarkAction {
        case mark
        case unmark
    }
    
    /// 初始化方法
    /// - Parameter words: 单词列表
    public init(words: [Word]) {
        self.words = words
    }
    
    public var body: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            // 工具栏
            toolbarView
            
            // 单词列表
            if words.isEmpty {
                emptyStateView
            } else {
                wordListView
            }
        }
        .padding(Theme.Layout.Padding.medium)
        .background(Theme.Colors.background)
        .navigationTitle("批量标记")
        .alert("确认操作", isPresented: $showConfirmDialog) {
            Button("取消", role: .cancel) {
                pendingAction = nil
            }
            Button("确认") {
                executePendingAction()
            }
        } message: {
            if let action = pendingAction {
                let message = action == .mark
                    ? "确定要将 \(selectedWordIds.count) 个单词标记为已掌握吗？标记后这些单词将不再进入复习队列。"
                    : "确定要取消 \(selectedWordIds.count) 个单词的已掌握标记吗？取消后这些单词将重新进入复习队列。"
                Text(message)
            }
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
    
    // MARK: - 工具栏
    
    /// 工具栏视图
    private var toolbarView: some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            // 全选/取消全选按钮
            Button(action: toggleSelectAll) {
                Text(selectedWordIds.count == words.count ? "取消全选" : "全选")
                    .font(Theme.Fonts.body)
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            
            Spacer()
            
            // 选中数量显示
            if !selectedWordIds.isEmpty {
                Text("已选择 \(selectedWordIds.count) 个单词")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            // 批量标记按钮
            Button(action: {
                pendingAction = .mark
                showConfirmDialog = true
            }) {
                HStack(spacing: Theme.Layout.Spacing.small) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("标记为已掌握")
                }
            }
            .buttonStyle(Theme.ButtonStyle.primary)
            .disabled(selectedWordIds.isEmpty || isLoading)
            
            // 批量取消标记按钮
            Button(action: {
                pendingAction = .unmark
                showConfirmDialog = true
            }) {
                HStack(spacing: Theme.Layout.Spacing.small) {
                    Image(systemName: "xmark.circle.fill")
                    Text("取消标记")
                }
            }
            .buttonStyle(Theme.ButtonStyle.secondary)
            .disabled(selectedWordIds.isEmpty || isLoading)
        }
        .padding(.vertical, Theme.Layout.Padding.small)
    }
    
    // MARK: - 单词列表
    
    /// 单词列表视图
    private var wordListView: some View {
        List {
            ForEach(words, id: \.id) { word in
                wordRowView(word: word)
            }
        }
        .listStyle(PlainListStyle())
    }
    
    /// 单词行视图
    private func wordRowView(word: Word) -> some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            // 选择框
            Toggle("", isOn: Binding(
                get: { selectedWordIds.contains(word.id ?? -1) },
                set: { isSelected in
                    if let wordId = word.id {
                        if isSelected {
                            selectedWordIds.insert(wordId)
                        } else {
                            selectedWordIds.remove(wordId)
                        }
                    }
                }
            ))
            .toggleStyle(CheckboxToggleStyle())
            
            // 单词信息
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                Text(word.word)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                if let meanings = word.meanings, !meanings.isEmpty {
                    Text(meanings[0])
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            // 标记状态
            if word.isMastered {
                HStack(spacing: Theme.Layout.Spacing.tiny) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.success)
                    Text("已掌握")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.success)
                }
            }
        }
        .padding(.vertical, Theme.Layout.Padding.small)
    }
    
    // MARK: - 空状态
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("暂无单词")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text("请先导入单词数据")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 操作方法
    
    /// 切换全选/取消全选
    private func toggleSelectAll() {
        if selectedWordIds.count == words.count {
            selectedWordIds.removeAll()
        } else {
            selectedWordIds = Set(words.compactMap { $0.id })
        }
    }
    
    /// 执行待执行的操作
    private func executePendingAction() {
        guard let action = pendingAction else { return }
        
        let wordIds = Array(selectedWordIds)
        guard !wordIds.isEmpty else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                switch action {
                case .mark:
                    try await repository.markWordsAsMastered(wordIds: wordIds)
                    successMessage = "成功标记 \(wordIds.count) 个单词为已掌握"
                case .unmark:
                    try await repository.unmarkWordsAsMastered(wordIds: wordIds)
                    successMessage = "成功取消 \(wordIds.count) 个单词的标记"
                }
                
                await MainActor.run {
                    selectedWordIds.removeAll()
                    isLoading = false
                    pendingAction = nil
                }
            } catch {
                await MainActor.run {
                    errorMessage = "操作失败: \(error.localizedDescription)"
                    isLoading = false
                    pendingAction = nil
                }
            }
        }
    }
}

// MARK: - 复选框样式

/// 复选框 Toggle 样式
struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            configuration.isOn.toggle()
        }) {
            Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                .font(.system(size: 20))
                .foregroundColor(configuration.isOn ? Theme.Colors.primary : Theme.Colors.textSecondary)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

