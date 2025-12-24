//
//  ImportView.swift
//  WordApp
//
//  Created by Agent_IntegrationEngineer on 2024-01-15.
//  数据导入视图，提供文件选择、导入选项、进度显示和结果展示功能
//  Redesigned on 2024-12-23 with modern Glassmorphism design system
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

/// 导入历史记录
struct ImportHistory: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let filePath: String
    let totalWords: Int
    let successCount: Int
    let failureCount: Int
    let skippedCount: Int
    let updatedCount: Int
    
    /// 格式化时间戳
    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: timestamp)
    }
}

/// 导入状态
enum ImportStatus {
    case idle           // 未开始
    case parsing        // 解析中
    case importing      // 导入中
    case completed      // 完成
    case failed         // 失败
}

/// 导入视图
public struct ImportView: View {
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 颜色方案
    @Environment(\.colorScheme) var colorScheme
    
    // MARK: - 状态管理
    
    /// 选中的文件路径
    @State private var selectedFilePath: String? = nil
    
    /// 冲突处理策略
    @State private var conflictResolution: ConflictResolution = .update
    
    /// 导入状态
    @State private var importStatus: ImportStatus = .idle
    
    /// 导入进度（0.0-1.0）
    @State private var importProgress: Double = 0.0
    
    /// 当前状态描述
    @State private var statusMessage: String = "准备导入"
    
    /// 导入结果
    @State private var importResult: ImportResult? = nil
    
    /// 导入历史记录
    @State private var importHistory: [ImportHistory] = []
    
    /// 显示错误详情
    @State private var showErrorDetail = false
    @State private var selectedError: ImportError? = nil
    
    /// 显示警告详情
    @State private var showWarningDetail = false
    
    /// 显示冲突详情
    @State private var showConflictDetail = false
    
    /// 显示清除历史确认对话框
    @State private var showClearHistoryAlert = false
    
    /// 拖放状态
    @State private var isDraggingOver = false
    
    /// 选中文件的 URL（用于显示文件信息）
    @State private var selectedFileURL: URL? = nil
    
    /// Toast 通知状态
    @State private var showToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .info
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                backgroundGradient
                
