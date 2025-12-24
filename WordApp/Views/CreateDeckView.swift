//
//  CreateDeckView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  创建词书界面，支持自定义创建词书
//  重构版本：现代化玻璃态交互界面 v1.2.0
//

import SwiftUI

/// 添加模式枚举
enum AddMode: String, CaseIterable, CustomStringConvertible {
    case search = "搜索添加"
    case directImport = "直接导入"
    
    var description: String {
        return rawValue
    }
}

/// 可选年份包装类型（用于 GlassDropdown）
struct OptionalYear: Hashable, CustomStringConvertible {
    let value: Int?
    
    init(_ value: Int?) {
        self.value = value
    }
    
    var description: String {
        return value == nil ? "全部" : "\(value!)"
    }
}

/// 可选来源包装类型（用于 GlassDropdown）
struct OptionalQuestionType: Hashable, CustomStringConvertible {
    let value: String?
    let displayNames: [String: String]
    
    init(_ value: String?, displayNames: [String: String] = [:]) {
        self.value = value
        self.displayNames = displayNames
    }
    
    var description: String {
        if let value = value {
            return displayNames[value] ?? value
        } else {
            return "全部"
        }
    }
}

/// 创建词书视图（现代化玻璃态版本）
public struct CreateDeckView: View {
    /// 词书服务
    let deckService: DeckService
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 增强搜索服务
    @StateObject private var searchService = EnhancedWordSearchService()
    
    /// 单词导入服务
    @StateObject private var importService = WordImportService()
    
    /// 词书名称
    @State private var deckName: String = ""
    
    /// 词书描述
    @State private var deckDescription: String = ""
    
    /// 添加模式
    @State private var addMode: AddMode = .search
    
    /// 单词列表（筛选后的结果）
    @State private var words: [Word] = []
    
    /// 所有单词（用于获取可用选项）
    @State private var allWords: [Word] = []
    
    /// 选中的单词 ID
    @State private var selectedWordIds: Set<Int> = []
    
    /// 搜索文本
    @State private var searchText: String = ""
    
    /// 掌握程度筛选
    @State private var masteryStatus: MasteryFilter = .all
    
    /// 选中的年份
    @State private var selectedYear: Int? = nil
    
    /// 选中的来源（题型）
    @State private var selectedQuestionType: String? = nil
    
    /// 导入文本
    @State private var importText: String = ""
    
    /// 导入结果
    @State private var importResult: WordImportResult? = nil
    
    /// 显示导入结果
    @State private var showImportResult = false
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 搜索防抖定时器
    @State private var searchDebounceTask: Task<Void, Never>? = nil
    
    /// 关闭回调
    let onDismiss: () -> Void
    
    /// 可用年份列表（从所有单词中提取）
    private var availableYears: [Int] {
        var years: Set<Int> = []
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
        return Array(years).sorted()
    }
    
    /// 可用来源列表（从所有单词中提取）
    private var availableQuestionTypes: [String] {
        var types: Set<String> = []
        for word in allWords {
            if let typeTags = word.tags["question_type"] {
                for tagValue in typeTags {
                    let typeStr = tagValue.stringValueForFilter
                    if !typeStr.isEmpty {
                        types.insert(typeStr)
                    }
                }
            }
        }
        return Array(types).sorted()
    }
    
    /// 来源显示名称映射
    private let questionTypeDisplayNames: [String: String] = [
        "reading": "阅读",
        "translation": "翻译",
        "cloze": "完型填空"
    ]
    
    /// 构建标签筛选字典
    private var tagsFilter: [String: [String]] {
        var tags: [String: [String]] = [:]
        
        if let year = selectedYear {
            tags["year"] = [String(year)]
        }
        
        if let type = selectedQuestionType {
            tags["question_type"] = [type]
        }
        
        return tags
    }
    
    /// 掌握程度筛选值
    private var masteryStatusValue: Bool? {
        switch masteryStatus {
        case .all:
            return nil
        case .mastered:
            return true
        case .unmastered:
            return false
        }
    }
    
