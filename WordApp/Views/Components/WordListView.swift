//
//  WordListView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  单词列表组件，支持搜索、筛选和分页
//  重构版本：基于现代化布局设计规范 v1.2.0
//

import SwiftUI
import Foundation

/// Namespace Environment Key（用于共享元素过渡）
private struct NamespaceKey: EnvironmentKey {
    static let defaultValue = Namespace().wrappedValue
}

extension EnvironmentValues {
    var namespace: Namespace.ID {
        get { self[NamespaceKey.self] }
        set { self[NamespaceKey.self] = newValue }
    }
}

/// 筛选条件
public struct FilterOptions: Equatable {
    var selectedYears: Set<Int> = []
    var selectedQuestionTypes: Set<String> = []
    var selectedDifficulties: Set<String> = []
    var masteryStatus: MasteryFilter = .all
    
    // 兼容旧版本的单一选择（用于向后兼容）
    var selectedYear: Int? {
        get { selectedYears.first }
        set { selectedYears = newValue != nil ? [newValue!] : [] }
    }
    
    var selectedQuestionType: String? {
        get { selectedQuestionTypes.first }
        set { selectedQuestionTypes = newValue != nil ? [newValue!] : [] }
    }
    
    var selectedDifficulty: String? {
        get { selectedDifficulties.first }
        set { selectedDifficulties = newValue != nil ? [newValue!] : [] }
    }
    
    public init(
        selectedYears: Set<Int> = [],
        selectedQuestionTypes: Set<String> = [],
        selectedDifficulties: Set<String> = [],
        masteryStatus: MasteryFilter = .all
    ) {
        self.selectedYears = selectedYears
        self.selectedQuestionTypes = selectedQuestionTypes
        self.selectedDifficulties = selectedDifficulties
        self.masteryStatus = masteryStatus
    }
    
    /// 构建标签查询字典（用于 Repository.getWordsByTags）
    func toTagsDictionary() -> [String: [String]] {
        var tags: [String: [String]] = [:]
        
        if !selectedYears.isEmpty {
            tags["year"] = selectedYears.map { String($0) }
        }
        
        if !selectedQuestionTypes.isEmpty {
            tags["question_type"] = Array(selectedQuestionTypes)
        }
        
        if !selectedDifficulties.isEmpty {
            tags["difficulty"] = Array(selectedDifficulties)
        }
        
        return tags
    }
    
    /// 是否有激活的筛选条件
    var hasActiveFilters: Bool {
        !selectedYears.isEmpty ||
        !selectedQuestionTypes.isEmpty ||
        !selectedDifficulties.isEmpty ||
        masteryStatus != .all
    }
}

/// 单词列表项视图（重构版）
/// 使用简化版 GlassCardView，支持悬停效果和快速操作按钮
public struct WordListItemView: View {
    /// 单词对象
    let word: Word
    
    /// 是否显示详细信息
    let showDetails: Bool
    
    /// 点击回调
    let onTap: (() -> Void)?
    
    /// 命名空间（用于共享元素过渡）
    let namespace: Namespace.ID
    
    /// 是否获得焦点
    let isFocused: Bool
    
    /// 显示详情回调
    let onShowDetails: ((Word) -> Void)?
    
    /// 悬停状态
    @State private var isHovered = false
    
    /// 颜色方案
    @Environment(\.colorScheme) var colorScheme
    
    /// 单词仓库（用于上下文菜单操作）
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 难词服务（用于添加到难词）
    @StateObject private var difficultWordService = DifficultWordDeckService.shared
    
    /// 词书服务（用于管理难词词书）
    @StateObject private var deckService = DeckService()
    
    /// 语音合成器（用于发音）
    @State private var speechSynthesizer = NSSpeechSynthesizer()
    
    /// 是否在难词列表中
    @State private var isInHardWords: Bool = false
    
    /// 初始化
    public init(
        word: Word,
        showDetails: Bool = true,
        namespace: Namespace.ID,
        isFocused: Bool = false,
        onTap: (() -> Void)? = nil,
        onShowDetails: ((Word) -> Void)? = nil
    ) {
        self.word = word
        self.showDetails = showDetails
        self.namespace = namespace
        self.isFocused = isFocused
        self.onTap = onTap
        self.onShowDetails = onShowDetails
    }
    
