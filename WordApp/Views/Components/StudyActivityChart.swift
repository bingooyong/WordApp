//
//  StudyActivityChart.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  学习活动图表组件，使用 Swift Charts 展示学习数据
//

import SwiftUI
import Charts

/// 学习活动数据点
public struct StudyActivityDataPoint: Identifiable {
    public let id: String
    public let date: Date
    public let wordCount: Int
    
    public init(id: String = UUID().uuidString, date: Date, wordCount: Int) {
        self.id = id
        self.date = date
        self.wordCount = wordCount
    }
}

/// 学习活动图表视图
/// 使用 Swift Charts 展示学习活动数据，支持悬停交互
public struct StudyActivityChart: View {
    /// 学习活动数据点列表
    let dataPoints: [StudyActivityDataPoint]
    
    /// 图表标题
    let title: String
    
    /// 悬停选中的日期
    @State private var selectedDate: Date?
    
    /// 悬停位置
    @State private var hoverLocation: CGPoint?
    
    /// 初始化
    /// - Parameters:
    ///   - dataPoints: 学习活动数据点列表
    ///   - title: 图表标题（默认 "学习活动"）
    public init(
        dataPoints: [StudyActivityDataPoint],
        title: String = "学习活动"
    ) {
        self.dataPoints = dataPoints
        self.title = title
    }
    
    public var body: some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 18,
            padding: 24
        ) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                // 标题
                Text(title)
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                // 图表
                if dataPoints.isEmpty {
                    emptyStateView
                } else {
                    chartView
                }
                
                // 选中日期的信息（如果有）
                if let selectedDate = selectedDate,
                   let dataPoint = dataPoints.first(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }) {
                    selectedDateInfoView(dataPoint: dataPoint)
                }
            }
        }
    }
    
    /// 图表视图
    private var chartView: some View {
        Chart {
            // AreaMark - 区域图
            ForEach(dataPoints) { point in
                AreaMark(
                    x: .value("日期", point.date, unit: .day),
                    y: .value("单词数", point.wordCount)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Theme.Colors.primary.opacity(0.6),
                            Theme.Colors.primary.opacity(0.2),
                            Theme.Colors.primary.opacity(0.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            
            // LineMark - 线条（可选，增强视觉效果）
            ForEach(dataPoints) { point in
                LineMark(
                    x: .value("日期", point.date, unit: .day),
                    y: .value("单词数", point.wordCount)
                )
                .foregroundStyle(Theme.Colors.primary)
                .lineStyle(StrokeStyle(lineWidth: 2))
                .interpolationMethod(.catmullRom)
            }
            
            // RuleMark - 悬停时显示的规则线
            if let selectedDate = selectedDate,
               let dataPoint = dataPoints.first(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }) {
                RuleMark(x: .value("日期", selectedDate, unit: .day))
                    .foregroundStyle(Theme.Colors.primary.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 5]))
                    .annotation(
                        position: .top,
                        alignment: .center,
                        spacing: 8
                    ) {
                        VStack(spacing: 4) {
                            Text("\(dataPoint.wordCount)")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(Theme.Colors.primary)
                            Text(formatDate(dataPoint.date))
                                .font(.system(size: 12, design: .rounded))
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Material.regularMaterial)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                    }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: max(1, dataPoints.count / 7))) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Theme.Colors.border.opacity(0.3))
                AxisTick(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Theme.Colors.border.opacity(0.5))
                AxisValueLabel {
                    if let date = value.as(Date.self) {
                        Text(formatDateShort(date))
                            .font(.system(size: 10, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Theme.Colors.border.opacity(0.3))
                AxisTick(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Theme.Colors.border.opacity(0.5))
                AxisValueLabel {
                    if let intValue = value.as(Int.self) {
                        Text("\(intValue)")
                            .font(.system(size: 10, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
        }
        .chartBackground { _ in
            // 透明背景，让 Material 效果显示
            Color.clear
        }
        .chartXSelection(value: $selectedDate)
        .frame(height: 300)
        .animation(.easeInOut(duration: 0.3), value: dataPoints.count)
        .onContinuousHover { phase in
            switch phase {
            case .active(let location):
                hoverLocation = location
            case .ended:
                hoverLocation = nil
                // 延迟清除选中，让用户有时间看到信息
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    selectedDate = nil
                }
            }
        }
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textSecondary.opacity(0.5))
            
            Text("暂无学习数据")
                .font(.system(.body, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 300)
    }
    
    /// 选中日期信息视图
    private func selectedDateInfoView(dataPoint: StudyActivityDataPoint) -> some View {
        HStack(spacing: Theme.Layout.Spacing.medium) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                Text("日期")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
                Text(formatDate(dataPoint.date))
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(Theme.Colors.textPrimary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: Theme.Layout.Spacing.tiny) {
                Text("单词数")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
                Text("\(dataPoint.wordCount)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.primary)
            }
        }
        .padding(Theme.Layout.Padding.medium)
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                .fill(Material.thinMaterial)
        )
    }
    
    /// 格式化日期（完整格式）
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    /// 格式化日期（简短格式）
    private func formatDateShort(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter.string(from: date)
    }
}

/// 学习活动图表预览
#Preview {
    struct PreviewWrapper: View {
        @State private var dataPoints: [StudyActivityDataPoint] = []
        
        var body: some View {
            VStack {
                Button("生成示例数据") {
                    generateSampleData()
                }
                .buttonStyle(ModernButtonStyle())
                
                StudyActivityChart(
                    dataPoints: dataPoints,
                    title: "最近 7 天学习活动"
                )
            }
            .padding(Theme.Layout.Padding.large)
            .frame(width: 800, height: 600)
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
                generateSampleData()
            }
        }
        
        private func generateSampleData() {
            let calendar = Calendar.current
            let now = Date()
            var points: [StudyActivityDataPoint] = []
            
            for i in 0..<7 {
                if let date = calendar.date(byAdding: .day, value: -i, to: now) {
                    let wordCount = Int.random(in: 10...50)
                    points.append(StudyActivityDataPoint(
                        date: date,
                        wordCount: wordCount
                    ))
                }
            }
            
            dataPoints = points.reversed()
        }
    }
    
    return PreviewWrapper()
}

// MARK: - DailyLearningRecord 扩展

extension DailyLearningRecord {
    /// 转换为学习活动数据点
    /// - Returns: StudyActivityDataPoint
    public func toActivityDataPoint() -> StudyActivityDataPoint? {
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        
        guard let date = dateFormatter.date(from: self.date) else {
            return nil
        }
        
        let totalWordCount = newWordCount + reviewWordCount
        
        return StudyActivityDataPoint(
            id: "\(id ?? 0)",
            date: date,
            wordCount: totalWordCount
        )
    }
}

extension Array where Element == DailyLearningRecord {
    /// 转换为学习活动数据点列表
    /// - Returns: StudyActivityDataPoint 数组
    public func toActivityDataPoints() -> [StudyActivityDataPoint] {
        compactMap { $0.toActivityDataPoint() }
            .sorted { $0.date < $1.date }
    }
}

