//
//  DeckManagementView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  词书管理界面，支持查看、编辑、删除词书
//

import SwiftUI

/// 词书管理视图
public struct DeckManagementView: View {
    /// 词书服务
    @StateObject private var deckService: DeckService
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 词书列表
    @State private var decks: [Deck] = []
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 显示创建词书界面
    @State private var showCreateDeck = false
    
    /// 选中的词书（用于导航到详情）
    @State private var selectedDeck: Deck? = nil
    
    /// 显示删除确认
    @State private var deckToDelete: Deck? = nil
    
    /// 初始化方法
    public init() {
        let service = DeckService()
        _deckService = StateObject(wrappedValue: service)
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            if isLoading {
                loadingView
            } else if let error = errorMessage {
                errorView(message: error)
            } else if decks.isEmpty {
                emptyStateView
            } else {
                deckListView
            }
        }
        .background(Theme.Colors.background)
        .navigationTitle("词书管理")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(action: {
                        showCreateDeck = true
                    }) {
                        Label("创建自定义词书", systemImage: "plus")
                    }
                    
                    Button(action: {
                        createDecksFromYears()
                    }) {
                        Label("按年份创建词书", systemImage: "calendar")
                    }
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .onAppear {
            loadDecks()
        }
        .sheet(isPresented: $showCreateDeck) {
            CreateDeckView(
                deckService: deckService,
                onDismiss: {
                    showCreateDeck = false
                    loadDecks()
                }
            )
            .environmentObject(repository)
        }
        .sheet(item: $selectedDeck) { deck in
            DeckDetailView(
                deck: deck,
                deckService: deckService,
                onDismiss: {
                    selectedDeck = nil
                    loadDecks()
                }
            )
            .environmentObject(repository)
        }
        .alert("确认删除", isPresented: .constant(deckToDelete != nil)) {
            Button("取消", role: .cancel) {
                deckToDelete = nil
            }
            Button("删除", role: .destructive) {
                if let deck = deckToDelete {
                    deleteDeck(deck)
                }
            }
        } message: {
            if let deck = deckToDelete {
                Text("确定要删除词书\"\(deck.name)\"吗？此操作无法恢复。")
            }
        }
    }
    
    /// 加载视图
    private var loadingView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            ProgressView()
            Text("正在加载词书...")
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
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text(message)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Button("重试") {
                loadDecks()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.Layout.Padding.large)
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "square.stack.fill")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("暂无词书")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text("点击右上角的 + 按钮创建词书")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
            
            Button("创建词书") {
                showCreateDeck = true
            }
            .buttonStyle(Theme.ButtonStyle.primary)
            .padding(.top, Theme.Layout.Padding.medium)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 词书列表视图
    private var deckListView: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Layout.Spacing.medium) {
                ForEach(decks) { deck in
                    deckCardView(deck: deck)
                }
            }
            .padding(Theme.Layout.Padding.large)
        }
    }
    
    /// 词书卡片视图
    private func deckCardView(deck: Deck) -> some View {
        CardView(style: .default) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                // 词书名称和类型
                HStack {
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                        Text(deck.name)
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        if let description = deck.description {
                            Text(description)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    Spacer()
                    
                    // 自动生成标签
                    if deck.isAutoGenerated {
                        Text("自动生成")
                            .font(Theme.Fonts.caption2)
                            .padding(.horizontal, Theme.Layout.Padding.small)
                            .padding(.vertical, Theme.Layout.Spacing.tiny)
                            .background(Theme.Colors.info.opacity(0.2))
                            .foregroundColor(Theme.Colors.info)
                            .cornerRadius(Theme.Layout.CornerRadius.small)
                    }
                }
                
                // 词书信息
                HStack(spacing: Theme.Layout.Spacing.large) {
                    // 单词数量
                    HStack(spacing: Theme.Layout.Spacing.tiny) {
                        Image(systemName: "book.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.Colors.primary)
                        Text("\(deck.wordCount ?? 0) 个单词")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    // 创建时间
                    HStack(spacing: Theme.Layout.Spacing.tiny) {
                        Image(systemName: "calendar")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(formatDate(deck.createdAt))
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                
                Divider()
                
                // 操作按钮
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    Button(action: {
                        selectedDeck = deck
                    }) {
                        HStack(spacing: Theme.Layout.Spacing.tiny) {
                            Image(systemName: "eye.fill")
                            Text("查看")
                        }
                    }
                    .buttonStyle(Theme.ButtonStyle.secondary)
                    
                    Spacer()
                    
                    Button(action: {
                        deckToDelete = deck
                    }) {
                        HStack(spacing: Theme.Layout.Spacing.tiny) {
                            Image(systemName: "trash.fill")
                            Text("删除")
                        }
                    }
                    .buttonStyle(Theme.ButtonStyle.destructive)
                }
            }
        }
    }
    
    // MARK: - 数据操作
    
    /// 加载词书列表
    private func loadDecks() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let allDecks = try await deckService.getAllDecks()
                await MainActor.run {
                    self.decks = allDecks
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
    
    /// 删除词书
    private func deleteDeck(_ deck: Deck) {
        guard let deckId = deck.id else { return }
        
        isLoading = true
        
        Task {
            do {
                try await deckService.deleteDeck(id: deckId)
                await MainActor.run {
                    self.deckToDelete = nil
                    self.isLoading = false
                    loadDecks()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "删除失败: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 按年份创建词书
    private func createDecksFromYears() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // 获取所有单词以提取年份
                let allWords = try await Task {
                    try repository.getAllWords()
                }.value
                
                // 提取所有年份
                var years = Set<Int>()
                for word in allWords {
                    if let yearTags = word.tags["year"] {
                        for tagValue in yearTags {
                            if case .int(let year) = tagValue {
                                years.insert(year)
                            } else if case .string(let yearStr) = tagValue, let year = Int(yearStr) {
                                years.insert(year)
                            }
                        }
                    }
                }
                
                // 为每个年份创建词书
                for year in years.sorted() {
                    do {
                        _ = try await deckService.createDeckFromYear(year)
                    } catch {
                        // 如果词书已存在，忽略错误
                    }
                }
                
                await MainActor.run {
                    self.isLoading = false
                    loadDecks()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "创建词书失败: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 格式化日期
    private func formatDate(_ timestamp: String) -> String {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timestamp) else {
            return timestamp
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: date)
    }
}

/// 词书管理视图预览
#Preview {
    NavigationStack {
        DeckManagementView()
            .environmentObject(WordRepositoryImpl())
    }
    .frame(width: 800, height: 600)
}

