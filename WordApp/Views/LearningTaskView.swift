//
//  LearningTaskView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习任务管理界面，支持创建学习任务、换书、查看词表和学习进度追踪
//

import SwiftUI

/// 学习任务管理视图
public struct LearningTaskView: View {
    /// 学习任务服务
    @StateObject private var taskService: LearningTaskService
    
    /// 词书服务
    @StateObject private var deckService: DeckService
    
    /// 学习计划管理器
    @StateObject private var planManager = LearningPlanManager.shared
    
    /// 当前激活的学习任务
    @State private var activeTask: LearningTask? = nil
    
    /// 所有学习任务
    @State private var allTasks: [LearningTask] = []
    
    /// 词书缓存（deckId -> Deck）
    @State private var deckCache: [Int: Deck] = [:]
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 显示词书选择界面
    @State private var showDeckSelection = false
    
    /// 显示词表查看界面
    @State private var showWordList = false
    
    /// 当前查看的词书 ID
    @State private var viewingDeckId: Int? = nil
    
    /// 显示删除确认
    @State private var taskToDelete: LearningTask? = nil
    
    /// 显示创建新任务界面
    @State private var showCreateTask = false
    
    /// 初始化方法
    public init() {
        let service = LearningTaskService()
        _taskService = StateObject(wrappedValue: service)
        _deckService = StateObject(wrappedValue: DeckService())
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Layout.Spacing.large) {
                    // 当前学习任务卡片
                    if let task = activeTask {
                        currentTaskCard(task: task)
                    } else {
                        emptyTaskCard
                    }
                    
                    // 学习任务列表
                    taskListView
                    
                    // 创建新任务按钮
                    createTaskButton
                }
                .padding(Theme.Layout.Spacing.medium)
            }
            .navigationTitle("学习任务")
            .onAppear {
                loadTasks()
            }
            .sheet(isPresented: $showDeckSelection) {
                DeckSelectionWrapper(
                    deckService: deckService,
                    onSelect: { deckId in
                        Task {
                            await createTaskForDeckId(deckId)
                        }
                    }
                )
            }
            .sheet(isPresented: $showWordList) {
                if let deckId = viewingDeckId {
                    DeckWordListView(deckId: deckId)
                }
            }
            .alert("确认删除", isPresented: Binding(
                get: { taskToDelete != nil },
                set: { if !$0 { taskToDelete = nil } }
            )) {
                Button("取消", role: .cancel) {
                    taskToDelete = nil
                }
                Button("删除", role: .destructive) {
                    if let task = taskToDelete {
                        deleteTask(task)
                    }
                }
            } message: {
                if let task = taskToDelete {
                    Text("确定要删除学习任务 \(task.deckId) 吗？此操作不可撤销。")
                }
            }
        }
    }
    
    // MARK: - 视图组件
    
    /// 当前学习任务卡片
    private func currentTaskCard(task: LearningTask) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                // 标题
                HStack {
                    Text("当前学习任务")
                        .font(.headline)
                    Spacer()
                    if task.isActive {
                        Label("激活中", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.success)
                    }
                }
                
                Divider()
                
                // 词书名称
                HStack {
                    Text("词书：")
                        .foregroundColor(.secondary)
                    Text(getDeckName(deckId: task.deckId))
                        .fontWeight(.semibold)
                }
                
                // 进度条
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("学习进度")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(task.currentProgress) / \(task.totalWords)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    
                    ProgressView(value: Double(task.currentProgress), total: Double(max(task.totalWords, 1)))
                        .progressViewStyle(LinearProgressViewStyle(tint: Theme.Colors.primary))
                }
                
                // 每日目标
                HStack(spacing: Theme.Layout.Spacing.large) {
                    VStack(alignment: .leading) {
                        Text("每日新词")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(task.dailyNewWordGoal)")
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                    
                    Divider()
                        .frame(height: 40)
                    
                    VStack(alignment: .leading) {
                        Text("每日复习")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(task.dailyReviewGoal)")
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                }
                
                Divider()
                
                // 操作按钮
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    Button(action: {
                        showDeckSelection = true
                    }) {
                        Label("换书", systemImage: "arrow.triangle.2.circlepath")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    
                    Button(action: {
                        viewingDeckId = task.deckId
                        showWordList = true
                    }) {
                        Label("查看词表", systemImage: "list.bullet")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
    
    /// 空任务卡片
    private var emptyTaskCard: some View {
        CardView {
            VStack(spacing: Theme.Layout.Spacing.medium) {
                Image(systemName: "book.closed")
                    .font(.system(size: 48))
                    .foregroundColor(.secondary)
                
                Text("还没有学习任务")
                    .font(.headline)
                
                Text("创建一个学习任务开始学习吧")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Button(action: {
                    showDeckSelection = true
                }) {
                    Label("创建学习任务", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(Theme.Layout.Spacing.large)
        }
    }
    
    /// 学习任务列表
    private var taskListView: some View {
        CardView {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                Text("所有学习任务")
                    .font(.headline)
                
                Divider()
                
                if allTasks.isEmpty {
                    Text("暂无学习任务")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(Theme.Layout.Spacing.large)
                } else {
                    ForEach(allTasks) { task in
                        taskRow(task: task)
                        
                        if task.id != allTasks.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
    }
    
    /// 任务行
    private func taskRow(task: LearningTask) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(getDeckName(deckId: task.deckId))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    if task.isActive {
                        Label("激活", systemImage: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundColor(Theme.Colors.success)
                    }
                }
                
                Text("进度: \(task.currentProgress) / \(task.totalWords)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("创建于: \(formatDate(task.createdAt))")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: Theme.Layout.Spacing.small) {
                if !task.isActive {
                    Button(action: {
                        activateTask(task)
                    }) {
                        Label("激活", systemImage: "checkmark")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                }
                
                Button(role: .destructive, action: {
                    taskToDelete = task
                }) {
                    Label("删除", systemImage: "trash")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.vertical, Theme.Layout.Spacing.small)
    }
    
    /// 创建新任务按钮
    private var createTaskButton: some View {
        Button(action: {
            showDeckSelection = true
        }) {
            Label("创建新学习任务", systemImage: "plus.circle.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }
    
    // MARK: - 数据操作
    
    /// 加载任务
    private func loadTasks() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let tasks = try await taskService.getAllLearningTasks()
                let active = try await taskService.getActiveLearningTask()
                
                // 加载词书信息
                var cache: [Int: Deck] = [:]
                for task in tasks {
                    if cache[task.deckId] == nil {
                        if let deck = try await deckService.getDeck(id: task.deckId) {
                            cache[task.deckId] = deck
                        }
                    }
                }
                
                await MainActor.run {
                    self.allTasks = tasks
                    self.activeTask = active
                    self.deckCache = cache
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
    
    /// 为词书创建学习任务
    private func createTaskForDeck(_ deck: Deck) {
        guard let deckId = deck.id else { return }
        Task {
            await createTaskForDeckId(deckId)
        }
    }
    
    /// 为词书 ID 创建学习任务
    private func createTaskForDeckId(_ deckId: Int) async {
        // 从学习计划获取默认目标
        let plan = planManager.loadPlan()
        let dailyNewWordGoal = plan.dailyNewWordGoal
        let dailyReviewGoal = plan.dailyReviewGoal
        
        do {
            let task = try await taskService.createLearningTask(
                deckId: deckId,
                dailyNewWordGoal: dailyNewWordGoal,
                dailyReviewGoal: dailyReviewGoal
            )
            
            // 自动激活
            try await taskService.activateLearningTask(id: task.id!)
            
            await MainActor.run {
                loadTasks()
                showDeckSelection = false
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    /// 激活任务
    private func activateTask(_ task: LearningTask) {
        guard let id = task.id else { return }
        
        Task {
            do {
                try await taskService.activateLearningTask(id: id)
                await MainActor.run {
                    loadTasks()
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    /// 删除任务
    private func deleteTask(_ task: LearningTask) {
        guard let id = task.id else { return }
        
        Task {
            do {
                try await taskService.deleteLearningTask(id: id)
                await MainActor.run {
                    loadTasks()
                    taskToDelete = nil
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    // MARK: - 辅助方法
    
    /// 获取词书名称
    private func getDeckName(deckId: Int) -> String {
        if let deck = deckCache[deckId] {
            return deck.name
        }
        return "词书 #\(deckId)"
    }
    
    /// 格式化日期
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .short
            displayFormatter.timeStyle = .none
            return displayFormatter.string(from: date)
        }
        return dateString
    }
}

/// 词书单词列表视图
struct DeckWordListView: View {
    let deckId: Int
    @StateObject private var deckService = DeckService()
    @State private var words: [Word] = []
    @State private var isLoading = false
    @State private var searchText = ""
    @State private var filterOptions = FilterOptions()
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            WordListView(
                words: words,
                searchText: $searchText,
                filterOptions: $filterOptions
            )
            .navigationTitle("词表")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadWords()
        }
    }
    
    private func loadWords() {
        isLoading = true
        Task {
            do {
                let loadedWords = try await deckService.getDeckWords(deckId: deckId)
                await MainActor.run {
                    self.words = loadedWords
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
}

/// 词书选择包装视图（用于单选场景）
private struct DeckSelectionWrapper: View {
    let deckService: DeckService
    let onSelect: (Int) -> Void
    
    @State private var selectedDeckIds: Set<Int> = []
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            DeckSelectionView(
                deckService: deckService,
                selectedDeckIds: $selectedDeckIds
            )
            .navigationTitle("选择词书")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("确定") {
                        if let firstDeckId = selectedDeckIds.first {
                            onSelect(firstDeckId)
                            dismiss()
                        }
                    }
                    .disabled(selectedDeckIds.isEmpty)
                }
            }
        }
    }
}

/// 学习任务视图预览
#Preview {
    LearningTaskView()
        .frame(width: 800, height: 600)
}

