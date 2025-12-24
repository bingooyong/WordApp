//
//  StudyCalendarView.swift
//  WordApp
//
//  Created by Senior macOS Product Designer on 2024-12-23.
//  学习日历视图 - 现代化热力图风格设计
//

import SwiftUI

/// 活动日志数据模型
public struct ActivityLog: Identifiable, Equatable {
    public let id: String
    public let time: String
    public let description: String
    public let icon: String
    public let color: Color
    
    public init(id: String = UUID().uuidString, time: String, description: String, icon: String, color: Color) {
        self.id = id
        self.time = time
        self.description = description
        self.icon = icon
        self.color = color
    }
}

/// 学习日历视图 - 热力图风格
public struct StudyCalendarView: View {
    @StateObject private var calendarService = LearningCalendarService()
    @StateObject private var checkInService = CheckInService()
    @StateObject private var dailyLearningRecordService = DailyLearningRecordService()
    
    let taskId: Int?
    
    @State private var currentMonth: Date
    @State private var selectedDate: Date?
    @State private var calendarDates: [CalendarDate] = []
    @State private var statistics: CalendarStatistics?
    @State private var dailyStats: [String: Int] = [:] // Date string -> Word count
    @State private var dailyActivities: [ActivityLog] = []
    @State private var isLoading = false
    @State private var showMakeupSheet = false
    
    private let weekdays = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
    
