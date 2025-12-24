//
//  WordCardView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  重构版本 v2.0：沉浸式设计，零滚动，菲茨定律优化
//  遵循"现代化布局设计规范 v1.2.0"
//

import SwiftUI
import AppKit

// MARK: - 卡片样式设置

/// 卡片样式设置结构体
struct CardStyleSettings: Codable {
    var fontSize: String = "medium"  // "small", "medium", "large"
    var colorTheme: String = "auto"  // "light", "dark", "auto"
    
    static let `default` = CardStyleSettings()
}

/// 卡片样式管理器
class CardStyleManager: ObservableObject {
    static let shared = CardStyleManager()
    
    @Published var settings: CardStyleSettings {
        didSet {
            saveSettings()
        }
    }
    
    private let settingsKey = "WordCardStyleSettings"
    
    private init() {
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(CardStyleSettings.self, from: data) {
            self.settings = decoded
        } else {
            self.settings = CardStyleSettings.default
        }
    }
    
    private func saveSettings() {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: settingsKey)
        }
    }
    
    /// 获取字体大小
    func getFontSize(for type: FontType) -> Font {
        let baseSize: CGFloat
        switch settings.fontSize {
        case "small":
            baseSize = type == .word ? 36 : (type == .title ? 18 : 14)
        case "large":
            baseSize = type == .word ? 56 : (type == .title ? 24 : 18)
        default: // medium
            baseSize = type == .word ? 48 : (type == .title ? 20 : 16)
        }
        return .system(size: baseSize, weight: type == .word ? .bold : .regular)
    }
    
    enum FontType {
        case word
        case title
        case body
    }
}

// MARK: - 词性胶囊颜色配置

/// 词性颜色配置
private struct POSColorConfig {
    /// 获取词性渐变色
    static func gradient(for pos: String) -> LinearGradient {
        let colors = getColors(for: pos)
        return LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// 获取词性颜色对
    static func getColors(for pos: String) -> [Color] {
        let posLower = pos.lowercased()
        if posLower.contains("n.") || posLower.contains("noun") {
            // 名词：靛蓝渐变
            return [Color(hex: "667eea"), Color(hex: "764ba2")]
        } else if posLower.contains("v.") || posLower.contains("verb") {
            // 动词：亮蓝渐变
            return [Color(hex: "00d2ff"), Color(hex: "3a7bd5")]
        } else if posLower.contains("adj.") || posLower.contains("adjective") {
            // 形容词：金橙渐变
            return [Color(hex: "f093fb"), Color(hex: "f5576c")]
        } else if posLower.contains("adv.") || posLower.contains("adverb") {
            // 副词：紫色渐变
            return [Color(hex: "a18cd1"), Color(hex: "fbc2eb")]
        } else if posLower.contains("prep.") || posLower.contains("preposition") {
            // 介词：粉色渐变
            return [Color(hex: "ff9a9e"), Color(hex: "fecfef")]
        } else {
            // 默认：主题色渐变
            return [Theme.Colors.primary, Theme.Colors.primary.opacity(0.7)]
        }
    }
}

// MARK: - 颜色扩展

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - 单词卡片视图

/// 单词卡片视图
/// 重构版本 v2.0：沉浸式设计，零滚动，菲茨定律优化
public struct WordCardView: View {
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 卡片样式管理器
    @StateObject private var styleManager = CardStyleManager.shared
    
    /// 用户反馈服务
    @StateObject private var feedbackService = UserFeedbackService()
    
    /// 单词列表
    @State private var words: [Word] = []
    
    /// 当前单词索引
    @State private var currentIndex: Int = 0
    
    /// 卡片翻转状态
    @State private var isFlipped: Bool = false
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 自评统计
    @State private var feedbackStats = FeedbackStats()
    
    /// 当前单词的自评状态
    @State private var currentWordFeedback: UserFeedback? = nil
    
    /// 自评按钮点击动画状态
    @State private var feedbackButtonScale: [FeedbackType: CGFloat] = [:]
    
    /// 自评按钮按下状态
    @State private var feedbackButtonPressed: [FeedbackType: Bool] = [:]
    
