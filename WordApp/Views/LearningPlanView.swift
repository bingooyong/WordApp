//
//  LearningPlanView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习计划配置界面，支持每日目标设置和词书选择
//

import SwiftUI

/// 学习计划配置视图
public struct LearningPlanView: View {
    /// 学习计划管理器
    @StateObject private var planManager = LearningPlanManager.shared
    
    /// 词书服务
    @StateObject private var deckService: DeckService
    
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 每日新词目标
    @State private var dailyNewWordGoal: Int = 20
    
    /// 每日复习目标
    @State private var dailyReviewGoal: Int = 30
    
    /// 选中的词书 ID 列表
    @State private var selectedDeckIds: Set<Int> = []
    
    /// 词书列表（用于显示选中词书信息）
    @State private var allDecks: [Deck] = []
    
    /// 验证错误
    @State private var validationError: String? = nil
    
    /// 保存状态
    @State private var isSaving = false
    
    /// 保存成功提示
    @State private var showSuccessAlert = false
    
    /// 初始化方法
    public init() {
        let service = DeckService()
        _deckService = StateObject(wrappedValue: service)
    }
    
    public var body: some View {
        ScrollView {
            VStack(spacing: Theme.Layout.Spacing.large) {
                // 每日目标设置区域
                dailyGoalSection
                
                // 词书选择区域
                deckSelectionSection
                
                // 验证错误提示
                if let error = validationError {
                    validationErrorView(message: error)
                }
                
                // 保存按钮
                saveButton
            }
            .padding(Theme.Layout.Padding.large)
        }
        .background(Theme.Colors.background)
        .navigationTitle("学习计划配置")
        .onAppear {
            loadCurrentPlan()
            loadDecks()
        }
        .alert("保存成功", isPresented: $showSuccessAlert) {
            Button("确定") {
                showSuccessAlert = false
            }
        } message: {
            Text("学习计划已保存")
        }
    }
    
    // MARK: - 每日目标设置区域
    
    /// 每日目标设置区域
    private var dailyGoalSection: some View {
        CardView(style: .default) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("每日目标")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                // 新词数量设置
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("每日新词目标")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    HStack {
                        Stepper(
                            value: $dailyNewWordGoal,
                            in: 1...100,
                            step: 1
                        ) {
                            Text("\(dailyNewWordGoal) 个")
                                .font(Theme.Fonts.title3)
                                .foregroundColor(Theme.Colors.primary)
                                .frame(minWidth: 80, alignment: .leading)
                        }
                    }
                    
                    Text("建议范围：10-50 个")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Divider()
                
                // 复习数量设置
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("每日复习目标")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    HStack {
                        Stepper(
                            value: $dailyReviewGoal,
                            in: 1...100,
                            step: 1
                        ) {
                            Text("\(dailyReviewGoal) 个")
                                .font(Theme.Fonts.title3)
                                .foregroundColor(Theme.Colors.primary)
                                .frame(minWidth: 80, alignment: .leading)
                        }
                    }
                    
                    Text("建议范围：20-60 个")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
    }
    
    // MARK: - 词书选择区域
    
