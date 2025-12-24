//
//  WordCardContextMenu.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  单词卡片上下文菜单组件，提供快捷操作
//

import SwiftUI
import AppKit

/// 单词卡片上下文菜单操作
public struct WordCardContextMenuActions {
    /// 标记为已掌握
    public var onMarkAsMastered: (() -> Void)?
    
    /// 取消标记为已掌握
    public var onUnmarkAsMastered: (() -> Void)?
    
    /// 添加到难词
    public var onAddToHardWords: (() -> Void)?
    
    /// 从难词中移除
    public var onRemoveFromHardWords: (() -> Void)?
    
    /// 发音
    public var onPronounce: (() -> Void)?
    
    /// 复制到剪贴板
    public var onCopy: (() -> Void)?
    
    /// 显示详情
    public var onShowDetails: (() -> Void)?
    
    public init(
        onMarkAsMastered: (() -> Void)? = nil,
        onUnmarkAsMastered: (() -> Void)? = nil,
        onAddToHardWords: (() -> Void)? = nil,
        onRemoveFromHardWords: (() -> Void)? = nil,
        onPronounce: (() -> Void)? = nil,
        onCopy: (() -> Void)? = nil,
        onShowDetails: (() -> Void)? = nil
    ) {
        self.onMarkAsMastered = onMarkAsMastered
        self.onUnmarkAsMastered = onUnmarkAsMastered
        self.onAddToHardWords = onAddToHardWords
        self.onRemoveFromHardWords = onRemoveFromHardWords
        self.onPronounce = onPronounce
        self.onCopy = onCopy
        self.onShowDetails = onShowDetails
    }
}

/// 单词卡片上下文菜单状态
public struct WordCardContextMenuState {
    /// 是否已标记为已掌握
    public var isMastered: Bool
    
    /// 是否在难词列表中
    public var isInHardWords: Bool
    
    public init(isMastered: Bool = false, isInHardWords: Bool = false) {
        self.isMastered = isMastered
        self.isInHardWords = isInHardWords
    }
}

/// 单词卡片上下文菜单修饰符
public struct WordCardContextMenuModifier: ViewModifier {
    let word: Word
    let state: WordCardContextMenuState
    let actions: WordCardContextMenuActions
    
    public func body(content: Content) -> some View {
        content
            .contextMenu {
                // 标记为已掌握 / 取消标记
                if state.isMastered {
                    if let action = actions.onUnmarkAsMastered {
                        Button(role: .destructive) {
                            action()
                        } label: {
                            Label("取消标记为已掌握", systemImage: "checkmark.circle.fill")
                        }
                        .keyboardShortcut("m", modifiers: [.command, .shift])
                    }
                } else {
                    if let action = actions.onMarkAsMastered {
                        Button {
                            action()
                        } label: {
                            Label("标记为已掌握", systemImage: "checkmark.circle")
                        }
                        .keyboardShortcut("m", modifiers: [.command, .shift])
                    }
                }
                
                Divider()
                
                // 添加到难词 / 从难词中移除
                if state.isInHardWords {
                    if let action = actions.onRemoveFromHardWords {
                        Button(role: .destructive) {
                            action()
                        } label: {
                            Label("从难词中移除", systemImage: "minus.circle.fill")
                        }
                        .keyboardShortcut("h", modifiers: [.command, .shift])
                    }
                } else {
                    if let action = actions.onAddToHardWords {
                        Button {
                            action()
                        } label: {
                            Label("添加到难词", systemImage: "plus.circle")
                        }
                        .keyboardShortcut("h", modifiers: [.command, .shift])
                    }
                }
                
                Divider()
                
                // 发音
                if let action = actions.onPronounce {
                    Button {
                        action()
                    } label: {
                        Label("发音", systemImage: "speaker.wave.2.fill")
                    }
                    .keyboardShortcut("p", modifiers: [.command])
                }
                
                // 复制到剪贴板
                if let action = actions.onCopy {
                    Button {
                        action()
                    } label: {
                        Label("复制", systemImage: "doc.on.doc")
                    }
                    .keyboardShortcut("c", modifiers: [.command])
                }
                
                // 显示详情
                if let action = actions.onShowDetails {
                    Divider()
                    
                    Button {
                        action()
                    } label: {
                        Label("显示详情", systemImage: "info.circle")
                    }
                    .keyboardShortcut("i", modifiers: [.command])
                }
            }
    }
}

