//
//  WordDetailView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  单词详情视图，展示完整的单词信息
//  重构版本：基于现代化布局设计规范 v1.2.0，参考"万词王"风格
//  全屏感查阅体验：英雄级页眉、智能释义排版、全局侧边导航
//

import SwiftUI

/// 单词详情视图
public struct WordDetailView: View {
    /// 单词 ID
    let wordId: Int64
    
    /// 单词ID列表（可选，用于导航）
    let wordIds: [Int64]?
    
    /// 当前单词在列表中的索引（可选，用于导航）
    let currentIndex: Int?
    
    /// 单词列表（从ID列表加载）
    @State private var wordList: [Word]?
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 导航协调器
    @EnvironmentObject var navigationCoordinator: NavigationCoordinator
    
    /// 当前单词 ID（可变的，用于切换单词）
    @State private var currentWordId: Int64
    
    /// 单词对象
    @State private var word: Word?
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 命名空间（用于共享元素过渡）
    @Namespace private var namespace
    
    /// 从环境获取命名空间（如果存在）
    @Environment(\.namespace) private var environmentNamespace
    
    /// 颜色方案
    @Environment(\.colorScheme) var colorScheme
    
    /// 是否收藏
    @State private var isFavorited = false
    
    /// 是否显示庆祝效果
    @State private var showCelebration = false
    
    /// 语音合成器（用于发音）
    @State private var speechSynthesizer = NSSpeechSynthesizer()
    
    /// 是否正在发音
    @State private var isSpeaking = false
    
    /// 翻页动画状态
    @State private var transitionDirection: TransitionDirection = .none
    
    /// 滚动代理（用于切换单词时重置滚动位置）
    @State private var scrollProxy: ScrollViewProxy?
    
    /// 过渡方向枚举
    private enum TransitionDirection {
        case none
        case leading
        case trailing
    }
    
    /// 初始化
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - wordIds: 单词ID列表（可选，用于导航）
    ///   - currentIndex: 当前索引（可选，用于导航）
    public init(wordId: Int64, wordIds: [Int64]? = nil, currentIndex: Int? = nil) {
        self.wordId = wordId
        self.wordIds = wordIds
        self.currentIndex = currentIndex
        self._currentWordId = State(initialValue: wordId)
    }
    