    /// 自评按钮悬停状态
    @State private var feedbackButtonHovered: [FeedbackType: Bool] = [:]
    
    /// 当前单词的标记状态
    @State private var isMastered: Bool = false
    
    /// 标记操作状态
    @State private var isMarking: Bool = false
    
    /// 语音合成器（用于播放单词发音）
    @State private var speechSynthesizer = NSSpeechSynthesizer()
    
    /// 是否自动翻转卡片（在自评后）
    @State private var autoFlipAfterFeedback = true
    
    /// 卡片滑动动画状态
    @State private var cardOffset: CGFloat = 0
    @State private var cardOpacity: Double = 1.0
    @State private var isTransitioning = false
    
    /// 卡片状态：挑战态 vs 结果态
    @State private var isResultMode = false
    
    /// 确认按钮悬停状态
    @State private var confirmButtonHovered = false
    
    /// 颜色方案
    @Environment(\.colorScheme) var colorScheme
    
    /// 初始单词索引（可选）
    let initialIndex: Int?
    
    /// 是否使用随机抽词模式（默认 true，跨词库全局随机）
    let useRandomMode: Bool
    
    /// 初始化方法
    /// - Parameters:
    ///   - initialIndex: 初始单词索引（可选）
    ///   - useRandomMode: 是否使用随机抽词模式（默认 true）
    public init(initialIndex: Int? = nil, useRandomMode: Bool = true) {
        self.initialIndex = initialIndex
        self.useRandomMode = useRandomMode
    }
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Layer 1: 视网膜级动态背景
                atmosphericBackground
                
                // Layer 2: 主内容（零滚动布局）
                if isLoading {
                    loadingView
                } else if let error = errorMessage {
                    errorView(message: error)
                } else if words.isEmpty {
                    emptyStateView
                } else {
                    mainContentView(geometry: geometry)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle("单词卡片")
        .onAppear {
            loadWords()
            loadFeedbackStats()
            loadMasteredStatus()
        }
        .onChange(of: currentIndex) { _ in
            loadCurrentWordFeedback()
            loadMasteredStatus()
            // 切换单词时重置为挑战态
            isResultMode = false
            isFlipped = false
        }
        // 键盘快捷键映射
        .onKeyPress(.space) {
            if isResultMode {
                nextCardWithAnimation()
            } else {
                flipCard()
            }
            return .handled
        }
        .onKeyPress(.leftArrow) {
            previousCard()
            return .handled
        }
        .onKeyPress(.rightArrow) {
            nextCard()
            return .handled
        }
        .onKeyPress(characters: CharacterSet(charactersIn: "1")) { _ in
            if !isResultMode {
                submitFeedback(type: .known)
            }
            return .handled
        }
        .onKeyPress(characters: CharacterSet(charactersIn: "2")) { _ in
            if !isResultMode {
                submitFeedback(type: .fuzzy)
            }
            return .handled
        }
        .onKeyPress(characters: CharacterSet(charactersIn: "3")) { _ in
            if !isResultMode {
                submitFeedback(type: .unknown)
            }
            return .handled
        }
    }
    
    // MARK: - Layer 1: 视网膜级动态背景
    
