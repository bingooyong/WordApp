//
//  WordWidgetView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  单词 Widget 视图，显示"每小时单词"及其定义
//

import SwiftUI
import WidgetKit

/// 单词 Widget 数据模型
public struct WordWidgetData {
    /// 单词
    public let word: String
    
    /// 音标（可选）
    public let phonetic: String?
    
    /// 词性（可选）
    public let pos: String?
    
    /// 中文释义
    public let meanings: String
    
    /// 更新时间
    public let updatedAt: Date
    
    public init(
        word: String,
        phonetic: String? = nil,
        pos: String? = nil,
        meanings: String,
        updatedAt: Date = Date()
    ) {
        self.word = word
        self.phonetic = phonetic
        self.pos = pos
        self.meanings = meanings
        self.updatedAt = updatedAt
    }
}

/// 单词 Widget 视图（小尺寸）
public struct WordWidgetSmallView: View {
    let data: WordWidgetData
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 标题
            HStack {
                Image(systemName: "book.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.Colors.primary)
                
                Text("每小时单词")
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            // 单词
            Text(data.word)
                .font(.system(.title3, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(Theme.Colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            // 音标和词性
            if let phonetic = data.phonetic, !phonetic.isEmpty {
                HStack(spacing: 4) {
                    if let pos = data.pos, !pos.isEmpty {
                        Text(pos)
                            .font(.system(.caption2, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Text(phonetic)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            // 释义
            Text(data.meanings)
                .font(.system(.caption, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.ultraThinMaterial, for: .widget)
    }
}

/// 单词 Widget 视图（中等尺寸）
public struct WordWidgetMediumView: View {
    let data: WordWidgetData
    
    public var body: some View {
        HStack(spacing: 16) {
            // 左侧：图标和标题
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "book.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Theme.Colors.primary, Theme.Colors.primary.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("每小时单词")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                // 单词（大号）
                VStack(alignment: .leading, spacing: 4) {
                    Text(data.word)
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.Colors.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    
                    // 音标和词性
                    if let phonetic = data.phonetic, !phonetic.isEmpty {
                        HStack(spacing: 6) {
                            if let pos = data.pos, !pos.isEmpty {
                                Text(pos)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundColor(Theme.Colors.textSecondary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Theme.Colors.primary.opacity(0.1))
                                    )
                            }
                            
                            Text(phonetic)
                                .font(.system(.caption, design: .rounded))
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
            }
            
            Divider()
                .frame(height: 60)
            
            // 右侧：释义
            VStack(alignment: .leading, spacing: 8) {
                Text("释义")
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .textCase(.uppercase)
                
                Text(data.meanings)
                    .font(.system(.body, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .padding(16)
        .containerBackground(.ultraThinMaterial, for: .widget)
    }
}

/// 单词 Widget 视图预览
#Preview("Small", as: .systemSmall) {
    WordWidget(kind: "WordWidget")
} timeline: {
    WordWidgetEntry(
        date: Date(),
        data: WordWidgetData(
            word: "accomplish",
            phonetic: "/əˈkʌmplɪʃ/",
            pos: "v.",
            meanings: "完成，实现；达到（目标）"
        )
    )
}

#Preview("Medium", as: .systemMedium) {
    WordWidget(kind: "WordWidget")
} timeline: {
    WordWidgetEntry(
        date: Date(),
        data: WordWidgetData(
            word: "accomplish",
            phonetic: "/əˈkʌmplɪʃ/",
            pos: "v.",
            meanings: "完成，实现；达到（目标）"
        )
    )
}

