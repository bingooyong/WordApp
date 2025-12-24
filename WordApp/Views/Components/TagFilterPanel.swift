//
//  TagFilterPanel.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  标签筛选面板组件，支持掌握程度、年份、来源等多维度筛选
//

import SwiftUI
import Foundation

/// 标签筛选面板
/// 提供掌握程度单选、年份多选、来源多选等筛选选项
public struct TagFilterPanel: View {
    /// 掌握程度筛选（全部/已掌握/未掌握）
    @Binding var masteryStatus: MasteryFilter
    
    /// 选中的年份
    @Binding var selectedYears: Set<Int>
    
    /// 选中的来源（题型）
    @Binding var selectedQuestionTypes: Set<String>
    
    /// 可用年份列表
    let availableYears: [Int]
    
    /// 可用来源列表
    let availableQuestionTypes: [String]
    
    /// 来源显示名称映射
    let questionTypeDisplayNames: [String: String] = [
        "reading": "阅读",
        "translation": "翻译",
        "cloze": "完型填空"
    ]
    
    /// 初始化
    /// - Parameters:
    ///   - masteryStatus: 掌握程度筛选绑定
    ///   - selectedYears: 选中的年份绑定
    ///   - selectedQuestionTypes: 选中的来源绑定
    ///   - availableYears: 可用年份列表（默认 2010-2025）
    ///   - availableQuestionTypes: 可用来源列表（默认 ["reading", "translation", "cloze"]）
    public init(
        masteryStatus: Binding<MasteryFilter>,
        selectedYears: Binding<Set<Int>>,
        selectedQuestionTypes: Binding<Set<String>>,
        availableYears: [Int] = Array(2010...2025),
        availableQuestionTypes: [String] = ["reading", "translation", "cloze"]
    ) {
        self._masteryStatus = masteryStatus
        self._selectedYears = selectedYears
        self._selectedQuestionTypes = selectedQuestionTypes
        self.availableYears = availableYears
        self.availableQuestionTypes = availableQuestionTypes
    }
    
    public var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("筛选条件")
                    .font(.headline)
                
                Divider()
                
                // 掌握程度筛选（单选）
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("单词掌握程度")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Picker("掌握程度", selection: $masteryStatus) {
                        ForEach(MasteryFilter.allCases, id: \.self) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Divider()
                
                // 年份筛选（多选）
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("考试年份")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Theme.Layout.Spacing.small) {
                            ForEach(availableYears, id: \.self) { year in
                                Button(action: {
                                    if selectedYears.contains(year) {
                                        selectedYears.remove(year)
                                    } else {
                                        selectedYears.insert(year)
                                    }
                                }) {
                                    Text("\(year)年")
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(selectedYears.contains(year) ? Theme.Colors.primary : Color.clear)
                                        )
                                        .foregroundColor(selectedYears.contains(year) ? .white : Theme.Colors.textPrimary)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(selectedYears.contains(year) ? Theme.Colors.primary : Theme.Colors.border, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, Theme.Layout.Spacing.small)
                    }
                }
                
                Divider()
                
                // 来源筛选（多选）
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("来源")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Theme.Layout.Spacing.small) {
                            ForEach(availableQuestionTypes, id: \.self) { type in
                                Button(action: {
                                    if selectedQuestionTypes.contains(type) {
                                        selectedQuestionTypes.remove(type)
                                    } else {
                                        selectedQuestionTypes.insert(type)
                                    }
                                }) {
                                    Text(questionTypeDisplayNames[type] ?? type)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(selectedQuestionTypes.contains(type) ? Theme.Colors.primary : Color.clear)
                                        )
                                        .foregroundColor(selectedQuestionTypes.contains(type) ? .white : Theme.Colors.textPrimary)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(selectedQuestionTypes.contains(type) ? Theme.Colors.primary : Theme.Colors.border, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, Theme.Layout.Spacing.small)
                    }
                }
                
                // 清除筛选按钮
                if hasActiveFilters {
                    Divider()
                    
                    Button(action: {
                        clearFilters()
                    }) {
                        Label("清除筛选", systemImage: "xmark.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
    
    /// 是否有激活的筛选条件
    private var hasActiveFilters: Bool {
        masteryStatus != .all || !selectedYears.isEmpty || !selectedQuestionTypes.isEmpty
    }
    
    /// 清除所有筛选条件
    private func clearFilters() {
        masteryStatus = .all
        selectedYears.removeAll()
        selectedQuestionTypes.removeAll()
    }
}

/// 标签筛选面板预览
#Preview {
    struct PreviewWrapper: View {
        @State private var masteryStatus = MasteryFilter.all
        @State private var selectedYears = Set<Int>()
        @State private var selectedQuestionTypes = Set<String>()
        
        var body: some View {
            TagFilterPanel(
                masteryStatus: $masteryStatus,
                selectedYears: $selectedYears,
                selectedQuestionTypes: $selectedQuestionTypes
            )
            .padding()
            .frame(width: 400)
        }
    }
    return PreviewWrapper()
}