/// View 扩展：添加上下文菜单
extension View {
    /// 为单词卡片添加上下文菜单
    /// - Parameters:
    ///   - word: 单词对象
    ///   - state: 菜单状态（是否已掌握、是否在难词中）
    ///   - actions: 菜单操作回调
    /// - Returns: 应用了上下文菜单的视图
    public func wordCardContextMenu(
        word: Word,
        state: WordCardContextMenuState,
        actions: WordCardContextMenuActions
    ) -> some View {
        modifier(WordCardContextMenuModifier(word: word, state: state, actions: actions))
    }
}

/// 单词卡片 Quick Look 预览视图
public struct WordCardQuickLookView: View {
    let word: Word
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 单词标题
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(word.word)
                    .font(.system(.title, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                if let phonetic = word.phonetic, !phonetic.isEmpty {
                    Text(phonetic)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                if let pos = word.pos, !pos.isEmpty {
                    Text(pos.joined(separator: ", "))
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Theme.Colors.primary.opacity(0.1))
                        )
                }
            }
            
            Divider()
            
            // 释义
            if let meanings = word.meanings, !meanings.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("释义")
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .textCase(.uppercase)
                    
                    Text(meanings.joined(separator: "\n"))
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            // 例句
            if let examples = word.examples, !examples.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("例句")
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .textCase(.uppercase)
                    
                    Text(examples.joined(separator: "\n"))
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            // 标签
            if !word.tags.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("标签")
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .textCase(.uppercase)
                    
                    // 简化标签显示（使用简单的 VStack）
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(word.tags.keys.sorted()), id: \.self) { key in
                            if let values = word.tags[key], !values.isEmpty {
                                HStack(spacing: 4) {
                                    Text(key)
                                        .font(.system(.caption2, design: .rounded))
                                        .foregroundColor(Theme.Colors.textSecondary)
                                    
                                    ForEach(Array(values.prefix(3).enumerated()), id: \.offset) { index, tag in
                                        Text(tagValueString(tag))
                                            .font(.system(.caption2, design: .rounded))
                                            .foregroundColor(Theme.Colors.primary)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(Theme.Colors.primary.opacity(0.1))
                                            )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(width: 400, alignment: .topLeading)
        .background(Theme.Colors.background)
    }
}

    /// 将 AnyCodable 转换为字符串（用于显示）
    private func tagValueString(_ value: AnyCodable) -> String {
        if let stringValue = value.value as? String {
            return stringValue
        } else if let intValue = value.value as? Int {
            return String(intValue)
        } else if let doubleValue = value.value as? Double {
            return String(doubleValue)
        } else {
            return String(describing: value.value)
        }
    }

/// 单词卡片上下文菜单预览
#Preview {
    struct PreviewWrapper: View {
        @State private var isMastered = false
        @State private var isInHardWords = false
        
        let word = Word(
            word: "accomplish",
            frequency: 10,
            tags: [
                "年份": [.int(2010)],
                "题型": [.string("阅读")]
            ],
            pos: ["v."],
            meanings: ["完成，实现；达到（目标）"],
            phonetic: "/əˈkʌmplɪʃ/",
            examples: ["We need to accomplish our goals."],
            isMastered: false
        )
        
        var body: some View {
            GlassCardView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(word.word)
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.bold)
                    
                    if let meanings = word.meanings {
                        Text(meanings.joined(separator: "\n"))
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
            .wordCardContextMenu(
                word: word,
                state: WordCardContextMenuState(
                    isMastered: isMastered,
                    isInHardWords: isInHardWords
                ),
                actions: WordCardContextMenuActions(
                    onMarkAsMastered: {
                        isMastered = true
                        print("标记为已掌握")
                    },
                    onUnmarkAsMastered: {
                        isMastered = false
                        print("取消标记为已掌握")
                    },
                    onAddToHardWords: {
                        isInHardWords = true
                        print("添加到难词")
                    },
                    onRemoveFromHardWords: {
                        isInHardWords = false
                        print("从难词中移除")
                    },
                    onPronounce: {
                        print("发音")
                    },
                    onCopy: {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(word.word, forType: .string)
                        print("复制到剪贴板")
                    },
                    onShowDetails: {
                        print("显示详情")
                    }
                )
            )
            .padding(40)
            .frame(width: 600, height: 400)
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
    }
    
    return PreviewWrapper()
}

