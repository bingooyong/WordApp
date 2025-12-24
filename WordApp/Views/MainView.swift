//
//  MainView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  主视图，应用根视图，使用 NavigationSplitView 创建侧边栏布局
//

import SwiftUI

/// 导航菜单项枚举
enum NavigationItem: String, CaseIterable, Identifiable {
    case learning = "学习"
    case wordCard = "单词卡片"
    case wordList = "单词列表"
    case feedbackHistory = "自评历史"
    case decks = "词书"
    case statistics = "统计"
    case learningCalendar = "学习日历"
    case importData = "导入数据"
    case my = "我的"
    case settings = "设置"
    case help = "帮助"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .learning:
            return "book.fill"
        case .wordCard:
            return "rectangle.stack.fill"
        case .wordList:
            return "list.bullet"
        case .feedbackHistory:
            return "checkmark.circle.fill"
        case .decks:
            return "square.stack.fill"
        case .statistics:
            return "chart.bar.fill"
        case .learningCalendar:
            return "calendar"
        case .importData:
            return "arrow.down.circle.fill"
        case .my:
            return "person.fill"
        case .settings:
            return "gearshape.fill"
        case .help:
            return "questionmark.circle.fill"
        }
    }
}

/// 主视图
/// 应用的根视图，使用 NavigationSplitView 创建侧边栏布局
public struct MainView: View {
    /// 导航协调器
    @EnvironmentObject var navigationCoordinator: NavigationCoordinator
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 选中的导航项
    @State private var selectedItem: NavigationItem? = .learning
    
    /// 侧边栏可见性
    @State private var sidebarVisibility: NavigationSplitViewVisibility = .automatic
    
    public init() {}
    
    public var body: some View {
        NavigationSplitView(columnVisibility: $sidebarVisibility) {
            // 侧边栏 - 导航菜单
            sidebarView
        } detail: {
            // 内容区 - 根据选中的菜单项显示不同内容
            detailView
        }
        .navigationSplitViewStyle(.balanced)
        .background(KeyboardShortcutHandler(
            onCommandN: {
                selectedItem = .importData
            },
            onCommandComma: {
                selectedItem = .settings
            }
        ))
    }
    
    /// 侧边栏视图
    private var sidebarView: some View {
        List(selection: $selectedItem) {
            ForEach(NavigationItem.allCases) { item in
                NavigationLink(value: item) {
                    Label(item.rawValue, systemImage: item.icon)
                        .font(Theme.Fonts.body)
                }
                .tag(item)
            }
        }
        .navigationTitle("MBA 背单词")
        .listStyle(.sidebar)
        .frame(minWidth: 200)
    }
    
    /// 内容区视图
    @ViewBuilder
    private var detailView: some View {
        if let selected = selectedItem {
            // StudyDashboardView 内部有自己的 NavigationStack，不需要外层再包裹
            switch selected {
            case .learning:
                StudyDashboardView()
            case .wordCard:
                NavigationStack {
                    WordCardView()
                }
            case .wordList:
                WordListPage()
            case .feedbackHistory:
                NavigationStack {
                    UserFeedbackHistoryView()
                }
            case .decks:
                NavigationStack {
                    DeckManagementView()
                        .environmentObject(repository)
                }
            case .statistics:
                NavigationStack {
                    StatisticsView()
                }
            case .learningCalendar:
                NavigationStack {
                    StudyCalendarView()
                }
            case .importData:
                NavigationStack {
                    ImportView()
                }
            case .my:
                NavigationStack {
                    MyView()
                }
            case .settings:
                NavigationStack {
                    SettingsView()
                        .environmentObject(repository)
                }
            case .help:
                NavigationStack {
                    HelpView()
                }
            }
        } else {
            // 默认显示学习看板（StudyDashboardView 内部有自己的 NavigationStack）
            StudyDashboardView()
        }
    }
}

/// 单词列表页面
struct WordListPage: View {
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 导航协调器
    @EnvironmentObject var navigationCoordinator: NavigationCoordinator
    
    /// 命名空间（用于共享元素过渡）
    @Namespace private var namespace
    
    /// 单词列表
    @State private var words: [Word] = []
    
    /// 搜索文本
    @State private var searchText: String = ""
    
    /// 防抖后的搜索文本
    @State private var debouncedSearchText: String = ""
    
    /// 筛选选项
    @State private var filterOptions = FilterOptions()
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 搜索结果数量
    @State private var resultCount: Int = 0
    
    /// 搜索任务（用于防抖）
    @State private var searchTask: Task<Void, Never>? = nil
    
    /// 搜索缓存
    @State private var searchCache: [String: [Word]] = [:]
    
    /// 可用年份列表
    @State private var availableYears: [Int] = []
    
    /// 可用题型列表
    @State private var availableQuestionTypes: [String] = []
    
    /// 可用难度列表
    @State private var availableDifficulties: [String] = []
    
    /// 显示年份筛选 Sheet
    @State private var showYearFilterSheet = false
    
