//
//  UserFeedbackHistoryView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  用户自评历史记录视图
//

import SwiftUI

/// 用户自评历史记录视图
public struct UserFeedbackHistoryView: View {
    /// 用户反馈服务
    @StateObject private var feedbackService = UserFeedbackService()
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 反馈列表
    @State private var feedbacks: [UserFeedback] = []
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 日期筛选（今天、本周、本月、全部）
    @State private var dateFilter: DateFilter = .all
    
    /// 反馈类型筛选
    @State private var typeFilter: FeedbackType? = nil
    
    /// 搜索文本
    @State private var searchText: String = ""
    
    /// 日期筛选枚举
    enum DateFilter: String, CaseIterable {
        case today = "今天"
        case thisWeek = "本周"
        case thisMonth = "本月"
        case all = "全部"
    }
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 0) {
            // 筛选栏
            filterBar
            
            // 反馈列表
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage {
                errorView(message: error)
            } else if filteredFeedbacks.isEmpty {
                emptyStateView
            } else {
                feedbackListView
            }
        }
        .background(Theme.Colors.background)
        .navigationTitle("自评历史")
        .onAppear {
            loadFeedbacks()
        }
    }
    
    // MARK: - 筛选栏
    
    /// 筛选栏视图
    private var filterBar: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            // 日期筛选
            HStack(spacing: Theme.Layout.Spacing.medium) {
                Text("日期筛选：")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Picker("日期筛选", selection: $dateFilter) {
                    ForEach(DateFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: dateFilter) { _ in
                    loadFeedbacks()
                }
            }
            
            // 类型筛选和搜索
            HStack(spacing: Theme.Layout.Spacing.medium) {
                // 类型筛选
                Picker("反馈类型", selection: $typeFilter) {
                    Text("全部").tag(FeedbackType?.none)
                    ForEach(FeedbackType.allCases, id: \.self) { type in
                        Text(type.displayName).tag(FeedbackType?.some(type))
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 120)
                .onChange(of: typeFilter) { _ in
                    // 筛选已加载的数据，不需要重新加载
                }
                
                // 搜索框
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Theme.Colors.textSecondary)
                    TextField("搜索单词", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(Theme.Layout.Padding.small)
                .background(Theme.Colors.secondaryBackground)
                .cornerRadius(Theme.Layout.CornerRadius.medium)
            }
        }
        .padding(Theme.Layout.Padding.medium)
        .background(Theme.Colors.secondaryBackground)
    }
    
    // MARK: - 反馈列表
    
    /// 反馈列表视图
    private var feedbackListView: some View {
        List {
            ForEach(filteredFeedbacks) { feedback in
                feedbackRowView(feedback: feedback)
            }
        }
        .listStyle(.plain)
    }
    
    /// 反馈行视图
    private func feedbackRowView(feedback: UserFeedback) -> some View {
        CardView(style: .compact) {
            HStack(spacing: Theme.Layout.Spacing.medium) {
                // 反馈类型图标
                Image(systemName: feedback.feedbackType.iconName)
                    .font(.system(size: 24))
                    .foregroundColor(feedbackTypeColor(feedback.feedbackType))
                    .frame(width: 40, height: 40)
                
                // 单词信息
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    if let word = getWord(for: feedback) {
                        Text(word.word)
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textPrimary)
                    } else {
                        Text("单词 ID: \(feedback.wordId)")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Text(feedback.feedbackType.displayName)
                        .font(Theme.Fonts.caption)
                        .foregroundColor(feedbackTypeColor(feedback.feedbackType))
                }
                
                Spacer()
                
                // 时间戳
                VStack(alignment: .trailing, spacing: Theme.Layout.Spacing.tiny) {
                    Text(formatDate(feedback.timestamp))
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text(formatTime(feedback.timestamp))
                        .font(Theme.Fonts.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
        .padding(.vertical, Theme.Layout.Spacing.tiny)
    }
    
    // MARK: - 辅助视图
    
    /// 错误视图
    private func errorView(message: String) -> some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.error)
            
            Text("加载失败")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text(message)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Button("重试") {
                loadFeedbacks()
            }
            .buttonStyle(Theme.ButtonStyle.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.Layout.Padding.large)
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("暂无自评记录")
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)
            
            Text("开始学习并自评单词吧")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 数据和方法
    
    /// 筛选后的反馈列表
    private var filteredFeedbacks: [UserFeedback] {
        var result = feedbacks
        
        // 日期筛选
        result = result.filter { feedback in
            switch dateFilter {
            case .today:
                return isToday(feedback.timestamp)
            case .thisWeek:
                return isThisWeek(feedback.timestamp)
            case .thisMonth:
                return isThisMonth(feedback.timestamp)
            case .all:
                return true
            }
        }
        
        // 类型筛选
        if let typeFilter = typeFilter {
            result = result.filter { $0.feedbackType == typeFilter }
        }
        
        // 搜索筛选
        if !searchText.isEmpty {
            result = result.filter { feedback in
                if let word = getWord(for: feedback) {
                    return word.word.lowercased().contains(searchText.lowercased())
                }
                return false
            }
        }
        
        return result
    }
    
    /// 加载反馈列表
    private func loadFeedbacks() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let allFeedbacks = try await feedbackService.getAllFeedback()
                await MainActor.run {
                    self.feedbacks = allFeedbacks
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
    
    /// 获取单词（通过反馈）
    private func getWord(for feedback: UserFeedback) -> Word? {
        do {
            return try repository.getWord(id: Int64(feedback.wordId))
        } catch {
            return nil
        }
    }
    
    /// 反馈类型颜色
    private func feedbackTypeColor(_ type: FeedbackType) -> Color {
        switch type {
        case .known:
            return Theme.Colors.success
        case .fuzzy:
            return Theme.Colors.warning
        case .unknown:
            return Theme.Colors.error
        }
    }
    
    /// 格式化日期
    private func formatDate(_ timestamp: String) -> String {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timestamp) else {
            return timestamp
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: date)
    }
    
    /// 格式化时间
    private func formatTime(_ timestamp: String) -> String {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timestamp) else {
            return timestamp
        }
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        return timeFormatter.string(from: date)
    }
    
    /// 判断是否为今天
    private func isToday(_ timestamp: String) -> Bool {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timestamp) else {
            return false
        }
        return Calendar.current.isDateInToday(date)
    }
    
    /// 判断是否在本周
    private func isThisWeek(_ timestamp: String) -> Bool {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timestamp) else {
            return false
        }
        return Calendar.current.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    /// 判断是否在本月
    private func isThisMonth(_ timestamp: String) -> Bool {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timestamp) else {
            return false
        }
        return Calendar.current.isDate(date, equalTo: Date(), toGranularity: .month)
    }
}

/// 用户自评历史记录视图预览
#Preview {
    NavigationStack {
        UserFeedbackHistoryView()
            .environmentObject(WordRepositoryImpl())
    }
    .frame(width: 800, height: 600)
}