                // 主内容
                ScrollView {
                    VStack(spacing: 32) {
                        // 内容容器（响应式最大宽度）
                        VStack(spacing: 32) {
                            // 中央拖放区域
                            dropZoneCard
                            
                            // 冲突策略选择
                            conflictResolutionCards
                            
                            // 导入按钮和进度
                            importActionArea
                            
                            // 导入结果
                            if let result = importResult {
                                importResultCard(result: result)
                            }
                            
                            // 导入历史
                            if !importHistory.isEmpty {
                                importHistoryCard
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 32)
                        .frame(maxWidth: 1000) // 限制最大宽度
                    }
                }
            }
            .navigationTitle("导入数据")
            .onAppear {
                loadImportHistory()
            }
            .toast(
                isPresenting: $showToast,
                type: toastType,
                message: toastMessage,
                duration: 3.0
            )
        }
    }
    
    // MARK: - 背景
    
    /// 背景渐变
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
    
    // MARK: - 拖放区域卡片
    
    private var dropZoneCard: some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 20,
            padding: 40
        ) {
            Group {
                if let fileURL = selectedFileURL, let filePath = selectedFilePath {
                    // 文件已选择状态
                    selectedFileView(fileURL: fileURL, filePath: filePath)
                } else {
                    // 拖放区域
                    dropZoneView
                }
            }
        }
        .frame(minHeight: 280)
        .onDrop(of: [.fileURL], isTargeted: $isDraggingOver) { providers in
            handleFileDrop(providers: providers)
        }
        .hoverEffect(scale: 1.01, shadowRadius: 8)
    }
    
    /// 拖放区域视图
    private var dropZoneView: some View {
        VStack(spacing: 20) {
            // 图标
            Image(systemName: isDraggingOver ? "doc.badge.plus.fill" : "square.and.arrow.down")
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: isDraggingOver ? [.blue, .blue.opacity(0.7)] : [.gray, .gray.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .scaleEffect(isDraggingOver ? 1.1 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isDraggingOver)
            
            // 文本
            VStack(spacing: 8) {
                Text(isDraggingOver ? "松开以导入文件" : "拖放 JSON 文件到这里")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Text("或点击浏览文件")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            // 浏览按钮
            Button(action: selectFile) {
                HStack(spacing: 8) {
                    Image(systemName: "folder.fill")
                    Text("浏览文件")
                }
                .font(.system(.body, design: .rounded))
                .fontWeight(.medium)
            }
            .buttonStyle(ModernButtonStyle(color: .indigo, icon: "folder.fill"))
            .disabled(importStatus == .parsing || importStatus == .importing)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    isDraggingOver ? Color.blue : Color.gray.opacity(0.3),
                    style: StrokeStyle(
                        lineWidth: isDraggingOver ? 3 : 2,
                        dash: isDraggingOver ? [] : [10, 5]
                    )
                )
        )
    }
    
    /// 已选择文件视图
    private func selectedFileView(fileURL: URL, filePath: String) -> some View {
        VStack(spacing: 20) {
            // 文件图标
            Image(systemName: "doc.text.fill")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .blue.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
            
            // 文件信息
            VStack(spacing: 8) {
                Text(fileURL.lastPathComponent)
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                
                if let fileSize = getFileSize(url: fileURL) {
                    Text(fileSize)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Text(filePath)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            
            // 移除按钮
            Button(action: {
                selectedFilePath = nil
                selectedFileURL = nil
                importResult = nil
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "xmark.circle.fill")
                    Text("移除文件")
                }
                .font(.system(.subheadline, design: .rounded))
            }
            .buttonStyle(ModernButtonStyle(color: .red, icon: "xmark.circle.fill"))
            .disabled(importStatus == .parsing || importStatus == .importing)
        }
        .frame(maxWidth: .infinity)
    }
    
    /// 处理文件拖放
    private func handleFileDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
            guard error == nil else { return }
            
            var url: URL?
            
            // 处理不同类型的 URL 数据
            if let data = item as? Data {
                url = URL(dataRepresentation: data, relativeTo: nil)
            } else if let urlItem = item as? URL {
                url = urlItem
            } else if let string = item as? String {
                url = URL(fileURLWithPath: string)
            }
            
            guard let fileURL = url,
                  fileURL.pathExtension.lowercased() == "json" else {
                return
            }
            
            Task { @MainActor in
                selectedFileURL = fileURL
                selectedFilePath = fileURL.path
                importResult = nil
            }
        }
        
        return true
    }
    
    /// 获取文件大小
    private func getFileSize(url: URL) -> String? {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let fileSize = attributes[.size] as? Int64 else {
            return nil
        }
        
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: fileSize)
    }
    
    // MARK: - 冲突策略选择卡片
    
    private var conflictResolutionCards: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("冲突处理策略")
                .font(.system(.title3, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.textPrimary)
            
            HStack(spacing: 16) {
                // 更新选项
                conflictOptionCard(
                    title: "更新已存在的数据",
                    description: "用新数据覆盖已存在的单词",
                    icon: "arrow.triangle.2.circlepath",
                    color: .blue,
                    isSelected: conflictResolution == .update,
                    action: {
                        conflictResolution = .update
                    }
                )
                
                // 跳过选项
                conflictOptionCard(
                    title: "跳过已存在的数据",
                    description: "保留现有数据，忽略新数据",
                    icon: "arrow.turn.up.left",
                    color: .indigo,
                    isSelected: conflictResolution == .skip,
                    action: {
                        conflictResolution = .skip
                    }
                )
            }
        }
    }
    
    /// 冲突策略选项卡片
    private func conflictOptionCard(
        title: String,
        description: String,
        icon: String,
        color: Color,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            GlassCardView(
                material: isSelected ? .thickMaterial : .regularMaterial,
                cornerRadius: 16,
                padding: 20
            ) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        // 图标
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [color, color.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                        
                        Spacer()
                        
                        // 选中标记
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(color)
                        }
                    }
                    
                    // 标题
                    Text(title)
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    // 描述
                    Text(description)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? color : Color.clear,
                        lineWidth: isSelected ? 3 : 0
                    )
            )
        }
        .buttonStyle(.plain)
        .hoverEffect(scale: 1.03, shadowRadius: 10)
        .disabled(importStatus == .parsing || importStatus == .importing)
    }
    
    // MARK: - 导入操作区域
    
    private var importActionArea: some View {
        VStack(spacing: 16) {
            // 导入按钮或进度显示
            if importStatus == .parsing || importStatus == .importing {
                // 进度状态
                GlassCardView(
                    material: .regularMaterial,
                    cornerRadius: 16,
                    padding: 24
                ) {
                    VStack(spacing: 16) {
                        // 进度条
                        LinearProgressView(value: importProgress, total: 1.0)
                            .frame(maxWidth: .infinity)
                        
                        // 状态信息
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(statusMessage)
                                    .font(.system(.body, design: .rounded))
                                    .fontWeight(.medium)
                                    .foregroundColor(Theme.Colors.textPrimary)
                                
                                Text("\(Int(importProgress * 100))%")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                            
                            Spacer()
                        }
                    }
                }
            } else {
                // 导入按钮
                Button(action: startImport) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.down.doc.fill")
                        Text("开始导入")
                    }
                    .font(.system(.body, design: .rounded))
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ModernButtonStyle(color: .blue, icon: "arrow.down.doc.fill"))
                .disabled(selectedFilePath == nil || importStatus == .parsing || importStatus == .importing)
            }
        }
    }
    
    // MARK: - 导入结果卡片
    
    @ViewBuilder
    private func importResultCard(result: ImportResult) -> some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 18,
            padding: 20
        ) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                // 结果标题
                HStack {
                    Text("导入结果")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    Spacer()
                    
                    if result.isSuccess {
                        Label("成功", systemImage: "checkmark.circle.fill")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.success)
                    } else {
                        Label("有错误", systemImage: "exclamationmark.triangle.fill")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.error)
                    }
                }
                
                // 统计信息
                VStack(spacing: Theme.Layout.Spacing.small) {
                    HStack {
                        Text("总单词数:")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Spacer()
                        Text("\(result.totalWords)")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    
                    HStack {
                        Text("成功:")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Spacer()
                        Text("\(result.successCount)")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.success)
                    }
                    
                    if result.failureCount > 0 {
                        HStack {
                            Text("失败:")
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Spacer()
                            Text("\(result.failureCount)")
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.error)
                        }
                    }
                    
                    if result.skippedCount > 0 {
                        HStack {
                            Text("跳过:")
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Spacer()
                            Text("\(result.skippedCount)")
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    if result.updatedCount > 0 {
                        HStack {
                            Text("更新:")
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.textSecondary)
                            Spacer()
                            Text("\(result.updatedCount)")
                                .font(Theme.Fonts.body)
                                .foregroundColor(Theme.Colors.primary)
                        }
                    }
                }
                
                Divider()
                
                // 错误列表
                if !result.errors.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                        Button(action: {
                            showErrorDetail = true
                        }) {
                            HStack {
                                Text("错误 (\(result.errors.count))")
                                    .font(Theme.Fonts.subheadline)
                                    .foregroundColor(Theme.Colors.error)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // 警告列表
                if !result.warnings.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                        Button(action: {
                            showWarningDetail = true
                        }) {
                            HStack {
                                Text("警告 (\(result.warnings.count))")
                                    .font(Theme.Fonts.subheadline)
                                    .foregroundColor(Theme.Colors.warning)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // 冲突列表
                if !result.conflicts.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                        Button(action: {
                            showConflictDetail = true
                        }) {
                            HStack {
                                Text("冲突 (\(result.conflicts.count))")
                                    .font(Theme.Fonts.subheadline)
                                    .foregroundColor(Theme.Colors.textSecondary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .sheet(isPresented: $showErrorDetail) {
            errorDetailSheet(result: result)
        }
        .sheet(isPresented: $showWarningDetail) {
            warningDetailSheet(result: result)
        }
        .sheet(isPresented: $showConflictDetail) {
            conflictDetailSheet(result: result)
        }
    }
    
    // MARK: - 导入历史卡片
    
    private var importHistoryCard: some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 18,
            padding: 20
        ) {
            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                HStack {
                    Text("导入历史")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    Spacer()
                    
                    Button(action: {
                        showClearHistoryAlert = true
                    }) {
                        HStack(spacing: Theme.Layout.Spacing.tiny) {
                            Image(systemName: "trash")
                            Text("清除")
                        }
                        .font(Theme.Fonts.caption)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(Theme.Colors.textSecondary)
                }
                
                List(importHistory.prefix(10)) { history in
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                        Text(history.formattedTimestamp)
                            .font(Theme.Fonts.subheadline)
                            .foregroundColor(Theme.Colors.textPrimary)
                        
                        Text(history.filePath)
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .lineLimit(1)
                        
                        HStack(spacing: Theme.Layout.Spacing.medium) {
                            Label("\(history.successCount)", systemImage: "checkmark.circle.fill")
                                .font(Theme.Fonts.caption)
                                .foregroundColor(Theme.Colors.success)
                            
                            if history.failureCount > 0 {
                                Label("\(history.failureCount)", systemImage: "xmark.circle.fill")
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(Theme.Colors.error)
                            }
                        }
                    }
                    .padding(.vertical, Theme.Layout.Padding.small)
                }
                .listStyle(.plain)
                .frame(height: 200)
            }
        }
        .alert("清除导入历史", isPresented: $showClearHistoryAlert) {
            Button("取消", role: .cancel) { }
            Button("清除", role: .destructive) {
                clearImportHistory()
            }
        } message: {
            Text("确定要清除所有导入历史记录吗？此操作无法撤销。")
        }
    }
    
    // MARK: - 详情 Sheet
    
    @ViewBuilder
    private func errorDetailSheet(result: ImportResult) -> some View {
        NavigationStack {
            List(result.errors, id: \.localizedDescription) { error in
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    Text(error.localizedDescription)
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                .padding(.vertical, Theme.Layout.Padding.small)
            }
            .navigationTitle("错误详情")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        showErrorDetail = false
                    }
                }
            }
        }
        .frame(width: 600, height: 400)
    }
    
    @ViewBuilder
    private func warningDetailSheet(result: ImportResult) -> some View {
        NavigationStack {
            List(result.warnings, id: \.self) { warning in
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    Text(warning)
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                .padding(.vertical, Theme.Layout.Padding.small)
            }
            .navigationTitle("警告详情")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        showWarningDetail = false
                    }
                }
            }
        }
        .frame(width: 600, height: 400)
    }
    
    @ViewBuilder
    private func conflictDetailSheet(result: ImportResult) -> some View {
        NavigationStack {
            List(result.conflicts, id: \.word) { conflict in
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    Text(conflict.description)
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                .padding(.vertical, Theme.Layout.Padding.small)
            }
            .navigationTitle("冲突详情")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        showConflictDetail = false
                    }
                }
            }
        }
        .frame(width: 600, height: 400)
    }
    
    // MARK: - 方法实现
    
    /// 选择文件
    private func selectFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.json]
        panel.title = "选择 JSON 文件"
        panel.message = "请选择要导入的 JSON 数据文件"
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                selectedFileURL = url
                selectedFilePath = url.path
                importResult = nil
            }
        }
    }
    
    /// 开始导入
    private func startImport() {
        guard let filePath = selectedFilePath else {
            return
        }
        
        // 重置状态
        importStatus = .parsing
        importProgress = 0.0
        statusMessage = "开始解析 JSON 文件..."
        importResult = nil
        
        // 异步执行导入
        Task {
            await performImport(filePath: filePath)
        }
    }
    
    /// 执行导入
    @MainActor
    private func performImport(filePath: String) async {
        // 1. 解析 JSON
        importStatus = .parsing
        statusMessage = "解析 JSON 文件..."
        
        let parseResult = JSONImportService.shared.importFromFile(
            filePath: filePath,
            progressCallback: { progress, status in
                Task { @MainActor in
                    // 调整进度范围：0.0 - 0.3（解析阶段）
                    importProgress = progress * 0.3
                    statusMessage = status
                }
            }
        )
        
        switch parseResult {
        case .success(let words):
            // 2. 导入到数据库
            importStatus = .importing
            statusMessage = "开始导入到数据库..."
            
            let importResult = DatabaseImportService.shared.importWords(
                words: words,
                repository: repository,
                conflictResolution: conflictResolution,
                progressCallback: { progress, status in
                    Task { @MainActor in
                        // 调整进度范围：0.3 - 1.0（导入阶段）
                        importProgress = 0.3 + progress * 0.7
                        statusMessage = status
                    }
                }
            )
            
            // 3. 保存结果
            self.importResult = importResult
            importStatus = importResult.isSuccess ? .completed : .failed
            statusMessage = importResult.summary
            
            // 4. 保存历史记录
            saveImportHistory(filePath: filePath, result: importResult)
            loadImportHistory()
            
            // 5. 显示 Toast 通知
            if importResult.isSuccess {
                toastMessage = "导入成功！共导入 \(importResult.successCount) 个单词"
                toastType = .success
            } else {
                toastMessage = "导入完成，但有 \(importResult.failureCount) 个错误"
                toastType = .error
            }
            showToast = true
            
        case .failure(let error):
            // 解析失败
            importStatus = .failed
            statusMessage = "解析失败: \(error.localizedDescription)"
            importResult = ImportResult(
                totalWords: 0,
                successCount: 0,
                failureCount: 0,
                skippedCount: 0,
                updatedCount: 0,
                errors: [error],
                warnings: [],
                conflicts: []
            )
            
            // 显示错误 Toast
            toastMessage = "导入失败: \(error.localizedDescription)"
            toastType = .error
            showToast = true
        }
    }
    
    /// 保存导入历史
    private func saveImportHistory(filePath: String, result: ImportResult) {
        let history = ImportHistory(
            id: UUID(),
            timestamp: Date(),
            filePath: filePath,
            totalWords: result.totalWords,
            successCount: result.successCount,
            failureCount: result.failureCount,
            skippedCount: result.skippedCount,
            updatedCount: result.updatedCount
        )
        
        var histories = loadImportHistoryFromStorage()
        histories.insert(history, at: 0) // 插入到开头
        
        // 只保留最近 50 条记录
        if histories.count > 50 {
            histories = Array(histories.prefix(50))
        }
        
        saveImportHistoryToStorage(histories: histories)
    }
    
    /// 加载导入历史
    private func loadImportHistory() {
        importHistory = loadImportHistoryFromStorage()
    }
    
    /// 从存储加载导入历史
    private func loadImportHistoryFromStorage() -> [ImportHistory] {
        guard let data = UserDefaults.standard.data(forKey: "importHistory"),
              let histories = try? JSONDecoder().decode([ImportHistory].self, from: data) else {
            return []
        }
        return histories
    }
    
    /// 保存导入历史到存储
    private func saveImportHistoryToStorage(histories: [ImportHistory]) {
        if let data = try? JSONEncoder().encode(histories) {
            UserDefaults.standard.set(data, forKey: "importHistory")
        }
    }
    
    /// 清除导入历史
    private func clearImportHistory() {
        UserDefaults.standard.removeObject(forKey: "importHistory")
        importHistory = []
    }
}

/// 导入视图预览
#Preview {
    ImportView()
        .environmentObject(WordRepositoryImpl())
        .frame(width: 1000, height: 800)
        .background(
            LinearGradient(
                colors: [.blue.opacity(0.05), .purple.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
}