    /// 词书选择区域
    private var deckSelectionSection: some View {
        CardView(style: .default) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("选择词书")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Text("选择要学习的词书。如果未选择，将学习所有单词。")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                // 词书选择组件
                DeckSelectionView(
                    deckService: deckService,
                    selectedDeckIds: $selectedDeckIds
                )
                .frame(height: 400)
                
                // 选中词书信息
                if !selectedDeckIds.isEmpty {
                    Divider()
                    
                    selectedDecksInfoView
                } else {
                    Divider()
                    
                    Text("未选择词书，将学习所有单词")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
    
    /// 选中词书信息视图
    private var selectedDecksInfoView: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
            Text("已选择 \(selectedDeckIds.count) 个词书")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textPrimary)
            
            // 显示选中词书的名称和单词数量
            let selectedDecks = allDecks.filter { deck in
                deck.id != nil && selectedDeckIds.contains(deck.id!)
            }
            
            if !selectedDecks.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    ForEach(selectedDecks) { deck in
                        HStack {
                            Text(deck.name)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.textPrimary)
                            
                            Spacer()
                            
                            Text("\(deck.wordCount ?? 0) 个单词")
                                .font(Theme.Fonts.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
                
                // 总单词数量
                let totalWords = selectedDecks.reduce(0) { $0 + ($1.wordCount ?? 0) }
                Text("总计：\(totalWords) 个单词")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.primary)
                    .padding(.top, Theme.Layout.Spacing.tiny)
            }
        }
    }
    
    // MARK: - 验证错误视图
    
    /// 验证错误视图
    private func validationErrorView(message: String) -> some View {
        HStack(spacing: Theme.Layout.Spacing.small) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Theme.Colors.error)
            
            Text(message)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.error)
        }
        .padding(Theme.Layout.Padding.medium)
        .background(Theme.Colors.error.opacity(0.1))
        .cornerRadius(Theme.Layout.CornerRadius.medium)
    }
    
    // MARK: - 保存按钮
    
    /// 保存按钮
    private var saveButton: some View {
        Button(action: {
            savePlan()
        }) {
            HStack {
                if isSaving {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "checkmark.circle.fill")
                }
                Text("保存学习计划")
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(Theme.ButtonStyle.primary)
        .disabled(isSaving)
    }
    
    // MARK: - 数据操作
    
    /// 加载当前学习计划
    private func loadCurrentPlan() {
        let plan = planManager.loadPlan()
        dailyNewWordGoal = plan.dailyNewWordGoal
        dailyReviewGoal = plan.dailyReviewGoal
        selectedDeckIds = Set(plan.selectedDeckIds)
    }
    
    /// 加载词书列表
    private func loadDecks() {
        Task {
            do {
                let decks = try await deckService.getAllDecks()
                await MainActor.run {
                    self.allDecks = decks
                }
            } catch {
                // 忽略错误
            }
        }
    }
    
    /// 验证学习计划
    /// - Returns: 验证错误信息，如果验证通过返回 nil
    private func validatePlan() -> String? {
        // 验证每日目标范围
        if dailyNewWordGoal < 1 || dailyNewWordGoal > 100 {
            return "每日新词目标必须在 1-100 之间"
        }
        
        if dailyReviewGoal < 1 || dailyReviewGoal > 100 {
            return "每日复习目标必须在 1-100 之间"
        }
        
        // 验证词书是否包含足够的单词（如果选择了词书）
        if !selectedDeckIds.isEmpty {
            let selectedDecks = allDecks.filter { deck in
                deck.id != nil && selectedDeckIds.contains(deck.id!)
            }
            
            let totalWords = selectedDecks.reduce(0) { $0 + ($1.wordCount ?? 0) }
            let requiredWords = dailyNewWordGoal + dailyReviewGoal
            
            if totalWords < requiredWords {
                return "选中的词书包含的单词数量（\(totalWords)）少于所需数量（\(requiredWords)）。请选择包含更多单词的词书。"
            }
        }
        
        return nil
    }
    
    /// 保存学习计划
    private func savePlan() {
        // 验证
        if let error = validatePlan() {
            validationError = error
            return
        }
        
        validationError = nil
        isSaving = true
        
        // 创建学习计划对象
        let plan = LearningPlan(
            dailyNewWordGoal: dailyNewWordGoal,
            dailyReviewGoal: dailyReviewGoal,
            selectedDeckIds: Array(selectedDeckIds)
        )
        
        // 保存
        if planManager.savePlan(plan) {
            showSuccessAlert = true
        } else {
            validationError = "保存失败，请重试"
        }
        
        isSaving = false
    }
}

/// 学习计划配置视图预览
#Preview {
    NavigationStack {
        LearningPlanView()
            .environmentObject(WordRepositoryImpl())
    }
    .frame(width: 800, height: 600)
}