    /// 显示题型筛选 Sheet
    @State private var showQuestionTypeFilterSheet = false
    
    /// 显示难度筛选 Sheet
    @State private var showDifficultyFilterSheet = false
    
    var body: some View {
        NavigationStack(path: $navigationCoordinator.path) {
            VStack(spacing: 0) {
                if isLoading {
                    loadingView
                } else if let error = errorMessage {
                    errorView(message: error)
                } else {
                    WordListView(
                        words: words,
                        searchText: $searchText,
                        filterOptions: $filterOptions,
                        showSearchBar: true,
                        showFilterBar: true,
                        availableYears: availableYears,
                        availableQuestionTypes: availableQuestionTypes,
                        availableDifficulties: availableDifficulties
                    ) { word in
                        // 计算筛选后的单词列表（用于导航）
                        let filteredWords = getFilteredWords()
                        if let index = filteredWords.firstIndex(where: { $0.id == word.id }) {
                            // 提取单词ID列表
                            let wordIds = filteredWords.compactMap { $0.id }.map { Int64($0) }
                            // 导航到单词详情页，传递单词ID列表和索引
                            navigationCoordinator.navigate(to: .wordDetail(
                                wordId: Int64(word.id ?? 0),
                                wordIds: wordIds,
                                currentIndex: index
                            ))
                        } else {
                            // 如果找不到索引，只传递 wordId
                            navigationCoordinator.navigate(to: .wordDetail(
                                wordId: Int64(word.id ?? 0),
                                wordIds: nil,
                                currentIndex: nil
                            ))
                        }
                    }
                    .environment(\.namespace, namespace)
                    
                    // 搜索结果数量显示
                    if !searchText.isEmpty || filterOptions.hasActiveFilters {
                        HStack {
                            Spacer()
                            Text("找到 \(resultCount) 个单词")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                                .padding(.horizontal, Theme.Layout.Padding.medium)
                                .padding(.vertical, Theme.Layout.Padding.small)
                        }
                        .background(Theme.Colors.secondaryBackground)
                    }
                }
            }
            .background(Theme.Colors.background)
            .navigationTitle("单词列表")
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .wordDetail(let wordId, let wordIds, let currentIndex):
                    WordDetailView(
                        wordId: wordId,
                        wordIds: wordIds,
                        currentIndex: currentIndex
                    )
                    .environment(\.namespace, namespace)
                    .environmentObject(repository)
                    .environmentObject(navigationCoordinator)
                default:
                    EmptyView()
                }
            }
        }
        .onAppear {
            loadAvailableTags()
            performSearch()
        }
        .onChange(of: searchText) { newValue in
            // 防抖：延迟 300ms 后执行搜索
            searchTask?.cancel()
            searchTask = Task {
                try? await Task.sleep(nanoseconds: 300_000_000) // 300ms
                if !Task.isCancelled {
                    await MainActor.run {
                        debouncedSearchText = newValue
                    }
                }
            }
        }
        .onChange(of: debouncedSearchText) { _ in
            performSearch()
        }
        .onChange(of: filterOptions) { _ in
            performSearch()
        }
        .sheet(isPresented: $showYearFilterSheet) {
            YearFilterSheet(
                selectedYears: $filterOptions.selectedYears,
                availableYears: availableYears
            )
        }
        .sheet(isPresented: $showQuestionTypeFilterSheet) {
            TagFilterSheet(
                title: "题型",
                selectedValues: $filterOptions.selectedQuestionTypes,
                options: availableQuestionTypes,
                displayNames: [
                    "reading": "阅读",
                    "translation": "翻译",
                    "cloze": "完形",
                    "writing": "写作"
                ]
            )
        }
        .sheet(isPresented: $showDifficultyFilterSheet) {
            TagFilterSheet(
                title: "难度",
                selectedValues: $filterOptions.selectedDifficulties,
                options: availableDifficulties,
                displayNames: nil
            )
        }
    }
    
    /// 加载视图
    private var loadingView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            ProgressView()
            Text("正在搜索...")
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
                performSearch()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
            .padding(.top, Theme.Layout.Padding.medium)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    /// 获取筛选后的单词列表（用于导航）
    private func getFilteredWords() -> [Word] {
        var result = words
        
        // 应用搜索（优先匹配单词本身，其次匹配释义）
        if !debouncedSearchText.isEmpty {
            let lowerQuery = debouncedSearchText.lowercased()
            result = result.filter { word in
                // 优先匹配单词本身
                if word.word.lowercased().contains(lowerQuery) {
                    return true
                }
                // 其次匹配释义
                if word.meanings?.contains(where: { $0.lowercased().contains(lowerQuery) }) ?? false {
                    return true
                }
                return false
            }
        }
        
        // 应用筛选（支持多选）
        if !filterOptions.selectedYears.isEmpty {
            result = result.filter { word in
                word.tags["year"]?.contains { tagValue in
                    if case .int(let year) = tagValue {
                        return filterOptions.selectedYears.contains(year)
                    } else if case .string(let yearStr) = tagValue, let year = Int(yearStr) {
                        return filterOptions.selectedYears.contains(year)
                    }
                    return false
                } ?? false
            }
        }
        
        if !filterOptions.selectedQuestionTypes.isEmpty {
            result = result.filter { word in
                word.tags["question_type"]?.contains { tagValue in
                    let tagStr = tagValue.stringValueForFilter
                    return filterOptions.selectedQuestionTypes.contains(tagStr)
                } ?? false
            }
        }
        
        if !filterOptions.selectedDifficulties.isEmpty {
            result = result.filter { word in
                word.tags["difficulty"]?.contains { tagValue in
                    let tagStr = tagValue.stringValueForFilter
                    return filterOptions.selectedDifficulties.contains(tagStr)
                } ?? false
            }
        }
        
        // 应用掌握状态筛选
        switch filterOptions.masteryStatus {
        case .mastered:
            result = result.filter { $0.isMastered }
        case .unmastered:
            result = result.filter { !$0.isMastered }
        case .all:
            break
        }
        
        return result
    }
    
    /// 执行搜索
    private func performSearch() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                var result: [Word] = []
                
                // 构建查询条件
                let tags = filterOptions.toTagsDictionary()
                
                // 如果有标签筛选，使用 getWordsByTags
                if !tags.isEmpty {
                    result = try await Task {
                        try repository.getWordsByTags(tags: tags)
                    }.value
                } else {
                    // 否则获取所有单词
                    result = try await Task {
                        try repository.getAllWords()
                    }.value
                }
                
                // 应用掌握状态筛选
                switch filterOptions.masteryStatus {
                case .mastered:
                    result = result.filter { $0.isMastered }
                case .unmastered:
                    result = result.filter { !$0.isMastered }
                case .all:
                    break
                }
                
                // 应用文本搜索（如果有）
                if !debouncedSearchText.isEmpty {
                    // 使用 Repository 的 searchWords 方法，或在结果中筛选
                    let searchResults = try await Task {
                        try repository.searchWords(query: debouncedSearchText)
                    }.value
                    
                    // 取交集（如果已有标签筛选结果）
                    if !tags.isEmpty {
                        let searchWordIds = Set(searchResults.compactMap { $0.id })
                        result = result.filter { word in
                            word.id != nil && searchWordIds.contains(word.id!)
                        }
                    } else {
                        result = searchResults
                    }
                }
                
                await MainActor.run {
                    self.words = result
                    self.resultCount = result.count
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
    
    /// 加载可用标签（年份、题型、难度）
    private func loadAvailableTags() {
        Task {
            do {
                // 获取所有单词以提取标签
                let allWords = try await Task {
                    try repository.getAllWords()
                }.value
                
                // 提取年份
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
                
                // 提取题型
                var questionTypes = Set<String>()
                for word in allWords {
                    if let typeTags = word.tags["question_type"] {
                        for tagValue in typeTags {
                            questionTypes.insert(tagValue.stringValueForFilter)
                        }
                    }
                }
                
                // 提取难度
                var difficulties = Set<String>()
                for word in allWords {
                    if let difficultyTags = word.tags["difficulty"] {
                        for tagValue in difficultyTags {
                            difficulties.insert(tagValue.stringValueForFilter)
                        }
                    }
                }
                
                await MainActor.run {
                    self.availableYears = Array(years).sorted()
                    self.availableQuestionTypes = Array(questionTypes).sorted()
                    self.availableDifficulties = Array(difficulties).sorted()
                }
            } catch {
                // 忽略错误，使用默认值
            }
        }
    }
}



