//
//  TagFilterView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  标签筛选视图组件，支持多选
//

import SwiftUI

/// 标签筛选视图
public struct TagFilterView: View {
    /// 标题
    let title: String
    
    /// 选中的值（Set）
    @Binding var selectedValues: Set<String>
    
    /// 可用选项
    let options: [String]
    
    /// 显示名称映射（可选）
    let displayNames: [String: String]?
    
    public init(
        title: String,
        selectedValues: Binding<Set<String>>,
        options: [String],
        displayNames: [String: String]? = nil
    ) {
        self.title = title
        self._selectedValues = selectedValues
        self.options = options
        self.displayNames = displayNames
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
            Text(title)
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            List {
                ForEach(options, id: \.self) { option in
                    Toggle(
                        displayNames?[option] ?? option,
                        isOn: Binding(
                            get: { selectedValues.contains(option) },
                            set: { isOn in
                                if isOn {
                                    selectedValues.insert(option)
                                } else {
                                    selectedValues.remove(option)
                                }
                            }
                        )
                    )
                }
            }
            .listStyle(.plain)
            .frame(height: min(CGFloat(options.count) * 44, 300))
        }
    }
}

/// 年份筛选视图
public struct YearFilterView: View {
    /// 选中的年份
    @Binding var selectedYears: Set<Int>
    
    /// 可用年份
    let availableYears: [Int]
    
    public init(
        selectedYears: Binding<Set<Int>>,
        availableYears: [Int]
    ) {
        self._selectedYears = selectedYears
        self.availableYears = availableYears
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
            Text("年份")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            List {
                ForEach(availableYears, id: \.self) { year in
                    Toggle(
                        "\(year)年",
                        isOn: Binding(
                            get: { selectedYears.contains(year) },
                            set: { isOn in
                                if isOn {
                                    selectedYears.insert(year)
                                } else {
                                    selectedYears.remove(year)
                                }
                            }
                        )
                    )
                }
            }
            .listStyle(.plain)
            .frame(height: min(CGFloat(availableYears.count) * 44, 300))
        }
    }
}