    /// 大气层背景（MeshGradient 风格）
    private var atmosphericBackground: some View {
        ZStack {
            // 深色渐变底层
            LinearGradient(
                colors: [
                    Color(hex: "0A0F1E"),  // 深靛蓝
                    Color(hex: "0D1321"),
                    Color(hex: "1A0B2E"),  // 幽深紫
                    Color(hex: "16082A")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // 模拟 MeshGradient 的光斑效果
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: "667eea").opacity(0.15),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 300
                    )
                )
                .frame(width: 600, height: 600)
                .offset(x: -200, y: -150)
                .blur(radius: 60)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: "764ba2").opacity(0.12),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 250
                    )
                )
                .frame(width: 500, height: 500)
                .offset(x: 200, y: 200)
                .blur(radius: 50)
            
            // 微弱的噪点纹理
            Rectangle()
                .fill(.ultraThinMaterial.opacity(0.02))
                .ignoresSafeArea()
        }
    }
    
    // MARK: - 主内容视图（零滚动布局）
    
    /// 主内容视图
    private func mainContentView(geometry: GeometryProxy) -> some View {
        let safeHeight = geometry.size.height
        let safeWidth = geometry.size.width
        
        // 计算各区域高度
        let topBarHeight: CGFloat = 60
        let bottomBarHeight: CGFloat = 140
        let contentHeight = safeHeight - topBarHeight - bottomBarHeight
        
        return VStack(spacing: 0) {
            // 顶部导航栏
            topNavigationBar
                .frame(height: topBarHeight)
            
            // 中间内容区（黄金观察区 + 智能内容控制）
            ZStack {
                // 玻璃卡片容器
                glassCardContainer(
                    width: min(safeWidth - 48, 720),
                    height: contentHeight - 40
                )
            }
            .frame(maxWidth: .infinity)
            .frame(height: contentHeight)
            
            // 底部操作栏（菲茨定律优化）
            bottomActionBar
                .frame(height: bottomBarHeight)
        }
    }
    
    // MARK: - 顶部导航栏
    
    /// 顶部导航栏
    private var topNavigationBar: some View {
        HStack {
            // 进度指示器
            HStack(spacing: 8) {
                Text("\(currentIndex + 1)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("/")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                Text("\(words.count)")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            // 导航按钮组
            HStack(spacing: 16) {
                // 上一张
                navigationButton(
                    icon: "chevron.left",
                    action: previousCard,
                    disabled: currentIndex <= 0 || isTransitioning
                )
                
                // 随机
                navigationButton(
                    icon: "shuffle",
                    action: randomCard,
                    disabled: words.count <= 1 || isTransitioning
                )
                
                // 下一张
                navigationButton(
                    icon: "chevron.right",
                    action: nextCard,
                    disabled: currentIndex >= words.count - 1 || isTransitioning
                )
            }
            
            Spacer()
            
            // 已掌握标记
            masteredToggleButton
        }
        .padding(.horizontal, 24)
    }
    
    /// 导航按钮
    private func navigationButton(icon: String, action: @escaping () -> Void, disabled: Bool) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(disabled ? .white.opacity(0.3) : .white.opacity(0.8))
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(disabled)
    }
    
    /// 已掌握切换按钮
    private var masteredToggleButton: some View {
        Button(action: toggleMasteredStatus) {
            HStack(spacing: 6) {
                Image(systemName: isMastered ? "checkmark.seal.fill" : "checkmark.seal")
                    .font(.system(size: 14, weight: .medium))
                Text(isMastered ? "已掌握" : "标记")
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(isMastered ? Color(hex: "10b981") : .white.opacity(0.6))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                ZStack {
                    if isMastered {
                        Capsule()
                            .fill(Color(hex: "10b981").opacity(0.2))
                    } else {
                        Capsule()
                            .fill(.ultraThinMaterial)
                    }
                    Capsule()
                        .stroke(
                            isMastered ? Color(hex: "10b981").opacity(0.5) : Color.white.opacity(0.1),
                            lineWidth: 0.5
                        )
                }
            )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isMarking || isTransitioning)
    }
    
    // MARK: - 玻璃卡片容器
    
    /// 玻璃卡片容器
    private func glassCardContainer(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            // 卡片内容
            cardContent(width: width, height: height)
                .offset(x: cardOffset)
                .opacity(cardOpacity)
        }
        .frame(width: width, height: height)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.2),
                                    Color.white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.5
                        )
                )
                .shadow(color: .black.opacity(0.3), radius: 30, x: 0, y: 10)
        )
        .onTapGesture {
            flipCard()
        }
    }
    
    /// 卡片内容
    private func cardContent(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            if isFlipped {
                // 背面：完整信息
                cardBackContent(width: width, height: height)
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            } else {
                // 正面：单词挑战
                cardFrontContent(width: width, height: height)
            }
        }
        .rotation3DEffect(
            .degrees(isFlipped ? 180 : 0),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.5
        )
    }
    
    // MARK: - 卡片正面（黄金观察区）
    
    /// 卡片正面内容
    private func cardFrontContent(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer()
                .frame(height: height * 0.15)
            
            // 黄金观察区：单词标题（固定在上方 1/3 处）
            if let word = currentWord {
                VStack(spacing: 16) {
                    // 自评状态徽章（如果有）
                    if let feedback = currentWordFeedback {
                        feedbackBadge(feedbackType: feedback.feedbackType)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    // 单词标题
                    Text(word.word)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                    
                    // 音标与发音
                    HStack(spacing: 12) {
                        if let phonetic = word.phonetic, !phonetic.isEmpty {
                            Text("/\(phonetic)/")
                                .font(.system(size: 20, weight: .regular, design: .serif))
                                .foregroundColor(.white.opacity(0.6))
                                .italic()
                        }
                        
                        // 发音按钮
                        pronunciationButton(word: word.word)
                    }
                    
                    // 词性胶囊
                    posTagsView(word: word)
                }
                .frame(maxWidth: width - 48)
            }
            
            Spacer()
            
            // 提示文字
            Text("点击卡片或按 Space 查看释义")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.4))
                .padding(.bottom, 24)
        }
        .frame(width: width, height: height)
    }
    
    /// 发音按钮
    private func pronunciationButton(word: String) -> some View {
        Button(action: {
            playPronunciation(word: word)
            triggerHaptic()
        }) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(.white.opacity(0.1))
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
                        )
                )
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    /// 词性胶囊视图
    private func posTagsView(word: Word) -> some View {
        let posList: [String]
        if let posMeanings = word.posMeanings {
            posList = Array(posMeanings.keys).sorted()
        } else if let pos = word.pos {
            posList = pos
        } else {
            posList = []
        }
        
        return HStack(spacing: 8) {
            ForEach(posList, id: \.self) { pos in
                Text(pos)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(POSColorConfig.gradient(for: pos))
                            .shadow(color: POSColorConfig.getColors(for: pos)[0].opacity(0.4), radius: 4, x: 0, y: 2)
                    )
            }
        }
    }
    
    /// 自评状态徽章
    private func feedbackBadge(feedbackType: FeedbackType) -> some View {
        let (color, icon, label) = getFeedbackStyle(for: feedbackType)
        
        return HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
            Text(label)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(color)
                .shadow(color: color.opacity(0.5), radius: 6, x: 0, y: 2)
        )
    }
    
    /// 获取自评类型的样式
    private func getFeedbackStyle(for type: FeedbackType) -> (color: Color, icon: String, label: String) {
        switch type {
        case .known:
            return (Color(hex: "10b981"), "checkmark.circle.fill", "认识")
        case .fuzzy:
            return (Color(hex: "f59e0b"), "questionmark.circle.fill", "模糊")
        case .unknown:
            return (Color(hex: "ef4444"), "xmark.circle.fill", "不认识")
        }
    }
    
    // MARK: - 卡片背面（智能内容控制）
    
    /// 卡片背面内容
    private func cardBackContent(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            // 顶部：单词和音标
            VStack(spacing: 12) {
                if let word = currentWord {
                    HStack(alignment: .center) {
                        Text(word.word)
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        pronunciationButton(word: word.word)
                    }
                    
                    if let phonetic = word.phonetic, !phonetic.isEmpty {
                        Text("/\(phonetic)/")
                            .font(.system(size: 18, weight: .regular, design: .serif))
                            .foregroundColor(.white.opacity(0.6))
                            .italic()
                    }
                    
                    // 词性胶囊
                    posTagsView(word: word)
                }
            }
            .padding(.top, 32)
            .padding(.bottom, 20)
            
            // 分隔线
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, .white.opacity(0.2), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
                .padding(.horizontal, 32)
            
            // 释义与例句区域（局部滚动）
            ZStack(alignment: .bottom) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        if let word = currentWord {
                            // 释义区域
                            definitionsView(word: word)
                            
                            // 例句区域
                            if let examples = word.examples, !examples.isEmpty {
                                examplesView(examples: examples)
                            }
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
                
                // 底部淡出遮罩（暗示可滚动）
                LinearGradient(
                    colors: [.clear, Color(hex: "0A0F1E").opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 40)
                .allowsHitTesting(false)
            }
            .frame(maxHeight: height - 200)
        }
        .frame(width: width, height: height)
    }
    
    /// 释义视图
    private func definitionsView(word: Word) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            if let posMeanings = word.posMeanings, !posMeanings.isEmpty {
                ForEach(Array(posMeanings.keys.sorted()), id: \.self) { pos in
                    VStack(alignment: .leading, spacing: 8) {
                        // 词性标签
                        Text(pos)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(POSColorConfig.gradient(for: pos))
                            )
                        
                        // 释义列表
                        if let meanings = posMeanings[pos] {
                            ForEach(Array(meanings.enumerated()), id: \.offset) { index, meaning in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("\(index + 1).")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(Theme.Colors.primary)
                                        .frame(width: 24, alignment: .trailing)
                                    
                                    Text(meaning)
                                        .font(.system(size: 17, weight: .regular))
                                        .foregroundColor(.white.opacity(0.9))
                                        .lineSpacing(4)
                                }
                            }
                        }
                    }
                }
            } else if let meanings = word.meanings, !meanings.isEmpty {
                ForEach(Array(meanings.enumerated()), id: \.offset) { index, meaning in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(index + 1).")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(Theme.Colors.primary)
                            .frame(width: 24, alignment: .trailing)
                        
                        Text(meaning)
                            .font(.system(size: 17, weight: .regular))
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(4)
                    }
                }
            }
        }
    }
    
    /// 例句视图
    private func examplesView(examples: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("例句")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white.opacity(0.6))
            
            ForEach(Array(examples.enumerated()), id: \.offset) { _, example in
                Text("\"\(example)\"")
                    .font(.system(size: 15, weight: .regular))
                    .italic()
                    .foregroundColor(.white.opacity(0.6))
                    .lineSpacing(4)
            }
        }
    }
    
    // MARK: - 底部操作栏（菲茨定律优化）
    
    /// 底部操作栏
    private var bottomActionBar: some View {
        VStack(spacing: 12) {
            if isResultMode {
                // 结果态：确认/下一个按钮
                confirmNextButton
            } else {
                // 挑战态：三个自评按钮
                challengeButtons
            }
            
            // 统计信息
            statsBar
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
    }
    
    /// 挑战态按钮组
    private var challengeButtons: some View {
        HStack(spacing: 16) {
            feedbackActionButton(type: .known, shortcut: "1")
            feedbackActionButton(type: .fuzzy, shortcut: "2")
            feedbackActionButton(type: .unknown, shortcut: "3")
        }
    }
    
    /// 自评操作按钮
    private func feedbackActionButton(type: FeedbackType, shortcut: String) -> some View {
        let (color, icon, label) = getFeedbackStyle(for: type)
        let isSelected = currentWordFeedback?.feedbackType == type
        let isHovered = feedbackButtonHovered[type] ?? false
        let isPressed = feedbackButtonPressed[type] ?? false
        
        return Button(action: {
            submitFeedback(type: type)
        }) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                
                HStack(spacing: 4) {
                    Text(label)
                        .font(.system(size: 14, weight: .semibold))
                    
                    // 快捷键提示
                    Text("(\(shortcut))")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isPressed ? color.opacity(0.6) : (isHovered ? color.opacity(0.9) : color.opacity(0.8))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected ? Color.white : Color.white.opacity(0.2),
                                lineWidth: isSelected ? 2 : 0.5
                            )
                    )
            )
            .shadow(
                color: color.opacity(isHovered ? 0.5 : 0.3),
                radius: isHovered ? 15 : 8,
                x: 0,
                y: isHovered ? 6 : 4
            )
            .scaleEffect(isPressed ? 0.95 : (isHovered ? 1.02 : 1.0))
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isTransitioning)
        .onHover { hovering in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                feedbackButtonHovered[type] = hovering
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    feedbackButtonPressed[type] = true
                }
                .onEnded { _ in
                    feedbackButtonPressed[type] = false
                }
        )
    }
    
    /// 确认/下一个按钮
    private var confirmNextButton: some View {
        Button(action: {
            nextCardWithAnimation()
        }) {
            HStack(spacing: 12) {
                Text("下一个")
                    .font(.system(size: 18, weight: .bold))
                
                // 快捷键提示
                HStack(spacing: 4) {
                    Image(systemName: "space")
                        .font(.system(size: 12, weight: .medium))
                    Text("Space")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.6))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(.white.opacity(0.1))
                )
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Theme.Colors.primary,
                                Theme.Colors.primary.opacity(0.8)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                    )
            )
            .shadow(
                color: Theme.Colors.primary.opacity(confirmButtonHovered ? 0.5 : 0.3),
                radius: confirmButtonHovered ? 20 : 12,
                x: 0,
                y: confirmButtonHovered ? 8 : 4
            )
            .scaleEffect(confirmButtonHovered ? 1.02 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isTransitioning)
        .onHover { hovering in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                confirmButtonHovered = hovering
            }
        }
    }
    
    /// 统计信息栏
    private var statsBar: some View {
        HStack(spacing: 24) {
            statItem(value: "\(feedbackStats.todayCount)", label: "今日")
            
            Divider()
                .frame(height: 20)
                .background(Color.white.opacity(0.2))
            
            statItem(value: "\(Int(feedbackStats.accuracy * 100))%", label: "正确率")
            
            Divider()
                .frame(height: 20)
                .background(Color.white.opacity(0.2))
            
            HStack(spacing: 16) {
                miniStatItem(value: feedbackStats.knownCount, color: Color(hex: "10b981"))
                miniStatItem(value: feedbackStats.fuzzyCount, color: Color(hex: "f59e0b"))
                miniStatItem(value: feedbackStats.unknownCount, color: Color(hex: "ef4444"))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                )
        )
    }
    
    /// 统计项
    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
        }
    }
    
    /// 迷你统计项
    private func miniStatItem(value: Int, color: Color) -> some View {
        Text("\(value)")
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundColor(color)
    }
    
    // MARK: - 辅助视图
    
    /// 加载视图
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)
            Text("加载中...")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
    }
    
    /// 错误视图
    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(Color(hex: "ef4444"))
            
            Text("加载失败")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button("重试") {
                loadWords()
            }
            .buttonStyle(ModernButtonStyle(color: Theme.Colors.primary))
        }
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(.white.opacity(0.4))
            
            Text("暂无单词")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Text("请先导入单词数据")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
        }
    }
    
    // MARK: - 数据和方法
    
    /// 当前单词
    private var currentWord: Word? {
        guard currentIndex >= 0 && currentIndex < words.count else {
            return nil
        }
        return words[currentIndex]
    }
    
    /// 加载单词列表（支持随机模式）
    private func loadWords() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let allWords: [Word]
                
                if useRandomMode {
                    allWords = try await Task {
                        try repository.getRandomWords(limit: 20, excludeMastered: false)
                    }.value
                } else {
                    allWords = try await Task {
                        try repository.getAllWords()
                    }.value
                }
                
                await MainActor.run {
                    self.words = allWords
                    if let initialIndex = self.initialIndex, initialIndex >= 0 && initialIndex < allWords.count {
                        self.currentIndex = initialIndex
                    } else {
                        self.currentIndex = 0
                    }
                    self.isFlipped = false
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
    
    /// 翻转卡片
    private func flipCard() {
        triggerHaptic()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            isFlipped.toggle()
        }
    }
    
    /// 触发触觉反馈
    private func triggerHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .default)
    }
    
    /// 上一张卡片
    private func previousCard() {
        guard currentIndex > 0, !isTransitioning else { return }
        animateCardTransition(direction: .backward) {
            currentIndex -= 1
        }
    }
    
    /// 下一张卡片
    private func nextCard() {
        guard currentIndex < words.count - 1, !isTransitioning else { return }
        animateCardTransition(direction: .forward) {
            currentIndex += 1
        }
    }
    
    /// 下一张卡片（带动画，用于确认按钮）
    private func nextCardWithAnimation() {
        triggerHaptic()
        if currentIndex < words.count - 1 {
            nextCard()
        } else {
            // 如果是最后一张，重新加载随机单词
            loadWords()
        }
    }
    
    /// 随机卡片
    private func randomCard() {
        guard words.count > 1, !isTransitioning else { return }
        
        var newIndex: Int
        repeat {
            newIndex = Int.random(in: 0..<words.count)
        } while newIndex == currentIndex && words.count > 1
        
        animateCardTransition(direction: .forward) {
            currentIndex = newIndex
        }
    }
    
    /// 卡片切换动画方向
    private enum TransitionDirection {
        case forward, backward
    }
    
    /// 卡片切换动画
    private func animateCardTransition(direction: TransitionDirection, action: @escaping () -> Void) {
        isTransitioning = true
        triggerHaptic()
        
        let slideDistance: CGFloat = 400
        let exitOffset = direction == .forward ? -slideDistance : slideDistance
        let enterOffset = direction == .forward ? slideDistance : -slideDistance
        
        // 退出动画
        withAnimation(.interactiveSpring(response: 0.35, dampingFraction: 0.85)) {
            cardOffset = exitOffset
            cardOpacity = 0
        }
        
        // 切换内容
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            action()
            isFlipped = false
            isResultMode = false
            
            // 进入动画
            cardOffset = enterOffset
            cardOpacity = 0
            
            withAnimation(.interactiveSpring(response: 0.35, dampingFraction: 0.85)) {
                cardOffset = 0
                cardOpacity = 1
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isTransitioning = false
            }
        }
    }
    
    // MARK: - 自评功能
    
    /// 提交自评反馈
    private func submitFeedback(type: FeedbackType) {
        guard let word = currentWord, let wordId = word.id else { return }
        
        triggerHaptic()
        
        // 按钮动画
        withAnimation(.easeInOut(duration: 0.1)) {
            feedbackButtonScale[type] = 0.9
            feedbackButtonPressed[type] = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeInOut(duration: 0.2)) {
                feedbackButtonScale[type] = 1.0
                feedbackButtonPressed[type] = false
            }
        }
        
        // 保存反馈
        Task {
            do {
                _ = try await feedbackService.saveFeedback(wordId: wordId, feedbackType: type)
                
                await MainActor.run {
                    currentWordFeedback = UserFeedback(wordId: wordId, feedbackType: type)
                    loadFeedbackStats()
                    
                    // 切换到结果态
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isResultMode = true
                    }
                    
                    // 自动翻转卡片显示答案
                    if !isFlipped {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            flipCard()
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "保存自评失败: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// 播放单词发音
    private func playPronunciation(word: String) {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking()
        }
        
        speechSynthesizer.rate = 0.4
        speechSynthesizer.volume = 0.8
        speechSynthesizer.startSpeaking(word)
    }
    
    /// 加载当前单词的自评状态
    private func loadCurrentWordFeedback() {
        guard let word = currentWord, let wordId = word.id else {
            currentWordFeedback = nil
            return
        }
        
        Task {
            do {
                let feedbacks = try await feedbackService.getFeedback(wordId: wordId)
                await MainActor.run {
                    currentWordFeedback = feedbacks.first
                }
            } catch {
                // 忽略错误
            }
        }
    }
    
    /// 加载自评统计
    private func loadFeedbackStats() {
        Task {
            do {
                let stats = try await feedbackService.getStats()
                await MainActor.run {
                    feedbackStats = stats
                }
            } catch {
                // 忽略错误
            }
        }
    }
    
    // MARK: - 标记功能
    
    /// 加载标记状态
    private func loadMasteredStatus() {
        guard let word = currentWord else {
            isMastered = false
            return
        }
        isMastered = word.isMastered
    }
    
    /// 切换标记状态
    private func toggleMasteredStatus() {
        guard let word = currentWord, let wordId = word.id else { return }
        
        isMarking = true
        triggerHaptic()
        
        Task {
            do {
                if isMastered {
                    try await repository.unmarkWordsAsMastered(wordIds: [wordId])
                } else {
                    try await repository.markWordsAsMastered(wordIds: [wordId])
                }
                
                await MainActor.run {
                    isMastered.toggle()
                    isMarking = false
                    
                    if let index = words.firstIndex(where: { $0.id == wordId }) {
                        words[index].isMastered = isMastered
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "标记操作失败: \(error.localizedDescription)"
                    isMarking = false
                }
            }
        }
    }
}

// MARK: - 预览

#Preview {
    NavigationStack {
        WordCardView()
            .environmentObject(WordRepositoryImpl())
    }
    .frame(width: 900, height: 700)
}