    /// 是否全选
    private var isAllSelected: Bool {
        !words.isEmpty && selectedWordIds.count == words.count
    }
    
    /// 筛选后的单词数量
    private var filteredWordCount: Int {
        words.count
    }
    
    /// 已选择的单词数量
    private var selectedWordCount: Int {
        selectedWordIds.count
    }
    
    public var body: some View {
        ZStack {
            // 背景遮罩
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }
            
            // 主弹窗容器
            VStack(spacing: 0) {
                // Header: 搜索框 + 添加方式切换
                headerView
                    .padding(.horizontal, Theme.Layout.Padding.large)
                    .padding(.top, Theme.Layout.Padding.large)
                    .padding(.bottom, Theme.Layout.Padding.medium)
                
                Divider()
                    .background(Theme.Colors.border.opacity(0.3))
                
                // Filter Bar: 筛选器
                if addMode == .search {
                    filterBarView
                        .padding(.horizontal, Theme.Layout.Padding.large)
                        .padding(.vertical, Theme.Layout.Padding.medium)
                    
                    Divider()
                        .background(Theme.Colors.border.opacity(0.3))
                }
                
                // Content: 单词列表（滚动）
                if addMode == .search {
                    contentView
                } else {
                    importModeView
                }
                
                Divider()
                    .background(Theme.Colors.border.opacity(0.3))
                
                // Footer: 确认/取消按钮 + 已选计数
                footerView
                    .padding(.horizontal, Theme.Layout.Padding.large)
                    .padding(.vertical, Theme.Layout.Padding.medium)
            }
            .frame(width: 900, height: 700)
            .background(
                ZStack {
                    // 玻璃态背景
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Material.ultraThinMaterial)
                    
                    // 白色高光边框
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                }
            )
            .shadow(color: .black.opacity(0.2), radius: 30, x: 0, y: 10)
        }
        .onAppear {
            loadAllWords()
        }
        .onChange(of: masteryStatus) { _ in
            performSearch()
        }
        .onChange(of: selectedYear) { _ in
            performSearch()
        }
        .onChange(of: selectedQuestionType) { _ in
            performSearch()
        }
        .alert("导入结果", isPresented: $showImportResult) {
            Button("确定") {
                if let result = importResult, result.successCount > 0 {
                    onDismiss()
                }
            }
        } message: {
            if let result = importResult {
                Text("成功: \(result.successCount) 个\n失败: \(result.failureCount) 个\n不存在: \(result.invalidWords.count) 个\n重复: \(result.duplicateCount) 个")
            }
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            // 标题
            HStack {
                Text("创建词书")
                    .font(.system(.title2, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Spacer()
                
                Button(action: {
                    onDismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .symbolRenderingMode(.hierarchical)
                }
                .buttonStyle(.plain)
                .hoverEffect(scale: 1.1, shadowRadius: 8)
            }
            
            // 词书信息输入
            VStack(spacing: Theme.Layout.Spacing.small) {
                GlassTextField("词书名称", text: $deckName)
                
                GlassTextField("词书描述（可选）", text: $deckDescription)
            }
            
            // 搜索框 + 添加方式切换
            HStack(spacing: Theme.Layout.Spacing.medium) {
                // 搜索框
                if addMode == .search {
                    GlassTextField("搜索单词或释义...", text: $searchText, icon: "magnifyingglass")
                        .onChange(of: searchText) { _ in
                            performSearch()
                        }
                } else {
                    Spacer()
                }
                
                // 添加方式切换
                GlassDropdown(options: AddMode.allCases, selection: $addMode)
                    .frame(width: 150)
            }
        }
    }
    
    // MARK: - Filter Bar View
    
    private var filterBarView: some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            // 掌握程度筛选
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                Text("掌握程度")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                GlassDropdown(options: MasteryFilter.allCases, selection: $masteryStatus)
                    .frame(width: 120)
            }
            
            // 年份筛选
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                Text("年份")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                let yearOptions: [OptionalYear] = [OptionalYear(nil)] + availableYears.map { OptionalYear($0) }
                let yearSelection = Binding<OptionalYear>(
                    get: { OptionalYear(selectedYear) },
                    set: { selectedYear = $0.value }
                )
                
                GlassDropdown(options: yearOptions, selection: yearSelection)
                    .frame(width: 120)
            }
            
            // 来源筛选
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                Text("来源")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                let typeOptions: [OptionalQuestionType] = [OptionalQuestionType(nil, displayNames: questionTypeDisplayNames)] + availableQuestionTypes.map { OptionalQuestionType($0, displayNames: questionTypeDisplayNames) }
                let typeSelection = Binding<OptionalQuestionType>(
                    get: { OptionalQuestionType(selectedQuestionType, displayNames: questionTypeDisplayNames) },
                    set: { selectedQuestionType = $0.value }
                )
                
                GlassDropdown(options: typeOptions, selection: typeSelection)
                    .frame(width: 120)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Content View
    
    private var contentView: some View {
        VStack(spacing: 0) {
            // 全选工具栏
            HStack {
                // 全选/取消全选按钮
                Button(action: {
                    toggleSelectAll()
                }) {
                    HStack(spacing: Theme.Layout.Spacing.tiny) {
                        Image(systemName: isAllSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(isAllSelected ? Theme.Colors.primary : Theme.Colors.textSecondary)
                        
                        Text(isAllSelected ? "取消全选" : "全选")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                }
                .buttonStyle(.plain)
                .hoverEffect(scale: 1.05, shadowRadius: 8)
                
                Spacer()
                
                // 统计信息
                Text("找到 \(filteredWordCount) 个单词 | 已选择 \(selectedWordCount) 个")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .padding(.horizontal, Theme.Layout.Padding.large)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(
                Rectangle()
                    .fill(Material.thinMaterial)
            )
            
            // 单词列表
            if isLoading {
                loadingView
            } else if words.isEmpty {
                emptyStateView
            } else {
                wordListView
            }
        }
    }
    
    // MARK: - Word List View
    
    private var wordListView: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Layout.Spacing.small) {
                ForEach(Array(words.enumerated()), id: \.element.id) { index, word in
                    wordRowView(word: word, index: index)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .padding(Theme.Layout.Padding.medium)
        }
    }
    
    // MARK: - Word Row View
    
    private func wordRowView(word: Word, index: Int) -> some View {
        let isSelected = word.id != nil && selectedWordIds.contains(word.id!)
        
        return Button(action: {
            toggleWordSelection(word)
        }) {
            HStack(spacing: Theme.Layout.Spacing.medium) {
                // 选中状态图标
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isSelected ? Theme.Colors.primary : Theme.Colors.textSecondary)
                    .frame(width: 24)
                
                // 单词信息
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    HStack(spacing: Theme.Layout.Spacing.small) {
                        Text(word.word)
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        if let phonetic = word.phonetic {
                            Text(phonetic)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    if let meanings = word.meanings, !meanings.isEmpty {
                        Text(meanings.prefix(2).joined(separator: "; "))
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                // 掌握状态标签
                if word.isMastered {
                    Text("已掌握")
                        .font(Theme.Fonts.caption2)
                        .padding(.horizontal, Theme.Layout.Padding.small)
                        .padding(.vertical, Theme.Layout.Spacing.tiny)
                        .background(
                            Capsule()
                                .fill(Theme.Colors.success.opacity(0.2))
                        )
                        .foregroundColor(Theme.Colors.success)
                }
            }
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(
                ZStack {
                    // 背景层
                    if isSelected {
                        RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                            .fill(Theme.Colors.primary.opacity(0.15))
                    } else {
                        RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                            .fill(Material.thinMaterial)
                    }
                    
                    // 边框层
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .stroke(
                            isSelected ? Theme.Colors.primary.opacity(0.5) : Color.clear,
                            lineWidth: 1
                        )
                }
            )
        }
        .buttonStyle(.plain)
        .hoverEffect(scale: 1.02, shadowRadius: 8)
    }
    
    // MARK: - Import Mode View
    
    private var importModeView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Text("输入单词列表（支持空格、换行、逗号、分号分隔）")
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Layout.Padding.large)
                .padding(.top, Theme.Layout.Padding.medium)
            
            TextEditor(text: $importText)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(Theme.Layout.Padding.medium)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .fill(Material.thinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                                .stroke(Theme.Colors.border.opacity(0.3), lineWidth: 1)
                        )
                )
                .frame(maxHeight: .infinity)
                .padding(.horizontal, Theme.Layout.Padding.large)
        }
    }
    
    // MARK: - Footer View
    
    private var footerView: some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            // 已选计数（仅搜索模式显示）
            if addMode == .search {
                Text("已选择 \(selectedWordCount) 个单词")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            // 取消按钮
            Button("取消") {
                onDismiss()
            }
            .buttonStyle(.bordered)
            
            // 创建按钮
            Button("创建") {
                createDeck()
            }
            .buttonStyle(ModernButtonStyle(icon: "checkmark.circle.fill"))
            .disabled(
                deckName.isEmpty ||
                (addMode == .search && selectedWordIds.isEmpty) ||
                (addMode == .directImport && importText.isEmpty) ||
                isLoading
            )
        }
    }
    
    // MARK: - Loading & Empty Views
    
    private var loadingView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            ProgressView()
            Text("正在加载...")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("暂无单词")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text("请调整筛选条件或搜索关键词")
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Data Operations
    
    /// 加载所有单词（用于获取可用选项）
    private func loadAllWords() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let loadedWords = try await Task {
                    try repository.getAllWords()
                }.value
                
                await MainActor.run {
                    self.allWords = loadedWords
                    self.isLoading = false
                    performSearch()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    /// 执行搜索（带防抖）
    private func performSearch() {
        searchDebounceTask?.cancel()
        
        searchDebounceTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                isLoading = true
            }
            
            Task {
                do {
                    let query = searchText.isEmpty ? nil : searchText
                    let tags = tagsFilter.isEmpty ? nil : tagsFilter
                    let mastery = masteryStatusValue
                    
                    let results = try await searchService.searchWords(
                        query: query,
                        tags: tags,
                        masteryStatus: mastery
                    )
                    
                    await MainActor.run {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            self.words = results
                        }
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
    }
    
    /// 切换单词选中状态
    private func toggleWordSelection(_ word: Word) {
        guard let wordId = word.id else { return }
        
        withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
            if selectedWordIds.contains(wordId) {
                selectedWordIds.remove(wordId)
            } else {
                selectedWordIds.insert(wordId)
            }
        }
    }
    
    /// 全选/取消全选
    private func toggleSelectAll() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if isAllSelected {
                // 取消全选：只取消当前显示的单词
                for word in words {
                    if let wordId = word.id {
                        selectedWordIds.remove(wordId)
                    }
                }
            } else {
                // 全选：选中当前显示的所有单词
                for word in words {
                    if let wordId = word.id {
                        selectedWordIds.insert(wordId)
                    }
                }
            }
        }
    }
    
    /// 创建词书
    private func createDeck() {
        guard !deckName.isEmpty else { return }
        
        if addMode == .search {
            guard !selectedWordIds.isEmpty else { return }
        } else {
            guard !importText.isEmpty else { return }
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let deck = try await deckService.createDeck(
                    name: deckName,
                    description: deckDescription.isEmpty ? nil : deckDescription,
                    isAutoGenerated: false
                )
                
                if addMode == .search {
                    try await deckService.addWordsToDeck(
                        deckId: deck.id!,
                        wordIds: Array(selectedWordIds)
                    )
                    
                    await MainActor.run {
                        self.isLoading = false
                        onDismiss()
                    }
                } else {
                    let result = try await importService.importWordsToDeck(
                        deckId: deck.id!,
                        text: importText
                    )
                    
                    await MainActor.run {
                        self.importResult = result
                        self.isLoading = false
                        self.showImportResult = true
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "创建失败: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}

/// 创建词书视图预览
#Preview {
    CreateDeckView(
        deckService: DeckService(),
        onDismiss: {}
    )
    .environmentObject(WordRepositoryImpl())
    .frame(width: 1200, height: 800)
    .background(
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
    )
}
