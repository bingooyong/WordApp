//
//  ReviewPlanView.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  智能复习计划可视化视图
//

import SwiftUI

public struct ReviewPlanView: View {
    @StateObject private var reviewPlanService = ReviewPlanService()
    @StateObject private var reviewScheduler = ReviewScheduler.shared
    
    let taskId: Int
    
    @State private var reviewPlan: ReviewPlan?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    public init(taskId: Int) {
        self.taskId = taskId
    }
    
    public var body: some View {
        ScrollView {
            VStack(spacing: Theme.Layout.Spacing.large) {
                if isLoading {
                    ProgressView("加载复习计划中...")
                        .padding()
                } else if let error = errorMessage {
                    Text("错误: \(error)")
                        .foregroundColor(Theme.Colors.error)
                        .padding()
                } else if let plan = reviewPlan {
                    // 今日待复习总数
                    todayReviewCountCard(totalCount: plan.totalReviewCount)
                    
                    // 未来 5 天复习计划
                    futureReviewPlanCard(dailyPlans: plan.dailyPlans)
                    
                    // 复习建议
                    reviewSuggestionCard(totalCount: plan.totalReviewCount)
                }
            }
            .padding()
        }
        .navigationTitle("智能复习计划")
        .onAppear {
            loadReviewPlan()
        }
    }
    
    // MARK: - 今日待复习总数卡片
    
    private func todayReviewCountCard(totalCount: Int) -> some View {
        CardView {
            VStack(spacing: Theme.Layout.Spacing.medium) {
                Text("今日待复习")
                    .font(Theme.Fonts.title3)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("\(totalCount)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(Theme.Colors.primary)
                
                Text("个单词")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Layout.Spacing.large)
        }
    }
    
    // MARK: - 未来 5 天复习计划卡片
    
    private func futureReviewPlanCard(dailyPlans: [DailyReviewPlan]) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("未来 5 天复习计划")
                    .font(Theme.Fonts.title2)
                    .fontWeight(.semibold)
                
                ForEach(dailyPlans) { dailyPlan in
                    dailyPlanRow(plan: dailyPlan)
                }
            }
        }
    }
    
    private func dailyPlanRow(plan: DailyReviewPlan) -> some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
            HStack {
                Text(formatDate(plan.date))
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Spacer()
                
                Text("\(plan.totalCount) 个")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            // 柱状图
            HStack(alignment: .bottom, spacing: 4) {
                // 高记忆度（绿色）
                if plan.highMemoryCount > 0 {
                    Rectangle()
                        .fill(Theme.Colors.success)
                        .frame(width: CGFloat(plan.highMemoryCount) * 2, height: 20)
                }
                
                // 中记忆度（黄色）
                if plan.mediumMemoryCount > 0 {
                    Rectangle()
                        .fill(Theme.Colors.warning)
                        .frame(width: CGFloat(plan.mediumMemoryCount) * 2, height: 20)
                }
                
                // 低记忆度（红色）
                if plan.lowMemoryCount > 0 {
                    Rectangle()
                        .fill(Theme.Colors.error)
                        .frame(width: CGFloat(plan.lowMemoryCount) * 2, height: 20)
                }
                
                Spacer()
            }
            .frame(height: 20)
            
            // 图例
            HStack(spacing: Theme.Layout.Spacing.medium) {
                if plan.highMemoryCount > 0 {
                    legendItem(color: Theme.Colors.success, count: plan.highMemoryCount, label: "高记忆度")
                }
                if plan.mediumMemoryCount > 0 {
                    legendItem(color: Theme.Colors.warning, count: plan.mediumMemoryCount, label: "中记忆度")
                }
                if plan.lowMemoryCount > 0 {
                    legendItem(color: Theme.Colors.error, count: plan.lowMemoryCount, label: "低记忆度")
                }
            }
            .font(Theme.Fonts.caption)
        }
        .padding(.vertical, Theme.Layout.Spacing.small)
        .padding(.horizontal, Theme.Layout.Padding.small)
        .background(Theme.Colors.secondaryBackground)
        .cornerRadius(Theme.Layout.CornerRadius.small)
    }
    
    private func legendItem(color: Color, count: Int, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text("\(label): \(count)")
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    // MARK: - 复习建议卡片
    
    private func reviewSuggestionCard(totalCount: Int) -> some View {
        CardView {
            VStack(spacing: Theme.Layout.Spacing.medium) {
                Text("复习建议")
                    .font(Theme.Fonts.title3)
                    .fontWeight(.semibold)
                
                if totalCount > 0 {
                    Text("建议今天复习 50 个词")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Button("马上复习第一轮 50 个词") {
                        // TODO: 导航到复习界面
                    }
                    .buttonStyle(Theme.ButtonStyle.primary)
                    .padding(.top, Theme.Layout.Spacing.small)
                } else {
                    Text("今天没有需要复习的单词")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Layout.Spacing.medium)
        }
    }
    
    // MARK: - 辅助方法
    
    private func loadReviewPlan() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let plan = try await reviewPlanService.generateReviewPlan(taskId: taskId, days: 5)
                await MainActor.run {
                    self.reviewPlan = plan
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

#Preview {
    NavigationStack {
        ReviewPlanView(taskId: 1)
    }
}

