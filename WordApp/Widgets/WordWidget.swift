//
//  WordWidget.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  单词 Widget 配置和 Timeline Provider
//

import SwiftUI
import WidgetKit

/// 单词 Widget Entry
public struct WordWidgetEntry: TimelineEntry {
    public let date: Date
    public let data: WordWidgetData?
    
    public init(date: Date = Date(), data: WordWidgetData? = nil) {
        self.date = date
        self.data = data
    }
}

/// 单词 Widget Timeline Provider
public struct WordWidgetProvider: TimelineProvider {
    public typealias Entry = WordWidgetEntry
    
    public init() {}
    
    public func placeholder(in context: Context) -> Entry {
        Entry(
            data: WordWidgetData(
                word: "accomplish",
                phonetic: "/əˈkʌmplɪʃ/",
                pos: "v.",
                meanings: "完成，实现；达到（目标）"
            )
        )
    }
    
    public func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        let entry = loadWordOfTheHour()
        completion(entry)
    }
    
    public func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let currentEntry = loadWordOfTheHour()
        
        // 每小时更新一次
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        let timeline = Timeline(entries: [currentEntry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
    
    /// 加载"每小时单词"
    private func loadWordOfTheHour() -> Entry {
        // 使用当前小时作为种子，确保每小时显示不同的单词
        let hour = Calendar.current.component(.hour, from: Date())
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        
        // 从数据库加载单词（这里需要访问共享的数据库）
        // 注意：Widget Extension 需要与主 App 共享数据
        // 可以使用 App Group 或共享数据库文件
        
        // 临时实现：返回示例数据
        // 实际实现需要从数据库加载
        let words = [
            WordWidgetData(
                word: "accomplish",
                phonetic: "/əˈkʌmplɪʃ/",
                pos: "v.",
                meanings: "完成，实现；达到（目标）"
            ),
            WordWidgetData(
                word: "achieve",
                phonetic: "/əˈtʃiːv/",
                pos: "v.",
                meanings: "实现，达到；完成"
            ),
            WordWidgetData(
                word: "acquire",
                phonetic: "/əˈkwaɪə(r)/",
                pos: "v.",
                meanings: "获得，取得；学到"
            )
        ]
        
        // 使用小时和日期作为索引，确保每小时显示不同的单词
        let index = (hour + dayOfYear) % words.count
        let selectedWord = words[index]
        
        return Entry(data: selectedWord)
    }
}

/// 单词 Widget 配置
public struct WordWidget: Widget {
    public let kind: String = "WordWidget"
    
    public init() {}
    
    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WordWidgetProvider()) { entry in
            WordWidgetView(entry: entry)
        }
        .configurationDisplayName("每小时单词")
        .description("每小时显示一个新单词及其定义")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

/// 单词 Widget 视图（根据 family 选择）
struct WordWidgetView: View {
    let entry: WordWidgetEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        Group {
            if let data = entry.data {
                switch family {
                case .systemSmall:
                    WordWidgetSmallView(data: data)
                case .systemMedium:
                    WordWidgetMediumView(data: data)
                default:
                    WordWidgetSmallView(data: data)
                }
            } else {
                // 占位视图
                VStack {
                    Text("加载中...")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .containerBackground(.ultraThinMaterial, for: .widget)
}

