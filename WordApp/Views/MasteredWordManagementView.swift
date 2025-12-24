//
//  MasteredWordManagementView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  熟练掌握词库管理界面，支持查看、添加、删除熟练掌握的单词
//

import SwiftUI

/// 熟练掌握词库管理视图
public struct MasteredWordManagementView: View {
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 已掌握的单词列表
    @State private var masteredWords: [Word] = []
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 搜索文本
    @State private var searchText: String = ""
    
    /// 显示添加单词对话框
    @State private var showAddWordDialog = false
    
    /// 新单词输入
    @State private var newWordText = ""
    
    /// 显示删除确认
    @State private var wordToDelete: Word? = nil
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 0) {
            // 工具栏
            toolbarView
            
            // 内容区域
            if isLoading {
                loadingView
            } else if let error = errorMessage {
                errorView(message: error)
            } else if masteredWords.isEmpty {
                emptyStateView
            } else {
                wordListView
            }
        }
        .background(Theme.Colors.background)
        .navigationTitle("熟练掌握词库")
        .onAppear {
            loadMasteredWords()
        }
        .alert("添加单词", isPresented: $showAddWordDialog) {
            TextField("输入单词", text: $newWordText)
            Button("取消", role: .cancel) {
                newWordText = ""
            }
            Button("添加") {
                addWordToMasteredList()
            }
        } message: {
            Text("输入要添加到熟练掌握词库的单词")
        }
        .alert("确认删除", isPresented: .constant(wordToDelete != nil)) {
            Button("取消", role: .cancel) {
                wordToDelete = nil
            }
            Button("删除", role: .destructive) {
                if let word = wordToDelete {
                    removeWordFromMasteredList(word: word)
                }
            }
        } message: {
            if let word = wordToDelete {
                Text("确定要从熟练掌握词库中删除 \"\(word.word)\" 吗？")
            }
        }
    }
    
    // MARK: - 工具栏
    
    /// 工具栏视图
    private var toolbarView: some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            // 搜索框
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Theme.Colors.textSecondary)
                TextField("搜索单词", text: $searchText)
                    .textFieldStyle(.plain)
            }
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(Theme.Colors.secondaryBackground)
            .cornerRadius(Theme.Layout.CornerRadius.medium)
            
            Spacer()
            
            // 统计信息
            Text("共 \(masteredWords.count) 个单词")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
            
            // 添加按钮
            Button(action: {
                showAddWordDialog = true
            }) {
                HStack(spacing: Theme.Layout.Spacing.small) {
                    Image(systemName: "plus.circle.fill")
                    Text("添加单词")
                }
            }
            .buttonStyle(Theme.ButtonStyle.primary)
        }
        .padding(Theme.Layout.Padding.medium)
        .background(Theme.Colors.secondaryBackground)
    }
    
    // MARK: - 内容视图
    
    /// 加载视图
    private var loadingView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            ProgressView()
            Text("加载中...")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 错误视图
    private func errorView(message: String) -> some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.error)
            
            Text("加载失败")
                .font(Theme.Fonts.title)
            
            Text(message)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Layout.Padding.large)
            
            Button("重试") {
                loadMasteredWords()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
            .padding(.top, Theme.Layout.Padding.medium)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("熟练掌握词库为空")
                .font(Theme.Fonts.title)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text("添加单词到熟练掌握词库，这些单词将不会出现在学习队列中")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Layout.Padding.large)
            
            Button("添加单词") {
                showAddWordDialog = true
            }
            .buttonStyle(Theme.ButtonStyle.primary)
            .padding(.top, Theme.Layout.Padding.medium)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 单词列表视图
    private var wordListView: some View {
        List {
            ForEach(filteredWords, id: \.id) { word in
                wordRowView(word: word)
            }
        }
        .listStyle(PlainListStyle())
    }
    
    /// 单词行视图
    private func wordRowView(word: Word) -> some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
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
            
            // 删除按钮
            Button(action: {
                wordToDelete = word
            }) {
                Image(systemName: "trash")
                    .foregroundColor(Theme.Colors.error)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, Theme.Layout.Padding.small)
    }
    
    /// 过滤后的单词列表
    private var filteredWords: [Word] {
        if searchText.isEmpty {
            return masteredWords
        } else {
            return masteredWords.filter { word in
                word.word.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    // MARK: - 操作方法
    
    /// 加载已掌握的单词
    private func loadMasteredWords() {
        isLoading = true
        errorMessage = nil
        
        Task { @MainActor in
            do {
                let words = try repository.getMasteredWords()
                self.masteredWords = words.sorted { $0.word < $1.word }
                self.isLoading = false
            } catch {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
    
    /// 添加单词到熟练掌握列表
    private func addWordToMasteredList() {
        let wordText = newWordText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !wordText.isEmpty else { return }
        
        Task {
            do {
                // 先搜索这个单词是否存在
                let searchResults = try await Task { @MainActor in
                    try repository.searchWords(query: wordText)
                }.value
                
                if let existingWord = searchResults.first(where: { $0.word.lowercased() == wordText }) {
                    // 如果单词已存在，标记为已掌握
                    if let wordId = existingWord.id {
                        try await repository.markWordsAsMastered(wordIds: [wordId])
                    }
                } else {
                    // 如果单词不存在，创建一个新单词并标记为已掌握
                    let newWord = Word(
                        word: wordText,
                        frequency: 0,
                        tags: [:],
                        isMastered: true
                    )
                    _ = try await Task { @MainActor in
                        try repository.insertWord(newWord)
                    }.value
                }
                
                await MainActor.run {
                    newWordText = ""
                    loadMasteredWords()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "添加失败: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// 从熟练掌握列表中删除单词
    private func removeWordFromMasteredList(word: Word) {
        guard let wordId = word.id else { return }
        
        Task {
            do {
                try await repository.unmarkWordsAsMastered(wordIds: [wordId])
                await MainActor.run {
                    wordToDelete = nil
                    loadMasteredWords()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "删除失败: \(error.localizedDescription)"
                }
            }
        }
    }
}