    public var body: some View {
        ZStack {
            // 背景渐变
            backgroundGradient
            
            // 主内容
            ScrollViewReader { proxy in
                ScrollView {
                    ZStack {
                        VStack(spacing: Theme.Layout.Spacing.extraLarge) {
                            if isLoading {
                                // 加载状态
                                loadingView
                            } else if let word = word {
                                // 单词信息（带翻页动画）
                                wordContentView(word: word)
                                    .id("word_content_\(word.id ?? 0)")
                                    .transition(
                                        transitionDirection == .leading
                                            ? .move(edge: .leading).combined(with: .opacity)
                                            : transitionDirection == .trailing
                                            ? .move(edge: .trailing).combined(with: .opacity)
                                            : .opacity
                                    )
                            } else if let error = errorMessage {
                                // 错误状态
                                errorView(message: error)
                            } else {
                                // 空状态
                                emptyStateView
                            }
                        }
                        .padding(.horizontal, Theme.Layout.Padding.large)
                        .padding(.vertical, Theme.Layout.Spacing.extraLarge)
                        .frame(maxWidth: 900) // 响应式最大宽度
                        .frame(maxWidth: .infinity) // 确保内容居中
                        
                        // 全局侧边导航按钮（放在内容区域内）
                        if let word = word, let wordList = wordList {
                            // 计算当前索引（优先使用状态，其次使用传入的索引，最后从列表中查找）
                            let computedIndex: Int? = {
                                if let stateIndex = currentIndexState {
                                    return stateIndex
                                } else if let providedIndex = currentIndex {
                                    return providedIndex
                                } else if let wordId = word.id,
                                          let index = wordList.firstIndex(where: { $0.id == wordId }) {
                                    return index
                                }
                                return nil
                            }()
                            
                            if let index = computedIndex {
                                navigationButtons(wordList: wordList, currentIndex: index)
                            }
                        }
                    }
                }
                .onAppear {
                    scrollProxy = proxy
                }
            }
            
            // 底部悬浮操作栏
            if let word = word {
                floatingActionBar(word: word)
            }
            
            // 庆祝效果（纸屑）
            ConfettiView(isActive: $showCelebration)
                .allowsHitTesting(false)
        }
        .background(backgroundGradient)
        .navigationTitle(word?.word ?? "单词详情")
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: word?.id)
        .onAppear {
            currentWordId = wordId
            currentIndexState = currentIndex
            loadWordList()
            loadWord()
        }
        .onChange(of: wordId) { newValue in
            // 当从外部传入新的 wordId 时，更新当前单词 ID
            if newValue != currentWordId {
                currentWordId = newValue
                loadWord()
            }
        }
        .onKeyPress(.leftArrow) {
            navigateToPrevious()
            return .handled
        }
        .onKeyPress(.rightArrow) {
            navigateToNext()
            return .handled
        }
    }
    
    // MARK: - 背景渐变
    
    /// 背景渐变（MeshGradient 效果）
    private var backgroundGradient: some View {
        ZStack {
            // 基础渐变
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
            
            // MeshGradient 氛围灯效果（使用多个带高斯模糊的圆形）
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.blue.opacity(0.08),
                            Color.purple.opacity(0.05),
                            Color.clear
                        ],
                        center: .topTrailing,
                        startRadius: 100,
                        endRadius: 500
                    )
                )
                .frame(width: 800, height: 800)
                .offset(x: 200, y: -200)
                .blur(radius: 120)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.purple.opacity(0.06),
                            Color.blue.opacity(0.03),
                            Color.clear
                        ],
                        center: .bottomLeading,
                        startRadius: 100,
                        endRadius: 600
                    )
                )
                .frame(width: 1000, height: 1000)
                .offset(x: -300, y: 400)
                .blur(radius: 150)
        }
        .ignoresSafeArea()
    }
    
    // MARK: - 单词内容视图
    
    /// 单词内容视图
    @ViewBuilder
    private func wordContentView(word: Word) -> some View {
        // 1. 英雄页眉区
        heroHeaderView(word: word)
        
        // 2. 核心释义区
        definitionsView(word: word)
        
        // 3. 标签与例句
        metadataAndExamplesView(word: word)
    }
    
    // MARK: - 英雄页眉区
    
    /// 英雄页眉区（横跨全宽、超大单词展示 + 音标 + 发音按钮）
    private func heroHeaderView(word: Word) -> some View {
        VStack(spacing: 0) {
            // 背景 MeshGradient 效果
            ZStack {
                // 基础渐变
                LinearGradient(
                    colors: [
                        Theme.Colors.primary.opacity(0.08),
                        Theme.Colors.primary.opacity(0.04),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // MeshGradient 氛围灯效果
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Theme.Colors.primary.opacity(0.12),
                                Theme.Colors.primary.opacity(0.06),
                                Color.clear
                            ],
                            center: .topTrailing,
                            startRadius: 50,
                            endRadius: 300
                        )
                    )
                    .frame(width: 600, height: 600)
                    .offset(x: 100, y: -100)
                    .blur(radius: 80)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 200) // 从 280 减小到 200
            
            // 内容层（使用 ultraThinMaterial 确保通透感）
            VStack(spacing: Theme.Layout.Spacing.medium) {
                // 单词（超大、圆润、粗体，但减小尺寸）
                Text(word.word)
                    .font(.system(size: 42, weight: .bold, design: .rounded)) // 从 56 减小到 42
                    .foregroundColor(Theme.Colors.textPrimary)
                    .matchedGeometryEffect(id: "word_title_\(word.id ?? 0)", in: environmentNamespace)
                
                // 音标与发音按钮（并排）
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    if let phonetic = word.phonetic {
                        Text("[\(phonetic)]")
                            .font(.system(size: 18, design: .rounded)) // 从 20 减小到 18
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    // 发音按钮（圆形，带悬停动效）
                    Button(action: {
                        pronounceWord(word.word)
                    }) {
                        Image(systemName: isSpeaking ? "speaker.wave.2.fill" : "speaker.wave.2")
                            .font(.system(size: 18, weight: .semibold)) // 从 20 减小到 18
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Theme.Colors.primary,
                                        Theme.Colors.primary.opacity(0.7)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                            .frame(width: 44, height: 44) // 从 48 减小到 44
                            .background(
                                Circle()
                                    .fill(Material.ultraThinMaterial)
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                LinearGradient(
                                                    colors: [
                                                        Theme.Colors.primary.opacity(0.3),
                                                        Theme.Colors.primary.opacity(0.1)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1.5
                                            )
                                    )
                            )
                            .shadow(
                                color: Theme.Colors.primary.opacity(0.2),
                                radius: 8,
                                x: 0,
                                y: 4
                            )
                    }
                    .buttonStyle(.plain)
                    .hoverEffect(scale: 1.1, shadowRadius: 12)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSpeaking)
                }
                
                // 掌握状态和频率（次要信息）
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    if word.isMastered {
                        Label("已掌握", systemImage: "checkmark.circle.fill")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(Theme.Colors.success)
                    }
                    
                    Text("频率: \(word.frequency)")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            .padding(.horizontal, Theme.Layout.Padding.large)
            .padding(.vertical, Theme.Layout.Padding.large) // 从 extraLarge 改为 large
            .frame(maxWidth: .infinity)
            .background(
                Material.ultraThinMaterial
                    .opacity(0.6)
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .matchedGeometryEffect(id: "word_card_\(word.id ?? 0)", in: environmentNamespace)
    }
    
    // MARK: - 核心释义区
    
    /// 核心释义区（词性标签 + 释义，使用 ultraThinMaterial 和微弱投影）
    private func definitionsView(word: Word) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.large) {
            Text("释义")
                .font(.system(.title2, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.textPrimary)
            
            // 优先使用 posMeanings
            if let posMeanings = word.posMeanings, !posMeanings.isEmpty {
                ForEach(Array(posMeanings.keys.sorted()), id: \.self) { pos in
                    if let meanings = posMeanings[pos], !meanings.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                            // 词性标签（精致的高亮胶囊）
                            posCapsule(pos: pos)
                            
                            // 释义列表（增加行间距，确保呼吸感）
                            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                                ForEach(Array(meanings.enumerated()), id: \.offset) { index, meaning in
                                    HStack(alignment: .top, spacing: Theme.Layout.Spacing.small) {
                                        // 序号圆点
                                        Circle()
                                            .fill(Theme.Colors.primary.opacity(0.3))
                                            .frame(width: 6, height: 6)
                                            .padding(.top, 8)
                                        
                                        Text(meaning)
                                            .font(.system(.body, design: .default))
                                            .foregroundColor(Theme.Colors.textPrimary)
                                            .lineSpacing(6) // 增加行间距
                                        
                                        Spacer()
                                    }
                                }
                            }
                        }
                        .padding(.bottom, Theme.Layout.Spacing.medium)
                    }
                }
            } else if let pos = word.pos, let meanings = word.meanings, !pos.isEmpty && !meanings.isEmpty {
                // 向后兼容
                ForEach(Array(zip(pos.indices, pos)), id: \.0) { index, posItem in
                    if index < meanings.count {
                        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                            posCapsule(pos: posItem)
                            
                            HStack(alignment: .top, spacing: Theme.Layout.Spacing.small) {
                                Circle()
                                    .fill(Theme.Colors.primary.opacity(0.3))
                                    .frame(width: 6, height: 6)
                                    .padding(.top, 8)
                                
                                Text(meanings[index])
                                    .font(.system(.body, design: .default))
                                    .foregroundColor(Theme.Colors.textPrimary)
                                    .lineSpacing(6)
                                
                                Spacer()
                            }
                        }
                        .padding(.bottom, Theme.Layout.Spacing.medium)
                    }
                }
            }
        }
        .padding(Theme.Layout.Spacing.extraLarge)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Material.ultraThinMaterial)
                .shadow(
                    color: Theme.Colors.shadow.opacity(0.1),
                    radius: 8,
                    x: 0,
                    y: 2
                )
        )
    }
    
    /// 词性标签（精致的高亮胶囊，模仿万词王风格）
    private func posCapsule(pos: String) -> some View {
        let color: Color = {
            switch pos.lowercased() {
            case "n.", "noun":
                return .blue
            case "v.", "verb":
                return .green
            case "adj.", "adjective":
                return .orange
            case "adv.", "adverb":
                return .purple
            default:
                return Theme.Colors.primary
            }
        }()
        
        return Text(pos)
            .font(.system(.subheadline, design: .rounded))
            .fontWeight(.semibold)
            .foregroundColor(color)
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                color.opacity(0.2),
                                color.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        Capsule()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        color.opacity(0.4),
                                        color.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
            .shadow(
                color: color.opacity(0.1),
                radius: 4,
                x: 0,
                y: 2
            )
    }
    
    // MARK: - 标签与例句
    
    /// 标签与例句视图
    private func metadataAndExamplesView(word: Word) -> some View {
        VStack(spacing: Theme.Layout.Spacing.large) {
            // 标签信息（芯片化样式）
            if !word.tags.isEmpty {
                tagsView(word: word)
            }
            
            // 例句展示
            if let examples = word.examples, !examples.isEmpty {
                examplesView(examples: examples, word: word.word)
            }
        }
    }
    
    /// 标签视图（芯片化样式）
    private func tagsView(word: Word) -> some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 18,
            padding: 24
        ) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("标签信息")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                // 标签芯片网格
                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ],
                    spacing: Theme.Layout.Spacing.medium
                ) {
                    ForEach(Array(word.tags.keys.sorted()), id: \.self) { tagType in
                        if let values = word.tags[tagType] {
                            tagChip(
                                type: tagType,
                                values: values
                            )
                        }
                    }
                }
            }
        }
    }
    
    /// 标签芯片（玻璃芯片样式）
    private func tagChip(type: String, values: [AnyCodable]) -> some View {
        let (icon, label) = tagTypeInfo(type)
        let displayValues = values.compactMap { $0.stringValue }.joined(separator: ", ")
        
        return HStack(spacing: Theme.Layout.Spacing.small) {
            // 图标
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Theme.Colors.primary)
                .symbolRenderingMode(.hierarchical)
            
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                Text(label)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text(displayValues)
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(Theme.Colors.textPrimary)
            }
            
            Spacer()
        }
        .padding(Theme.Layout.Padding.medium)
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                .fill(Material.thinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .stroke(Theme.Colors.border.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    /// 标签类型信息
    private func tagTypeInfo(_ tagType: String) -> (icon: String, label: String) {
        switch tagType {
        case "year":
            return ("calendar", "年份")
        case "question_type":
            return ("doc.text", "题型")
        case "difficulty":
            return ("chart.bar", "难度")
        default:
            return ("tag", tagType)
        }
    }
    
    /// 例句视图
    private func examplesView(examples: [String], word: String) -> some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 18,
            padding: 24
        ) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("例句")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.large) {
                    ForEach(Array(examples.enumerated()), id: \.offset) { index, example in
                        exampleRow(example: example, word: word, index: index)
                    }
                }
            }
        }
    }
    
    /// 例句行
    private func exampleRow(example: String, word: String, index: Int) -> some View {
        HStack(alignment: .top, spacing: Theme.Layout.Spacing.medium) {
            // 序号
            Text("\(index + 1)")
                .font(.system(.caption, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.primary)
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(Theme.Colors.primary.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                // 英文例句（单词加粗高亮）
                Text(highlightWord(in: example, word: word))
                    .font(.system(.body, design: .default))
                    .foregroundColor(Theme.Colors.textPrimary)
                    .lineSpacing(4)
                
                // 中文翻译（次要颜色，如果有）
                // 注意：当前 Word 模型可能没有中文翻译字段，这里预留
            }
            
            Spacer()
            
            // 微型播放图标
            Button(action: {
                pronounceWord(example)
            }) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Theme.Colors.primary.opacity(0.7))
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)
            .hoverEffect(scale: 1.1, shadowRadius: 8)
        }
        .padding(Theme.Layout.Padding.medium)
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                .fill(Material.thinMaterial)
        )
    }
    
    /// 高亮单词（在例句中）
    private func highlightWord(in text: String, word: String) -> AttributedString {
        var attributedString = AttributedString(text)
        
        // 查找单词（不区分大小写）
        if let range = attributedString.range(of: word, options: .caseInsensitive) {
            attributedString[range].font = .system(.body, design: .default).bold()
            attributedString[range].foregroundColor = Theme.Colors.primary
        }
        
        return attributedString
    }
    
    // MARK: - 全局侧边导航按钮
    
    /// 全局侧边导航按钮（左右切换，放在内容区域内）
    @ViewBuilder
    private func navigationButtons(wordList: [Word], currentIndex: Int) -> some View {
        HStack {
            // 左侧：上一个按钮（放在内容区域左侧）
            if currentIndex > 0 {
                Button(action: {
                    navigateToPrevious()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Theme.Colors.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Material.ultraThinMaterial)
                                .overlay(
                                    Circle()
                                        .stroke(Theme.Colors.border.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .shadow(
                            color: Theme.Colors.shadow.opacity(0.1),
                            radius: 8,
                            x: 0,
                            y: 2
                        )
                }
                .buttonStyle(.plain)
                .hoverEffect(scale: 1.1, shadowRadius: 12)
            }
            
            Spacer()
            
            // 右侧：下一个按钮（放在内容区域右侧）
            if currentIndex < wordList.count - 1 {
                Button(action: {
                    navigateToNext()
                }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Theme.Colors.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Material.ultraThinMaterial)
                                .overlay(
                                    Circle()
                                        .stroke(Theme.Colors.border.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .shadow(
                            color: Theme.Colors.shadow.opacity(0.1),
                            radius: 8,
                            x: 0,
                            y: 2
                        )
                }
                .buttonStyle(.plain)
                .hoverEffect(scale: 1.1, shadowRadius: 12)
            }
        }
        .frame(maxWidth: 900) // 限制在内容区域内
        .padding(.horizontal, Theme.Layout.Padding.large)
        .frame(maxWidth: .infinity) // 确保居中
        .allowsHitTesting(true)
    }
    
    /// 当前索引（可变的，用于切换单词）
    @State private var currentIndexState: Int?
    
    /// 导航到上一个单词（在同一视图内切换）
    private func navigateToPrevious() {
        guard let wordList = wordList else { return }
        
        // 计算当前索引
        let index: Int = {
            if let providedIndex = currentIndexState ?? currentIndex {
                return providedIndex
            } else if let wordId = word?.id,
                      let foundIndex = wordList.firstIndex(where: { $0.id == wordId }) {
                return foundIndex
            }
            return 0
        }()
        
        guard index > 0 else { return }
        
        let previousIndex = index - 1
        let previousWord = wordList[previousIndex]
        
        guard let previousWordId = previousWord.id else { return }
        
        // 设置过渡方向
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            transitionDirection = .leading
        }
        
        // 更新当前索引状态
        currentIndexState = previousIndex
        
        // 更新当前单词 ID（这会触发 onChange，重新加载单词）
        currentWordId = Int64(previousWordId)
        loadWord()
        
        // 重置滚动位置
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            scrollProxy?.scrollTo("word_content_\(previousWordId)", anchor: .top)
        }
        
        // 重置过渡方向
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation {
                transitionDirection = .none
            }
        }
    }
    
    /// 导航到下一个单词（在同一视图内切换）
    private func navigateToNext() {
        guard let wordList = wordList else { return }
        
        // 计算当前索引
        let index: Int = {
            if let providedIndex = currentIndexState ?? currentIndex {
                return providedIndex
            } else if let wordId = word?.id,
                      let foundIndex = wordList.firstIndex(where: { $0.id == wordId }) {
                return foundIndex
            }
            return 0
        }()
        
        guard index < wordList.count - 1 else { return }
        
        let nextIndex = index + 1
        let nextWord = wordList[nextIndex]
        
        guard let nextWordId = nextWord.id else { return }
        
        // 设置过渡方向
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            transitionDirection = .trailing
        }
        
        // 更新当前索引状态
        currentIndexState = nextIndex
        
        // 更新当前单词 ID（这会触发 onChange，重新加载单词）
        currentWordId = Int64(nextWordId)
        loadWord()
        
        // 重置滚动位置
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            scrollProxy?.scrollTo("word_content_\(nextWordId)", anchor: .top)
        }
        
        // 重置过渡方向
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation {
                transitionDirection = .none
            }
        }
    }
    
    // MARK: - 底部悬浮操作栏
    
    /// 底部悬浮操作栏（掌握标记悬浮在底部）
    private func floatingActionBar(word: Word) -> some View {
        VStack {
            Spacer()
            
            // 标记为已掌握切换开关（胶囊操作条）
            Button(action: {
                toggleMasteryStatus(word: word)
            }) {
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    Image(systemName: word.isMastered ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18, weight: .semibold))
                    
                    Text(word.isMastered ? "已掌握" : "标记为已掌握")
                        .font(.system(.body, design: .rounded))
                        .fontWeight(.semibold)
                }
                .foregroundColor(word.isMastered ? .white : Theme.Colors.textPrimary)
                .padding(.horizontal, Theme.Layout.Padding.large)
                .padding(.vertical, Theme.Layout.Padding.medium)
                .background(
                    Capsule()
                        .fill(
                            word.isMastered
                                ? LinearGradient(
                                    colors: [
                                        Theme.Colors.success,
                                        Theme.Colors.success.opacity(0.8)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(
                                    colors: [
                                        Color(NSColor.controlBackgroundColor),
                                        Color(NSColor.controlBackgroundColor).opacity(0.9)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )
                        .overlay(
                            Capsule()
                                .stroke(
                                    word.isMastered ? Color.clear : Theme.Colors.border.opacity(0.3),
                                    lineWidth: 1.5
                                )
                        )
                )
                .shadow(
                    color: word.isMastered ? Theme.Colors.success.opacity(0.3) : Theme.Colors.shadow,
                    radius: word.isMastered ? 12 : 8,
                    x: 0,
                    y: word.isMastered ? 4 : 2
                )
            }
            .buttonStyle(.plain)
            .hoverEffect(scale: 1.02, shadowRadius: 10)
            .padding(.horizontal, Theme.Layout.Padding.large)
            .padding(.bottom, Theme.Layout.Padding.large)
        }
        .allowsHitTesting(true)
    }
    
    // MARK: - 辅助方法
    
    /// 发音
    private func pronounceWord(_ text: String) {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking()
            isSpeaking = false
        } else {
            isSpeaking = true
            speechSynthesizer.startSpeaking(text)
            
            // 监听发音完成
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(text.count) * 0.1) {
                isSpeaking = false
            }
        }
    }
    
    /// 切换掌握状态
    private func toggleMasteryStatus(word: Word) {
        var updatedWord = word
        let wasMastered = updatedWord.isMastered
        updatedWord.isMastered.toggle()
        
        // 震动反馈和庆祝效果（如果从未掌握变为已掌握）
        if !wasMastered && updatedWord.isMastered {
            // macOS 震动反馈
            #if os(macOS)
            if #available(macOS 14.0, *) {
                NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
            }
            #endif
            
            // 显示庆祝效果
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                showCelebration = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    showCelebration = false
                }
            }
        }
        
        Task {
            do {
                try await Task {
                    try repository.updateWord(updatedWord)
                }.value
                
                await MainActor.run {
                    self.word = updatedWord
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    // MARK: - 其他视图
    
    /// 加载视图
    private var loadingView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            ProgressView()
            Text("正在加载...")
                .font(.system(.body, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 400)
    }
    
    /// 错误视图
    private func errorView(message: String) -> some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.error)
            
            Text("加载失败")
                .font(.system(.title2, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text(message)
                .font(.system(.body, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Button("重试") {
                loadWord()
            }
            .buttonStyle(ModernButtonStyle(icon: "arrow.clockwise"))
        }
        .padding(Theme.Layout.Padding.large)
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        EmptyStateView(
            title: "未找到单词",
            description: "该单词不存在或已被删除",
            iconType: .magnifyingGlass
        )
        .frame(maxWidth: .infinity, minHeight: 400)
    }
    
    /// 加载单词列表（从ID列表）
    private func loadWordList() {
        guard let wordIds = wordIds, !wordIds.isEmpty else {
            wordList = nil
            return
        }
        
        Task {
            do {
                var loadedWords: [Word] = []
                for wordId in wordIds {
                    let word = try await Task {
                        try repository.getWord(id: wordId)
                    }.value
                    
                    if let word = word {
                        loadedWords.append(word)
                    }
                }
                
                await MainActor.run {
                    self.wordList = loadedWords
                }
            } catch {
                // 如果加载失败，wordList 保持为 nil
                await MainActor.run {
                    self.wordList = nil
                }
            }
        }
    }
    
    /// 加载单词
    private func loadWord() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let loadedWord = try await Task {
                    try repository.getWord(id: currentWordId)
                }.value
                
                await MainActor.run {
                    if let word = loadedWord {
                        self.word = word
                    } else {
                        self.errorMessage = "单词不存在"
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

#if os(macOS)
import AppKit
#endif

/// 单词详情视图预览
#Preview {
    NavigationStack {
        WordDetailView(wordId: 1)
            .environmentObject(WordRepositoryImpl())
    }
    .frame(width: 1000, height: 800)
}