    public init(taskId: Int? = nil) {
        self.taskId = taskId
        _currentMonth = State(initialValue: Date())
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                backgroundGradient
                
                // 主内容
                VStack(spacing: 20) {
                    // 顶部统计（横向）
                    topStatisticsRow()
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                    
                    // 两列布局
                    HStack(alignment: .top, spacing: 24) {
                        // 左列：日历（60%）
                        calendarColumn()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .layoutPriority(1)
                        
                        // 右列：日期详情（40%）
                        dayDetailColumn()
                            .frame(width: 400)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("学习日历")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("补卡") {
                        showMakeupSheet = true
                    }
                    .buttonStyle(.bordered)
                }
            }
            .onAppear {
                loadData()
            }
            .sheet(isPresented: $showMakeupSheet) {
                MakeupCheckInView(taskId: taskId) {
                    showMakeupSheet = false
                    loadData()
                }
            }
        }
    }
    
    // MARK: - 背景渐变
    
    private var backgroundGradient: some View {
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
        .ignoresSafeArea()
    }
    
    // MARK: - 顶部统计行
    
    private func topStatisticsRow() -> some View {
        HStack(spacing: 16) {
            if let stats = statistics {
                // 连续打卡
                statisticCard(
                    title: "连续打卡",
                    value: "\(stats.consecutiveDays)",
                    unit: "天",
                    icon: "flame.fill",
                    color: .orange
                )
                
                // 坚持天数
                statisticCard(
                    title: "坚持天数",
                    value: "\(stats.totalDays)",
                    unit: "天",
                    icon: "calendar.fill",
                    color: .blue
                )
                
                // 学过词数
                statisticCard(
                    title: "学过",
                    value: "\(stats.wordsLearnedCount)",
                    unit: "词",
                    icon: "book.fill",
                    color: .green
                )
            } else {
                // 加载状态
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("加载统计数据...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
        }
    }
    
    private func statisticCard(title: String, value: String, unit: String, icon: String, color: Color) -> some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 18, padding: 20) {
            HStack(spacing: 16) {
                // 图标
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
                    .frame(width: 48, height: 48)
                
                // 数值和标题
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(value)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(color)
                        Text(unit)
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .hoverEffect(scale: 1.03, shadowRadius: 10)
    }
    
    // MARK: - 左列：日历
    
    private func calendarColumn() -> some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(spacing: 20) {
                // 月份标题和导航
                monthHeader()
                
                // 星期标题
                weekdayHeader()
                
                // 日历网格
                calendarGrid()
                
                // 底部间距，让卡片填充高度
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func monthHeader() -> some View {
        HStack {
            // 上个月按钮
            Button(action: {
                previousMonth()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(Color.secondary.opacity(0.1))
                    )
            }
            .buttonStyle(.plain)
            .hoverEffect(scale: 1.1, shadowRadius: 5)
            
            Spacer()
            
            // 月份标题
            Text(monthYearString)
                .font(.system(.title2, design: .rounded))
                .fontWeight(.bold)
            
            Spacer()
            
            // 下个月按钮
            Button(action: {
                nextMonth()
            }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(Color.secondary.opacity(0.1))
                    )
            }
            .buttonStyle(.plain)
            .hoverEffect(scale: 1.1, shadowRadius: 5)
        }
    }
    
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: currentMonth)
    }
    
    private func weekdayHeader() -> some View {
        HStack(spacing: 0) {
            ForEach(weekdays, id: \.self) { weekday in
                Text(weekday)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    private func calendarGrid() -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
            ForEach(calendarDates) { calendarDate in
                DayCellView(
                    date: calendarDate,
                    studyCount: dailyStats[calendarDate.id] ?? 0,
                    isSelected: isDateSelected(calendarDate.date),
                    onTap: {
                        selectDate(calendarDate.date)
                    }
                )
            }
        }
    }
    
    // MARK: - 右列：日期详情
    
    private func dayDetailColumn() -> some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            VStack(alignment: .leading, spacing: 20) {
                if let selectedDate = selectedDate {
                    // 有选中日期：显示详情
                    dayDetailContent(date: selectedDate)
                } else {
                    // 无选中日期：显示空状态
                    emptyStateView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(maxHeight: .infinity)
    }
    
    private func dayDetailContent(date: Date) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // 日期标题
            Text(dateString(date))
                .font(.system(.title2, design: .rounded))
                .fontWeight(.bold)
            
            Divider()
            
            // 活动时间线或空状态
            if dailyActivities.isEmpty {
                // 空状态：显示图表占位符
                VStack(spacing: 16) {
                    // 图表占位符
                    chartPlaceholder()
                    
                    Text("这一天还没有学习记录")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                
                Spacer()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(dailyActivities) { activity in
                            activityRow(activity: activity)
                        }
                    }
                }
                
                Spacer()
                
                // 操作按钮（固定在底部）
                Button(action: {
                    // TODO: 实现查看当天单词功能
                }) {
                    HStack {
                        Image(systemName: "book.fill")
                        Text("查看当天单词")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue.opacity(0.1))
                    )
                    .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
                .hoverEffect(scale: 1.02, shadowRadius: 5)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    /// 图表占位符（空状态时显示）
    private func chartPlaceholder() -> some View {
        VStack(spacing: 12) {
            // 模拟柱状图（使用固定高度创建波浪效果）
            HStack(alignment: .bottom, spacing: 8) {
                let heights: [CGFloat] = [30, 50, 70, 60, 40, 55, 45]
                ForEach(0..<7, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 30, height: heights[index])
                        .redacted(reason: .placeholder)
                }
            }
            .frame(height: 100)
            .padding(.horizontal, 20)
            
            // "No Data" 标签
            Text("暂无数据")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondary.opacity(0.05))
        )
    }
    
    private func activityRow(activity: ActivityLog) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // 图标
            Image(systemName: activity.icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(activity.color)
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(activity.color.opacity(0.15))
                )
            
            // 时间和描述
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.time)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
                Text(activity.description)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.secondary.opacity(0.05))
        )
    }
    
    private func emptyStateView() -> some View {
        VStack(spacing: 24) {
            Spacer()
            
            // 图标
            Image(systemName: "moon.stars")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
            
            // 文本
            VStack(spacing: 8) {
                Text("选择一个日期")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                
                Text("点击日历中的日期查看当天的学习详情")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            // 图表占位符（让界面看起来更丰富）
            chartPlaceholder()
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 日期单元格视图
    
    private struct DayCellView: View {
        let date: CalendarDate
        let studyCount: Int
        let isSelected: Bool
        let onTap: () -> Void
        
        @State private var isHovered = false
        
        private var heatmapColor: Color {
            if studyCount == 0 {
                return Color.gray.opacity(0.1)
            } else if studyCount > 0 && studyCount <= 20 {
                return Color.blue.opacity(0.3)
            } else if studyCount > 20 && studyCount <= 50 {
                return Color.blue.opacity(0.6)
            } else {
                return Color.blue // Solid blue for 50+
            }
        }
        
        var body: some View {
            Button(action: onTap) {
                ZStack {
                    // 背景（热力图颜色）
                    RoundedRectangle(cornerRadius: 8)
                        .fill(heatmapColor)
                        .frame(height: 50)
                    
                    // 选中边框（带发光效果）
                    if isSelected {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.blue, lineWidth: 2)
                            .frame(height: 50)
                            .shadow(color: Color.blue.opacity(0.5), radius: 4, x: 0, y: 0)
                    }
                    
                    // 内容
                    VStack(spacing: 4) {
                        Text("\(dayNumber)")
                            .font(.system(.body, design: .rounded))
                            .fontWeight(isSelected ? .bold : .regular)
                            .foregroundColor(date.isCurrentMonth ? .primary : .secondary)
                        
                        // 今天指示器
                        if date.isToday {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 6, height: 6)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            .scaleEffect(isHovered ? 1.1 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
            .onHover { hovering in
                isHovered = hovering
            }
        }
        
        private var dayNumber: Int {
            Calendar.current.component(.day, from: date.date)
        }
    }
    
    // MARK: - 辅助方法
    
    private func extractTime(from iso8601String: String) -> String {
        // 从 ISO 8601 格式字符串中提取时间部分 (HH:mm)
        // 格式可能是 "2024-12-23T09:41:00Z" 或 "2024-12-23T09:41:00+08:00"
        if let timeRange = iso8601String.range(of: "T") {
            let afterT = String(iso8601String[timeRange.upperBound...])
            if let timeEndRange = afterT.range(of: ":") {
                let hourMinute = String(afterT[..<timeEndRange.upperBound])
                if hourMinute.count >= 5 {
                    return String(hourMinute.prefix(5))
                }
            }
        }
        // 如果解析失败，返回默认时间
        return "00:00"
    }
    
    private func isDateSelected(_ date: Date) -> Bool {
        guard let selectedDate = selectedDate else { return false }
        return Calendar.current.isDate(date, inSameDayAs: selectedDate)
    }
    
    private func selectDate(_ date: Date) {
        selectedDate = date
        loadDayActivities(for: date)
    }
    
    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }
    
    private func previousMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = newDate
            loadCalendar()
        }
    }
    
    private func nextMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) {
            currentMonth = newDate
            loadCalendar()
        }
    }
    
    // MARK: - 数据加载
    
    private func loadData() {
        loadCalendar()
        loadStatistics()
    }
    
    private func loadCalendar() {
        isLoading = true
        
        Task {
            do {
                let calendar = Calendar.current
                let month = calendar.component(.month, from: currentMonth)
                let year = calendar.component(.year, from: currentMonth)
                
                let dates = try await calendarService.generateCalendar(month: month, year: year, taskId: taskId)
                
                // 构建 dailyStats 字典
                var stats: [String: Int] = [:]
                for date in dates {
                    if let learningData = date.learningData {
                        let wordCount = learningData.newWordCount + learningData.reviewWordCount
                        stats[date.id] = wordCount
                    } else {
                        stats[date.id] = 0
                    }
                }
                
                await MainActor.run {
                    self.calendarDates = dates
                    self.dailyStats = stats
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
    
    private func loadStatistics() {
        Task {
            do {
                let stats = try await calendarService.getStatistics(taskId: taskId)
                await MainActor.run {
                    self.statistics = stats
                }
            } catch {
                // 忽略错误
            }
        }
    }
    
    private func loadDayActivities(for date: Date) {
        Task {
            do {
                let dateFormatter = ISO8601DateFormatter()
                dateFormatter.formatOptions = [.withFullDate]
                let dateString = dateFormatter.string(from: date)
                
                // 获取该日期的学习记录
                let records = try await dailyLearningRecordService.getRecords(
                    taskId: taskId,
                    startDate: dateString,
                    endDate: dateString
                )
                
                // 构建活动日志
                var activities: [ActivityLog] = []
                
                for record in records {
                    // 从创建时间提取时间部分
                    let timeString = extractTime(from: record.createdAt)
                    
                    if record.newWordCount > 0 {
                        activities.append(ActivityLog(
                            time: timeString,
                            description: "学习了 \(record.newWordCount) 个新单词",
                            icon: "book.fill",
                            color: .blue
                        ))
                    }
                    
                    if record.reviewWordCount > 0 {
                        activities.append(ActivityLog(
                            time: timeString,
                            description: "复习了 \(record.reviewWordCount) 个单词",
                            icon: "arrow.clockwise.circle.fill",
                            color: .green
                        ))
                    }
                    
                    if record.isCheckedIn {
                        activities.append(ActivityLog(
                            time: timeString,
                            description: "完成打卡",
                            icon: "checkmark.circle.fill",
                            color: .orange
                        ))
                    }
                }
                
                // 按时间排序
                activities.sort { $0.time < $1.time }
                
                // 如果没有活动，添加一个空状态
                if activities.isEmpty {
                    activities.append(ActivityLog(
                        time: "--:--",
                        description: "这一天还没有学习记录",
                        icon: "moon.stars",
                        color: .secondary
                    ))
                }
                
                await MainActor.run {
                    self.dailyActivities = activities
                }
            } catch {
                await MainActor.run {
                    self.dailyActivities = []
                }
            }
        }
    }
}

// MARK: - 补卡视图

/// 补卡视图
private struct MakeupCheckInView: View {
    @StateObject private var checkInService = CheckInService()
    @StateObject private var learningTaskService = LearningTaskService()
    @StateObject private var deckService = DeckService()
    
    let taskId: Int?  // 可选，nil 表示需要选择任务
    let onDismiss: () -> Void
    
    @State private var selectedTaskId: Int? = nil
    @State private var availableTasks: [LearningTask] = []
    @State private var taskDeckNames: [Int: String] = [:] // 任务 ID 到词书名称的映射
    
    @State private var availableDates: [String] = []
    @State private var selectedDate: String?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showSuccessAlert = false
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                if taskId == nil {
                    Section("选择任务") {
                        if availableTasks.isEmpty {
                            Text("没有可用的学习任务")
                                .foregroundColor(.secondary)
                        } else {
                            Picker("任务", selection: $selectedTaskId) {
                                Text("请选择任务").tag(nil as Int?)
                                ForEach(availableTasks, id: \.id) { task in
                                    Text(taskDisplayName(for: task)).tag(task.id as Int?)
                                }
                            }
                        }
                    }
                }
                
                Section("选择日期") {
                    if availableDates.isEmpty {
                        Text("没有可补卡的日期")
                            .foregroundColor(.secondary)
                    } else {
                        Picker("日期", selection: $selectedDate) {
                            ForEach(availableDates, id: \.self) { date in
                                Text(formatDate(date)).tag(date as String?)
                            }
                        }
                    }
                }
                
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                }
            }
            .navigationTitle("补卡")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("补卡") {
                        makeUpCheckIn()
                    }
                    .disabled(selectedDate == nil || isLoading || (taskId == nil && selectedTaskId == nil))
                }
            }
            .onAppear {
                if taskId == nil {
                    loadAvailableTasks()
                } else {
                    selectedTaskId = taskId
                }
                loadAvailableDates()
            }
            .alert("补卡成功", isPresented: $showSuccessAlert) {
                Button("确定") {
                    onDismiss()
                    dismiss()
                }
            } message: {
                Text("补卡成功！")
            }
        }
    }
    
    private func loadAvailableTasks() {
        Task {
            do {
                let tasks = try await learningTaskService.getAllLearningTasks()
                await MainActor.run {
                    self.availableTasks = tasks
                    if tasks.count == 1 {
                        self.selectedTaskId = tasks.first?.id
                    }
                }
                
                // 加载每个任务对应的词书名称
                var deckNames: [Int: String] = [:]
                for task in tasks {
                    if let taskId = task.id {
                        do {
                            if let deck = try await deckService.getDeck(id: task.deckId) {
                                deckNames[taskId] = deck.name
                            } else {
                                deckNames[taskId] = "词书 #\(task.deckId)"
                            }
                        } catch {
                            deckNames[taskId] = "词书 #\(task.deckId)"
                        }
                    }
                }
                
                await MainActor.run {
                    self.taskDeckNames = deckNames
                }
            } catch {
                // 忽略错误
            }
        }
    }
    
    /// 获取任务显示名称
    private func taskDisplayName(for task: LearningTask) -> String {
        guard let taskId = task.id else {
            return "任务 #\(task.deckId)"
        }
        return taskDeckNames[taskId] ?? "词书 #\(task.deckId)"
    }
    
    private func loadAvailableDates() {
        let calendar = Calendar.current
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        
        var dates: [String] = []
        let today = Date()
        
        // 获取最近7天的日期（不包括今天）
        for i in 1...7 {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                let dateString = dateFormatter.string(from: date)
                dates.append(dateString)
            }
        }
        
        availableDates = dates
        selectedDate = dates.first
    }
    
    private func makeUpCheckIn() {
        guard let date = selectedDate else {
            return
        }
        
        let finalTaskId = taskId ?? selectedTaskId
        guard let finalTaskId = finalTaskId else {
            errorMessage = "请选择学习任务"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                _ = try await checkInService.makeUpCheckIn(date: date, taskId: finalTaskId)
                await MainActor.run {
                    self.isLoading = false
                    self.showSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        guard let date = formatter.date(from: dateString) else {
            return dateString
        }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "M月d日"
        return displayFormatter.string(from: date)
    }
}

// MARK: - 预览

#Preview {
    StudyCalendarView()
        .frame(width: 1200, height: 800)
}