    public var body: some View {
        Button(action: {
            onTap?()
        }) {
            HStack(alignment: .center, spacing: Theme.Layout.Spacing.medium) {
                // 左侧：单词和音标
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Layout.Spacing.small) {
                        Text(word.word)
                            .font(.system(.title3, design: .default))
                            .fontWeight(.bold)
                            .foregroundColor(Theme.Colors.textPrimary)
                            .matchedGeometryEffect(id: "word_title_\(word.id ?? 0)", in: namespace)
                        
                        // 高频词图标（频率 > 3）
                        if word.frequency > 3 {
                            Image(systemName: "flame.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.orange, Color.red],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .symbolRenderingMode(.hierarchical)
                        }
                        
                        if let phonetic = word.phonetic {
                            Text("[\(phonetic)]")
                                .font(.system(.caption, design: .default))
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    // 中间：简短释义（限一行）
                    if showDetails {
                        Text(shortMeaning)
                            .font(.system(.body, design: .default))
                            .foregroundColor(Theme.Colors.textSecondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                }
                
                Spacer()
                
                // 右侧：频率标签和掌握状态图标
                HStack(spacing: Theme.Layout.Spacing.small) {
                    // 频率标签（彩色小胶囊样式）
                    frequencyBadge
                    
                    // 掌握状态图标
                    if word.isMastered {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Theme.Colors.success, Theme.Colors.success.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                    }
                    
                    // 快速操作按钮（悬停时显示）
                    if isHovered {
                        quickActionButtons
                            .transition(.opacity.combined(with: .scale))
                    }
                }
            }
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .frame(minHeight: 48) // 减小行高度，提高信息密度
            .background(
                // 简化版 GlassCardView：默认 thinMaterial，悬停时 regularMaterial
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                    .fill(isHovered ? Material.regularMaterial : Material.thinMaterial)
            )
            .overlay(
                // 悬停时显示 1px 白色高光边框
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                    .stroke(
                        isHovered ? Color.white.opacity(0.3) : Color.clear,
                        lineWidth: 1
                    )
            )
            .overlay(
                // 焦点环
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                    .stroke(
                        isFocused ? Theme.Colors.primary.opacity(0.6) : Color.clear,
                        lineWidth: isFocused ? 3 : 0
                    )
            )
            .shadow(
                color: isFocused ? Theme.Colors.primary.opacity(0.3) : Theme.Colors.shadow,
                radius: isFocused ? 8 : (isHovered ? 6 : 2),
                x: 0,
                y: isFocused ? 4 : (isHovered ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
        .matchedGeometryEffect(id: "word_card_\(word.id ?? 0)", in: namespace)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .wordCardContextMenu(
            word: word,
            state: WordCardContextMenuState(
                isMastered: word.isMastered,
                isInHardWords: isInHardWords
            ),
            actions: WordCardContextMenuActions(
                onMarkAsMastered: {
                    markAsMastered()
                },
                onUnmarkAsMastered: {
                    unmarkAsMastered()
                },
                onAddToHardWords: {
                    addToHardWords()
                },
                onRemoveFromHardWords: {
                    removeFromHardWords()
                },
                onPronounce: {
                    pronounceWord()
                },
                onCopy: {
                    copyToClipboard()
                },
                onShowDetails: {
                    onShowDetails?(word)
                }
            )
        )
        .onAppear {
            checkIfInHardWords()
        }
    }
    
    /// 简短释义（用于中间显示）
    private var shortMeaning: String {
        if let posMeanings = word.posMeanings, !posMeanings.isEmpty {
            // 优先使用 posMeanings
            let firstPos = posMeanings.keys.sorted().first ?? ""
            let meanings = posMeanings[firstPos] ?? []
            if !meanings.isEmpty {
                return "\(firstPos) \(meanings.first ?? "")"
            }
        } else if let pos = word.pos, let meanings = word.meanings, !pos.isEmpty && !meanings.isEmpty {
            // 向后兼容
            return "\(pos.first ?? "") \(meanings.first ?? "")"
        }
        return ""
    }
    
    /// 频率标签（彩色小胶囊样式）
    private var frequencyBadge: some View {
        let frequency = word.frequency
        let color: Color = {
            if frequency >= 50 {
                return .blue
            } else if frequency >= 20 {
                return .indigo
            } else if frequency >= 10 {
                return .purple
            } else {
                return .gray
            }
        }()
        
        return Text("\(frequency)")
            .font(.system(.caption2, design: .rounded))
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
    }
    
    /// 快速操作按钮组
    private var quickActionButtons: some View {
        HStack(spacing: Theme.Layout.Spacing.small) {
            // 发音按钮
            Button(action: {
                pronounceWord()
            }) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .buttonStyle(.plain)
            .help("发音")
            
            // 编辑按钮（显示详情）
            Button(action: {
                onShowDetails?(word)
            }) {
                Image(systemName: "pencil")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .buttonStyle(.plain)
            .help("编辑")
            
            // 删除按钮（从当前词书移除）
            Button(action: {
                // TODO: 实现删除功能
            }) {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.Colors.error)
            }
            .buttonStyle(.plain)
            .help("删除")
        }
        .padding(.horizontal, Theme.Layout.Padding.small)
        .padding(.vertical, Theme.Layout.Spacing.tiny)
        .background(
            Capsule()
                .fill(Material.thinMaterial)
        )
    }
    
    // MARK: - 上下文菜单操作
    
    /// 标记为已掌握
    private func markAsMastered() {
        guard let wordId = word.id else { return }
        Task {
            do {
                try await repository.markWordsAsMastered(wordIds: [wordId])
            } catch {
                print("标记为已掌握失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 取消标记为已掌握
    private func unmarkAsMastered() {
        guard let wordId = word.id else { return }
        Task {
            do {
                try await repository.unmarkWordsAsMastered(wordIds: [wordId])
            } catch {
                print("取消标记为已掌握失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 添加到难词
    private func addToHardWords() {
        Task {
            do {
                // 先确保难词词书存在
                _ = try await difficultWordService.generateDifficultWordDeck()
                
                // 获取难词词书
                let allDecks = try await deckService.getAllDecks()
                if let difficultDeck = allDecks.first(where: { $0.name == DifficultWordDeckConstants.deckName && $0.isAutoGenerated }),
                   let deckId = difficultDeck.id,
                   let wordId = word.id {
                    try await deckService.addWordsToDeck(deckId: deckId, wordIds: [wordId])
                    await MainActor.run {
                        isInHardWords = true
                    }
                }
            } catch {
                print("添加到难词失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 从难词中移除
    private func removeFromHardWords() {
        Task {
            do {
                let allDecks = try await deckService.getAllDecks()
                if let difficultDeck = allDecks.first(where: { $0.name == DifficultWordDeckConstants.deckName && $0.isAutoGenerated }),
                   let deckId = difficultDeck.id,
                   let wordId = word.id {
                    try await deckService.removeWordsFromDeck(deckId: deckId, wordIds: [wordId])
                    await MainActor.run {
                        isInHardWords = false
                    }
                }
            } catch {
                print("从难词中移除失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 发音
    private func pronounceWord() {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking()
        }
        speechSynthesizer.startSpeaking(word.word)
    }
    
    /// 复制到剪贴板
    private func copyToClipboard() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(word.word, forType: .string)
    }
    
    /// 检查是否在难词列表中
    private func checkIfInHardWords() {
        Task {
            do {
                let allDecks = try await deckService.getAllDecks()
                if let difficultDeck = allDecks.first(where: { $0.name == DifficultWordDeckConstants.deckName && $0.isAutoGenerated }),
                   let deckId = difficultDeck.id,
                   let wordId = word.id {
                    let deckWords = try await deckService.getDeckWords(deckId: deckId)
                    await MainActor.run {
                        isInHardWords = deckWords.contains { $0.id == wordId }
                    }
                }
            } catch {
                // 忽略错误
            }
        }
    }
}

/// 筛选选项协议
public protocol FilterOption: Hashable {
    var displayName: String { get }
}

/// 年份筛选选项
extension Int: FilterOption {
    public var displayName: String {
        "\(self)年"
    }
}

/// 字符串筛选选项
extension String: FilterOption {
    public var displayName: String {
        self
    }
}

/// 筛选弹出框视图
/// 使用 .popover 和 .ultraThinMaterial 背景，圆角 12pt
public struct FilterPopoverView<Option: FilterOption>: View {
    /// 标题
    let title: String
    
    /// 选项列表
    let options: [Option]
    
    /// 选中的选项集合
    @Binding var selectedOptions: Set<Option>
    
    /// 初始化
    public init(
        title: String,
        options: [Option],
        selectedOptions: Binding<Set<Option>>
    ) {
        self.title = title
        self.options = options
        self._selectedOptions = selectedOptions
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
            // 标题
            Text(title)
                .font(.system(.headline, design: .default))
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.horizontal, Theme.Layout.Padding.medium)
                .padding(.top, Theme.Layout.Padding.medium)
            
            // 选项列表
            ScrollView {
                VStack(spacing: Theme.Layout.Spacing.tiny) {
                    ForEach(options, id: \.self) { option in
                        filterOptionRow(option: option)
                    }
                }
                .padding(.horizontal, Theme.Layout.Padding.medium)
                .padding(.vertical, Theme.Layout.Padding.small)
            }
            .frame(maxHeight: 300)
        }
        .frame(width: 240)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Material.ultraThinMaterial)
        )
    }
    
    /// 筛选选项行（带 Checkmark）
    private func filterOptionRow(option: Option) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                if selectedOptions.contains(option) {
                    selectedOptions.remove(option)
                } else {
                    selectedOptions.insert(option)
                }
            }
        }) {
            HStack(spacing: Theme.Layout.Spacing.small) {
                // Checkmark 图标
                Image(systemName: selectedOptions.contains(option) ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(selectedOptions.contains(option) ? Theme.Colors.primary : Theme.Colors.textSecondary)
                    .symbolRenderingMode(.hierarchical)
                
                // 选项文本
                Text(option.displayName)
                    .font(.system(.body, design: .default))
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Spacer()
            }
            .padding(.horizontal, Theme.Layout.Padding.small)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.small)
                    .fill(selectedOptions.contains(option) ? Theme.Colors.primary.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

/// 胶囊形状的 Toggle 按钮
struct CapsuleToggleButton: View {
    let title: String
    @Binding var isOn: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isOn.toggle()
                action()
            }
        }) {
            Text(title)
                .font(.system(.caption, design: .default))
                .fontWeight(.medium)
                .foregroundColor(isOn ? .white : Theme.Colors.textPrimary)
                .padding(.horizontal, Theme.Layout.Padding.medium)
                .padding(.vertical, Theme.Layout.Padding.small)
                .background(
                    Capsule()
                        .fill(
                            isOn
                                ? LinearGradient(
                                    colors: [Theme.Colors.primary, Theme.Colors.primary.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(
                                    colors: [Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )
                )
                .overlay(
                    Capsule()
                        .stroke(
                            isOn ? Color.clear : Theme.Colors.border,
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

/// 单词列表视图（重构版 - 增强版）
public struct WordListView: View {
    /// 单词列表
    let words: [Word]
    
    /// 搜索关键词
    @Binding var searchText: String
    
    /// 筛选选项
    @Binding var filterOptions: FilterOptions
    
    /// 是否显示搜索栏
    let showSearchBar: Bool
    
    /// 是否显示筛选栏
    let showFilterBar: Bool
    
    /// 单词项点击回调
    let onWordTap: ((Word) -> Void)?
    
    /// 可用年份
    let availableYears: [Int]
    
    /// 可用题型
    let availableQuestionTypes: [String]
    
    /// 可用难度
    let availableDifficulties: [String]
    
    /// 命名空间（用于共享元素过渡）
    @Namespace private var namespace
    
    /// 从环境获取命名空间（如果存在）
    @Environment(\.namespace) private var environmentNamespace
    
    /// 焦点状态（用于键盘导航）
    @FocusState private var focusedWordId: Int?
    
    /// 颜色方案
    @Environment(\.colorScheme) var colorScheme
    
    /// 视图模型（处理排序、分组、分页）
    @StateObject private var viewModel = WordListViewModel()
    
    /// 筛选弹出框状态
    @State private var showMasteryStatusFilter = false
    @State private var showYearFilter = false
    @State private var showQuestionTypeFilter = false
    @State private var showDifficultyFilter = false
    
    /// 滚动到指定位置的 ID
    @State private var scrollToId: String?
    
    /// 分组后的单词列表（缓存）
    @State private var cachedGroupedWords: [WordGroup] = []
    
    /// 统计信息（缓存）
    @State private var cachedStatistics: WordListStatistics = WordListStatistics(totalCount: 0, highFrequencyCount: 0, masteredCount: 0)
    
    /// 筛选后的单词列表
    private var filteredWords: [Word] {
        var result = words
        
        // 应用搜索（优先匹配单词本身，其次匹配释义）
        if !searchText.isEmpty {
            let lowerQuery = searchText.lowercased()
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
    
    /// 获取分组后的单词列表（使用缓存）
    private var groupedWords: [WordGroup] {
        cachedGroupedWords
    }
    
    /// 获取统计信息（使用缓存）
    private var statistics: WordListStatistics {
        cachedStatistics
    }
    
    /// 更新分组和统计信息（使用 Task 确保在下一个 run loop 执行，避免视图更新期间发布更改）
    private func updateGroupedWordsAndStatistics() {
        Task { @MainActor in
            // 更新 ViewModel 的单词列表
            viewModel.setWords(filteredWords)
            
            // 计算分组和统计信息
            let newGroupedWords = viewModel.getGroupedWords()
            let newStatistics = viewModel.getStatistics()
            
            // 更新缓存（这会触发视图更新，但不在视图计算期间）
            cachedGroupedWords = newGroupedWords
            cachedStatistics = newStatistics
        }
    }
    
    /// 初始化
    public init(
        words: [Word],
        searchText: Binding<String> = .constant(""),
        filterOptions: Binding<FilterOptions> = .constant(FilterOptions()),
        showSearchBar: Bool = true,
        showFilterBar: Bool = true,
        availableYears: [Int] = [],
        availableQuestionTypes: [String] = [],
        availableDifficulties: [String] = [],
        onWordTap: ((Word) -> Void)? = nil
    ) {
        self.words = words
        self._searchText = searchText
        self._filterOptions = filterOptions
        self.showSearchBar = showSearchBar
        self.showFilterBar = showFilterBar
        self.availableYears = availableYears
        self.availableQuestionTypes = availableQuestionTypes
        self.availableDifficulties = availableDifficulties
        self.onWordTap = onWordTap
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // 搜索栏（固定在顶部）
            if showSearchBar {
                VStack(spacing: Theme.Layout.Spacing.small) {
                    searchBarView
                    
                    // 排序菜单和统计摘要
                    HStack {
                        // 排序菜单
                        sortMenuView
                        
                        Spacer()
                        
                        // 统计摘要
                        statisticsView
                    }
                }
                .padding(.horizontal, Theme.Layout.Padding.medium)
                .padding(.vertical, Theme.Layout.Padding.medium)
            }
            
            // 筛选工具栏
            if showFilterBar {
                filterToolbarView
                    .padding(.horizontal, Theme.Layout.Padding.medium)
                    .padding(.vertical, Theme.Layout.Padding.small)
            }
            
            // 单词列表
            if filteredWords.isEmpty {
                // 空状态
                emptyStateView
            } else {
                listView
            }
        }
        .frame(maxWidth: 1000) // 响应式最大宽度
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
        .onAppear {
            // 初始化时更新分组和统计
            updateGroupedWordsAndStatistics()
        }
        .onChange(of: filteredWords) { _ in
            // 当筛选结果变化时，重置加载数量并更新分组
            viewModel.resetLoadedCount()
            updateGroupedWordsAndStatistics()
        }
        .onChange(of: viewModel.sortOption) { _ in
            // 当排序方式变化时，重置加载数量并更新分组
            withAnimation(.easeInOut(duration: 0.3)) {
                viewModel.resetLoadedCount()
                updateGroupedWordsAndStatistics()
            }
        }
    }
    
    /// 搜索栏视图（使用 GlassTextField）
    private var searchBarView: some View {
        GlassTextField("搜索单词或释义...", text: $searchText, icon: "magnifyingglass")
    }
    
    /// 排序菜单视图（使用固定 Frame 和 Popover 防止布局跳动）
    private var sortMenuView: some View {
        HStack(spacing: Theme.Layout.Spacing.small) {
            Text("排序:")
                .font(.system(.caption, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary)
            
            // 使用新的 SortPickerView，固定尺寸防止布局跳动
            SortPickerView(selection: $viewModel.sortOption)
        }
        // 固定整个 HStack 的尺寸，进一步防止布局跳动
        .frame(height: 32)
    }
    
    /// 统计摘要视图
    private var statisticsView: some View {
        let stats = statistics
        return HStack(spacing: Theme.Layout.Spacing.medium) {
            Text("共找到 \(stats.totalCount) 个单词")
                .font(.system(.caption, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary)
            
            if stats.highFrequencyCount > 0 {
                Text("• \(stats.highFrequencyCount) 个高频词")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(Theme.Colors.primary)
            }
            
            Text("• \(Int(stats.masteredPercentage))% 已掌握")
                .font(.system(.caption, design: .rounded))
                .foregroundColor(Theme.Colors.success)
        }
    }
    
    /// 筛选工具栏视图（胶囊形状 Toggle 按钮）
    private var filterToolbarView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Layout.Spacing.medium) {
                // 掌握状态筛选
                CapsuleToggleButton(
                    title: filterOptions.masteryStatus.rawValue,
                    isOn: Binding(
                        get: { filterOptions.masteryStatus != .all },
                        set: { _ in }
                    )
                ) {
                    showMasteryStatusFilter = true
                }
                .popover(isPresented: $showMasteryStatusFilter) {
                    // 掌握状态选择器（简化版）
                    VStack(spacing: Theme.Layout.Spacing.small) {
                        ForEach(MasteryFilter.allCases, id: \.self) { status in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    filterOptions.masteryStatus = status
                                    showMasteryStatusFilter = false
                                }
                            }) {
                                HStack {
                                    Text(status.rawValue)
                                    if filterOptions.masteryStatus == status {
                                        Spacer()
                                        Image(systemName: "checkmark")
                                            .foregroundColor(Theme.Colors.primary)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                    .frame(width: 160)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Material.ultraThinMaterial)
                    )
                }
                
                // 年份筛选按钮
                CapsuleToggleButton(
                    title: filterOptions.selectedYears.isEmpty ? "年份" : "年份(\(filterOptions.selectedYears.count))",
                    isOn: Binding(
                        get: { !filterOptions.selectedYears.isEmpty },
                        set: { _ in }
                    )
                ) {
                    showYearFilter = true
                }
                .popover(isPresented: $showYearFilter) {
                    FilterPopoverView<Int>(
                        title: "选择年份",
                        options: availableYears,
                        selectedOptions: Binding(
                            get: { filterOptions.selectedYears },
                            set: { newSet in
                                filterOptions.selectedYears = newSet
                            }
                        )
                    )
                }
                
                // 题型筛选按钮
                CapsuleToggleButton(
                    title: filterOptions.selectedQuestionTypes.isEmpty ? "题型" : "题型(\(filterOptions.selectedQuestionTypes.count))",
                    isOn: Binding(
                        get: { !filterOptions.selectedQuestionTypes.isEmpty },
                        set: { _ in }
                    )
                ) {
                    showQuestionTypeFilter = true
                }
                .popover(isPresented: $showQuestionTypeFilter) {
                    FilterPopoverView<String>(
                        title: "选择题型",
                        options: availableQuestionTypes,
                        selectedOptions: Binding(
                            get: { filterOptions.selectedQuestionTypes },
                            set: { newSet in
                                filterOptions.selectedQuestionTypes = newSet
                            }
                        )
                    )
                }
                
                // 难度筛选按钮
                CapsuleToggleButton(
                    title: filterOptions.selectedDifficulties.isEmpty ? "难度" : "难度(\(filterOptions.selectedDifficulties.count))",
                    isOn: Binding(
                        get: { !filterOptions.selectedDifficulties.isEmpty },
                        set: { _ in }
                    )
                ) {
                    showDifficultyFilter = true
                }
                .popover(isPresented: $showDifficultyFilter) {
                    FilterPopoverView<String>(
                        title: "选择难度",
                        options: availableDifficulties,
                        selectedOptions: Binding(
                            get: { filterOptions.selectedDifficulties },
                            set: { newSet in
                                filterOptions.selectedDifficulties = newSet
                            }
                        )
                    )
                }
                
                // 清除筛选按钮
                if filterOptions.hasActiveFilters {
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            filterOptions = FilterOptions()
                        }
                    }) {
                        HStack(spacing: Theme.Layout.Spacing.tiny) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12, weight: .medium))
                            Text("清除筛选")
                                .font(.system(.caption, design: .default))
                        }
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(.horizontal, Theme.Layout.Padding.small)
                        .padding(.vertical, Theme.Layout.Spacing.tiny)
                        .background(
                            Capsule()
                                .fill(Material.thinMaterial)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    /// 是否有激活的筛选条件
    private var hasActiveFilters: Bool {
        filterOptions.hasActiveFilters
    }
    
    /// 空状态视图（使用 EmptyStateView）
    private var emptyStateView: some View {
        EmptyStateView(
            title: searchText.isEmpty && !hasActiveFilters ? "暂无单词" : "未找到匹配的单词",
            description: searchText.isEmpty && !hasActiveFilters
                ? "当前词书中还没有单词，请先添加单词或导入词书。"
                : "尝试调整搜索条件或筛选选项，看看能否找到你想要的内容。",
            actionTitle: hasActiveFilters ? "清除筛选" : nil,
            onAction: hasActiveFilters ? {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    filterOptions = FilterOptions()
                    searchText = ""
                }
            } : nil,
            iconType: .magnifyingGlass
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.Layout.Padding.large)
    }
    
    /// 列表视图（使用分组和无限滚动）
    private var listView: some View {
        ZStack(alignment: .trailing) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                        ForEach(groupedWords) { group in
                            // 分组标题
                            if groupedWords.count > 1 {
                                sectionHeader(title: group.title)
                                    .id("section_\(group.id)")
                            }
                            
                            // 分组内的单词列表
                            ForEach(group.words) { word in
                                WordListItemView(
                                    word: word,
                                    namespace: environmentNamespace,
                                    isFocused: focusedWordId == (word.id ?? 0),
                                    onTap: {
                                        onWordTap?(word)
                                    },
                                    onShowDetails: { word in
                                        onWordTap?(word)
                                    }
                                )
                                .focused($focusedWordId, equals: word.id ?? 0)
                                .id("word_\(word.id ?? 0)")
                                .transition(.opacity.combined(with: .move(edge: .leading)))
                            }
                        }
                        
                        // 无限滚动触发器
                        if viewModel.hasMore() {
                            loadingMoreView
                                .onAppear {
                                    viewModel.loadMore()
                                }
                        }
                    }
                    .padding(.horizontal, Theme.Layout.Padding.medium)
                    .padding(.vertical, Theme.Layout.Padding.medium)
                }
                .onAppear {
                    // 默认聚焦第一个单词
                    if let firstGroup = groupedWords.first,
                       let firstWord = firstGroup.words.first,
                       focusedWordId == nil {
                        focusedWordId = firstWord.id ?? 0
                    }
                }
                .onChange(of: groupedWords) { newGroups in
                    // 当列表更新时，保持焦点或聚焦第一个
                    let allWords = newGroups.flatMap { $0.words }
                    if let currentId = focusedWordId, allWords.contains(where: { $0.id == currentId }) {
                        // 保持当前焦点
                    } else if let firstGroup = newGroups.first, let firstWord = firstGroup.words.first {
                        focusedWordId = firstWord.id ?? 0
                    }
                }
                .onChange(of: scrollToId) { id in
                    if let id = id {
                        DispatchQueue.main.async {
                            withAnimation {
                                proxy.scrollTo(id, anchor: .top)
                            }
                            scrollToId = nil
                        }
                    }
                }
                .onKeyPress(.upArrow) {
                    navigateUp()
                    return .handled
                }
                .onKeyPress(.downArrow) {
                    navigateDown()
                    return .handled
                }
                .onKeyPress(.return) {
                    let allWords = groupedWords.flatMap { $0.words }
                    if let focusedId = focusedWordId, let word = allWords.first(where: { $0.id == focusedId }) {
                        onWordTap?(word)
                    }
                    return .handled
                }
            }
            
            // 快速导航索引（仅在字母排序时显示）
            if viewModel.sortOption == .alphabetical {
                alphabetIndexView
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: groupedWords.count)
    }
    
    /// 分组标题
    private func sectionHeader(title: String) -> some View {
        Text(title)
            .font(.system(.headline, design: .rounded))
            .fontWeight(.semibold)
            .foregroundColor(Theme.Colors.textPrimary)
            .padding(.horizontal, Theme.Layout.Padding.small)
            .padding(.vertical, Theme.Layout.Spacing.tiny)
            .background(
                Capsule()
                    .fill(Material.thinMaterial)
            )
    }
    
    /// 加载更多视图
    private var loadingMoreView: some View {
        HStack {
            Spacer()
            ProgressView()
                .scaleEffect(0.8)
            Text("加载更多...")
                .font(.system(.caption, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary)
            Spacer()
        }
        .padding(.vertical, Theme.Layout.Padding.medium)
    }
    
    /// 字母索引视图（快速导航）
    private var alphabetIndexView: some View {
        VStack(spacing: Theme.Layout.Spacing.tiny) {
            ForEach(viewModel.getAlphabetIndex(), id: \.self) { letter in
                Button(action: {
                    scrollToLetter(letter)
                }) {
                    Text(letter)
                        .font(.system(.caption2, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.plain)
                .help("跳转到 \(letter)")
            }
        }
        .padding(.vertical, Theme.Layout.Padding.small)
        .padding(.horizontal, Theme.Layout.Spacing.tiny)
        .background(
            Capsule()
                .fill(Material.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(Theme.Colors.border.opacity(0.2), lineWidth: 1)
                )
        )
        .padding(.trailing, Theme.Layout.Padding.small)
    }
    
    /// 滚动到指定字母
    private func scrollToLetter(_ letter: String) {
        // 找到该字母的分组
        if let group = groupedWords.first(where: { $0.id == letter }) {
            scrollToId = "section_\(group.id)"
        }
    }
    
    /// 向上导航
    private func navigateUp() {
        let allWords = groupedWords.flatMap { $0.words }
        guard let currentId = focusedWordId,
              let currentIndex = allWords.firstIndex(where: { $0.id == currentId }),
              currentIndex > 0 else {
            return
        }
        let previousWord = allWords[currentIndex - 1]
        focusedWordId = previousWord.id ?? 0
        
        // 滚动到可见区域
        scrollToId = "word_\(previousWord.id ?? 0)"
    }
    
    /// 向下导航
    private func navigateDown() {
        let allWords = groupedWords.flatMap { $0.words }
        guard let currentId = focusedWordId,
              let currentIndex = allWords.firstIndex(where: { $0.id == currentId }),
              currentIndex < allWords.count - 1 else {
            // 如果到达底部，尝试加载更多
            if viewModel.hasMore() {
                viewModel.loadMore()
            }
            return
        }
        let nextWord = allWords[currentIndex + 1]
        focusedWordId = nextWord.id ?? 0
        
        // 滚动到可见区域
        scrollToId = "word_\(nextWord.id ?? 0)"
    }
}

/// 单词列表预览
#Preview {
    struct PreviewWrapper: View {
        @State var searchText = ""
        @State var filterOptions = FilterOptions()
        
        let sampleWords = [
            Word(
                word: "example",
                frequency: 100,
                tags: ["year": [AnyCodable.string("2018")], "question_type": [AnyCodable.string("reading")]],
                pos: ["n.", "v."],
                meanings: ["例子", "示例"],
                phonetic: "ɪɡˈzæmpəl",
                examples: ["This is an example."],
                isMastered: false
            ),
            Word(
                word: "test",
                frequency: 50,
                tags: ["year": [AnyCodable.string("2019")], "question_type": [AnyCodable.string("reading")]],
                pos: ["n.", "v."],
                meanings: ["测试", "试验"],
                phonetic: "test",
                examples: ["This is a test."],
                isMastered: true
            )
        ]
        
        var body: some View {
            WordListView(
                words: sampleWords,
                searchText: $searchText,
                filterOptions: $filterOptions,
                showSearchBar: true,
                showFilterBar: true,
                availableYears: Array(2010...2025),
                availableQuestionTypes: ["阅读", "翻译", "完型填空"],
                availableDifficulties: ["简单", "中等", "困难"]
            ) { word in
                print("Tapped word: \(word.word)")
            }
            .frame(width: 900, height: 600)
        }
    }
    
    return PreviewWrapper()
}