/// 统计页面
struct StatisticsView: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: Theme.Layout.Spacing.large) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 64))
                .foregroundColor(Theme.Colors.primary)
                .padding(.top, Theme.Layout.Spacing.extraLarge)
            
            Text("学习统计")
                .font(Theme.Fonts.largeTitle)
                .fontWeight(.bold)
            
            Text("此功能正在开发中...")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.horizontal, Theme.Layout.Padding.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background)
    }
}

/// 年份筛选 Sheet
struct YearFilterSheet: View {
    @Binding var selectedYears: Set<Int>
    let availableYears: [Int]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            YearFilterView(
                selectedYears: $selectedYears,
                availableYears: availableYears
            )
            .padding(Theme.Layout.Padding.medium)
            .navigationTitle("选择年份")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
        .frame(width: 400, height: 500)
    }
}

/// 标签筛选 Sheet
struct TagFilterSheet: View {
    let title: String
    @Binding var selectedValues: Set<String>
    let options: [String]
    let displayNames: [String: String]?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            TagFilterView(
                title: title,
                selectedValues: $selectedValues,
                options: options,
                displayNames: displayNames
            )
            .padding(Theme.Layout.Padding.medium)
            .navigationTitle("选择\(title)")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
        .frame(width: 400, height: 500)
    }
}

/// 主视图预览
#Preview {
    MainView()
        .environmentObject(NavigationCoordinator.shared)
        .environmentObject(WordRepositoryImpl())
}
