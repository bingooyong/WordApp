//
//  ImmersiveWordCard.swift
//  WordApp
//
//  Created by Senior macOS Product Designer on 2024-12-23.
//  沉浸式单词卡片组件，万词王风格
//

import SwiftUI

/// 沉浸式单词卡片组件
/// 万词王风格的两段式交互：挑战态 → 结果态
public struct ImmersiveWordCard: View {
    let word: Word
    let stage: LearningStage
    let onFeedback: (FeedbackType) -> Void
    let onNext: () -> Void
    let onPrevious: () -> Void
    let onFavorite: () -> Void
    let onPronounce: () -> Void
    let onPronounceExample: ((String) -> Void)?
    
    public init(
        word: Word,
        stage: LearningStage,
        onFeedback: @escaping (FeedbackType) -> Void,
        onNext: @escaping () -> Void,
        onPrevious: @escaping () -> Void,
        onFavorite: @escaping () -> Void,
        onPronounce: @escaping () -> Void,
        onPronounceExample: ((String) -> Void)? = nil
    ) {
        self.word = word
        self.stage = stage
        self.onFeedback = onFeedback
        self.onNext = onNext
        self.onPrevious = onPrevious
        self.onFavorite = onFavorite
        self.onPronounce = onPronounce
        self.onPronounceExample = onPronounceExample
    }
    
    /// 学习阶段
    public enum LearningStage {
        case challenge  // 挑战态：显示单词和选项
        case result     // 结果态：显示完整信息
    }
    
    /// 背景颜色（根据掌握程度）
    private var backgroundColor: Color {
        // 可以根据单词的掌握程度调整背景色
        Color(red: 0.1, green: 0.1, blue: 0.15)
    }
    
    public var body: some View {
        ZStack {
            // 沉浸式背景（Mesh Gradient 效果）
            immersiveBackground
            
            // 卡片内容（两段式切换动画）
            VStack(spacing: 0) {
                if stage == .challenge {
                    challengeView
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.95)),
                            removal: .opacity.combined(with: .move(edge: .bottom))
                        ))
                } else {
                    resultView
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .bottom)),
                            removal: .opacity.combined(with: .scale(scale: 0.95))
                        ))
                }
            }
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: stage)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 沉浸式背景
    
    private var immersiveBackground: some View {
        ZStack {
            // 基础渐变
            LinearGradient(
                colors: [
                    backgroundColor,
                    backgroundColor.opacity(0.8),
                    Color(red: 0.15, green: 0.1, blue: 0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // 高斯模糊层（模拟 Mesh Gradient）
            RoundedRectangle(cornerRadius: 0)
                .fill(
                    RadialGradient(
                        colors: [
                            Color.purple.opacity(0.1),
                            Color.blue.opacity(0.05),
                            Color.clear
                        ],
                        center: .topTrailing,
                        startRadius: 100,
                        endRadius: 500
                    )
                )
                .blur(radius: 100)
        }
        .ignoresSafeArea()
    }
    
    // MARK: - 挑战态视图
    
    private var challengeView: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // 单词和音标
            VStack(spacing: 16) {
                Text(word.word)
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                
                if let phonetic = word.phonetic, !phonetic.isEmpty {
                    Text("/\(phonetic)/")
                        .font(.system(size: 24, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .italic()
                }
            }
            
            Spacer()
            
            // 自评按钮（认识/模糊/不认识）
            HStack(spacing: 20) {
                feedbackButton(type: .known, label: "认识", color: .green)
                feedbackButton(type: .fuzzy, label: "模糊", color: .orange)
                feedbackButton(type: .unknown, label: "不认识", color: .red)
            }
            .padding(.bottom, 60)
        }
        .padding(40)
    }
    
    // MARK: - 结果态视图
    
    private var resultView: some View {
        ScrollView {
            VStack(spacing: 32) {
                // 单词和音标（较小）
                VStack(spacing: 12) {
                    Text(word.word)
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    if let phonetic = word.phonetic, !phonetic.isEmpty {
                        Text("/\(phonetic)/")
                            .font(.system(size: 20, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                            .italic()
                    }
                }
                .padding(.top, 40)
                
                // 词性和释义卡片
                if let posMeanings = word.posMeanings, !posMeanings.isEmpty {
                    ForEach(Array(posMeanings.keys.sorted()), id: \.self) { pos in
                        MeaningCard(pos: pos, meanings: posMeanings[pos] ?? [])
                    }
                } else if let pos = word.pos, let meanings = word.meanings {
                    ForEach(Array(pos.enumerated()), id: \.offset) { index, posItem in
                        if index < meanings.count {
                            MeaningCard(pos: posItem, meanings: [meanings[index]])
                        }
                    }
                }
                
                // 例句卡片
                if let examples = word.examples, !examples.isEmpty {
                    ExampleCard(
                        examples: examples,
                        word: word.word,
                        onPronounce: onPronounceExample ?? { _ in }
                    )
                }
                
                // 底部操作栏
                bottomActionBar
                    .padding(.bottom, 40)
            }
            .padding(.horizontal, 40)
        }
    }
    
    // MARK: - 自评按钮
    
    private func feedbackButton(type: FeedbackType, label: String, color: Color) -> some View {
        Button(action: {
            onFeedback(type)
        }) {
            Text(label)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 140, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(color.opacity(0.8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .shadow(color: color.opacity(0.5), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 底部操作栏
    
    private var bottomActionBar: some View {
        HStack(spacing: 20) {
            // 上一步
            Button(action: onPrevious) {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.white.opacity(0.7))
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            // 收藏
            Button(action: onFavorite) {
                Image(systemName: word.isMastered ? "star.fill" : "star")
                    .font(.system(size: 32))
                    .foregroundColor(word.isMastered ? .yellow : .white.opacity(0.7))
            }
            .buttonStyle(PlainButtonStyle())
            
            // 发音
            Button(action: onPronounce) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.white.opacity(0.7))
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            // 确认下一步
            Button(action: onNext) {
                HStack(spacing: 8) {
                    Text("下一步")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 20))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: .blue.opacity(0.5), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
        )
    }
}

// MARK: - 释义卡片组件

private struct MeaningCard: View {
    let pos: String
    let meanings: [String]
    
    var body: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                // 词性标签
                Text(pos)
                    .font(.system(.headline, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                
                // 释义列表
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(meanings.enumerated()), id: \.offset) { index, meaning in
                        Text("\(index + 1). \(meaning)")
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.primary)
                    }
                }
            }
        }
    }
}

// MARK: - 例句卡片组件

private struct ExampleCard: View {
    let examples: [String]
    let word: String
    let onPronounce: (String) -> Void
    
    var body: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 16, padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "quote.bubble.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.blue)
                    Text("例句")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(examples.enumerated()), id: \.offset) { index, example in
                        HStack(alignment: .top, spacing: 8) {
                            // 例句文本（高亮关键词）
                            Text(highlightedExample(example))
                                .font(.system(.body, design: .rounded))
                                .foregroundColor(.primary)
                                .italic()
                            
                            Spacer()
                            
                            // 发音按钮
                            Button(action: {
                                onPronounce(example)
                            }) {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .help("播放例句")
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }
    
    /// 高亮例句中的关键词
    private func highlightedExample(_ example: String) -> AttributedString {
        var attributedString = AttributedString(example)
        let wordLower = word.lowercased()
        let exampleLower = example.lowercased()
        
        // 查找单词在例句中的位置（不区分大小写）
        if let range = exampleLower.range(of: wordLower) {
            let nsRange = NSRange(range, in: example)
            if let swiftRange = Range(nsRange, in: attributedString) {
                attributedString[swiftRange].foregroundColor = .blue
                attributedString[swiftRange].font = .system(.body, design: .rounded).bold()
            }
        }
        
        return attributedString
    }
}

// MARK: - 预览

#Preview {
    ImmersiveWordCard(
        word: Word(
            word: "notably",
            frequency: 10,
            tags: [:],  // 空标签字典
            pos: ["adv"],
            meanings: ["显著地", "特别地"]
        ),
        stage: .challenge,
        onFeedback: { _ in },
        onNext: { },
        onPrevious: { },
        onFavorite: { },
        onPronounce: { },
        onPronounceExample: { _ in }
    )
    .frame(width: 800, height: 600)
}

