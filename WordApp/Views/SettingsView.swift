//
//  SettingsView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  设置视图，使用 NavigationSplitView 实现现代化的偏好设置窗口风格
//

import SwiftUI
import AppKit

/// 设置分类枚举
enum SettingsCategory: String, CaseIterable, Identifiable {
    case general = "通用"
    case learning = "学习"
    case data = "数据"
    case appearance = "外观"
    case account = "账户"
    case about = "关于"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .general:
            return "gearshape.fill"
        case .learning:
            return "book.fill"
        case .data:
            return "externaldrive.fill"
        case .appearance:
            return "paintbrush.fill"
        case .account:
            return "person.fill"
        case .about:
            return "info.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .general:
            return .gray
        case .learning:
            return .blue
        case .data:
            return .indigo
        case .appearance:
            return .purple
        case .account:
            return .orange
        case .about:
            return .green
        }
    }
}

/// 设置视图（现代化设计）
/// 使用 NavigationSplitView 实现侧边栏 + 详情区布局
public struct SettingsView: View {
    /// 单词仓库
    @EnvironmentObject var repository: WordRepositoryImpl
    
    /// 选中的设置分类
    @State private var selectedCategory: SettingsCategory? = .general
    
    /// 学习设置状态
    @State private var dailyGoal: Int = 20
    @State private var notificationTime: Date = {
        var components = DateComponents()
        components.hour = 9
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date()
    }()
    @State private var soundEffectsEnabled: Bool = true
    
    /// 数据设置状态
    @State private var iCloudSyncEnabled: Bool = false
    @State private var showBackupAlert = false
    @State private var showClearCacheAlert = false
    
    /// 外观设置状态
    @State private var theme: ThemeMode = .system
    @State private var cardStyle: CardStyle = .glass
    
    /// 主题模式枚举
    enum ThemeMode: String, CaseIterable {
        case system = "跟随系统"
        case light = "浅色"
        case dark = "深色"
    }
    
    /// 卡片样式枚举
    enum CardStyle: String, CaseIterable {
        case glass = "玻璃态"
        case solid = "实心"
    }
    
    public init() {}
    
    public var body: some View {
        NavigationSplitView {
            // 侧边栏
            sidebarView
        } detail: {
            // 详情区
            detailView
        }
        .navigationSplitViewStyle(.balanced)
    }
    
    // MARK: - 侧边栏
    
    /// 侧边栏视图
    private var sidebarView: some View {
        List(selection: $selectedCategory) {
            ForEach(SettingsCategory.allCases) { category in
                NavigationLink(value: category) {
                    HStack(spacing: 12) {
                        // 图标（Apple 风格：白色符号在彩色圆角矩形背景上）
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        colors: [category.color, category.color.opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 32, height: 32)
                            
                            Image(systemName: category.icon)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Text(category.rawValue)
                            .font(.system(.body))
                    }
                }
                .tag(category)
            }
        }
        .navigationTitle("设置")
        .listStyle(.sidebar)
        .frame(minWidth: 200)
    }
    
    // MARK: - 详情区
    
    /// 详情区视图
    @ViewBuilder
    private var detailView: some View {
        if let category = selectedCategory {
            NavigationStack {
                ZStack {
                    // 背景渐变
                    backgroundGradient
                    
                    // 主内容
                    ScrollView {
                        VStack(spacing: 20) {
                            // 内容容器（限制最大宽度）
                            VStack(spacing: 20) {
                                switch category {
                                case .general:
                                    generalSettingsView
                                case .learning:
                                    learningSettingsView
                                case .data:
                                    dataSettingsView
                                case .appearance:
                                    appearanceSettingsView
                                case .account:
                                    accountSettingsView
                                case .about:
                                    aboutSettingsView
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 32)
                            .frame(maxWidth: 600) // 限制最大宽度
                        }
                    }
                }
                .navigationTitle(category.rawValue)
            }
        } else {
            // 默认显示通用设置
            NavigationStack {
                ZStack {
                    backgroundGradient
                    ScrollView {
                        VStack(spacing: 20) {
                            VStack(spacing: 20) {
                                generalSettingsView
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 32)
                            .frame(maxWidth: 600)
                        }
                    }
                }
                .navigationTitle("通用")
            }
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
    
    // MARK: - 设置内容视图
    
    /// 通用设置视图
    private var generalSettingsView: some View {
        VStack(spacing: 20) {
            SettingsGroup(title: "应用设置") {
                SettingsRow(
                    icon: "app.badge.fill",
                    title: "应用版本",
                    subtitle: "v1.0.0"
                )
                
                Divider()
                    .padding(.vertical, 4)
                
                SettingsRow(
                    icon: "bell.fill",
                    title: "通知权限",
                    subtitle: "管理通知设置"
                ) {
                    Button("打开系统设置") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.notifications") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .buttonStyle(.bordered)
                }
            }
            
            SettingsGroup(title: "快捷操作") {
                SettingsRow(
                    icon: "arrow.clockwise",
                    title: "刷新数据",
                    subtitle: "重新加载所有数据"
                ) {
                    Button("刷新") {
                        // TODO: 实现刷新逻辑
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
    
    /// 学习设置视图
    private var learningSettingsView: some View {
        VStack(spacing: 20) {
            SettingsGroup(title: "学习目标") {
                SettingsRow(
                    icon: "target",
                    title: "每日目标",
                    subtitle: "每天学习的单词数量"
                ) {
                    Stepper(value: $dailyGoal, in: 10...100, step: 5) {
                        Text("\(dailyGoal) 个")
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.primary)
                    }
                }
            }
            
            SettingsGroup(title: "提醒设置") {
                SettingsRow(
                    icon: "clock.fill",
                    title: "提醒时间",
                    subtitle: "每日学习提醒时间"
                ) {
                    DatePicker("", selection: $notificationTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                }
                
                Divider()
                    .padding(.vertical, 4)
                
                SettingsRow(
                    icon: "speaker.wave.2.fill",
                    title: "音效",
                    subtitle: "学习时的音效反馈"
                ) {
                    Toggle("", isOn: $soundEffectsEnabled)
                        .labelsHidden()
                }
            }
            
            SettingsGroup(title: "学习计划") {
                NavigationLink(destination: LearningPlanView().environmentObject(repository)) {
                    SettingsRow(
                        icon: "calendar.badge.clock",
                        title: "学习计划配置",
                        subtitle: "管理学习计划和复习策略"
                    ) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    /// 数据设置视图
    private var dataSettingsView: some View {
        VStack(spacing: 20) {
            SettingsGroup(title: "数据同步") {
                SettingsRow(
                    icon: "icloud.fill",
                    title: "iCloud 同步",
                    subtitle: "将数据同步到 iCloud"
                ) {
                    Toggle("", isOn: $iCloudSyncEnabled)
                        .labelsHidden()
                }
            }
            
            SettingsGroup(title: "数据管理") {
                NavigationLink(destination: DataManagementView().environmentObject(repository)) {
                    SettingsRow(
                        icon: "externaldrive.fill",
                        title: "数据管理",
                        subtitle: "导入、导出和管理数据"
                    ) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(.plain)
                
                Divider()
                    .padding(.vertical, 4)
                
                SettingsRow(
                    icon: "arrow.down.circle.fill",
                    title: "备份数据",
                    subtitle: "创建数据备份"
                ) {
                    Button("备份") {
                        showBackupAlert = true
                    }
                    .buttonStyle(.bordered)
                }
                
                Divider()
                    .padding(.vertical, 4)
                
                SettingsRow(
                    icon: "trash.fill",
                    title: "清除缓存",
                    subtitle: "清除应用缓存数据"
                ) {
                    Button("清除") {
                        showClearCacheAlert = true
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.red)
                }
            }
            
            SettingsGroup(title: "熟练掌握词库") {
                NavigationLink(destination: MasteredWordManagementView().environmentObject(repository)) {
                    SettingsRow(
                        icon: "checkmark.circle.fill",
                        title: "熟练掌握词库管理",
                        subtitle: "查看和管理已熟练掌握的单词"
                    ) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .alert("备份数据", isPresented: $showBackupAlert) {
            Button("取消", role: .cancel) {}
            Button("备份") {
                // TODO: 实现备份逻辑
            }
        } message: {
            Text("将创建当前数据的备份文件")
        }
        .alert("清除缓存", isPresented: $showClearCacheAlert) {
            Button("取消", role: .cancel) {}
            Button("清除", role: .destructive) {
                // TODO: 实现清除缓存逻辑
            }
        } message: {
            Text("此操作将清除所有缓存数据，无法撤销")
        }
    }
    
    /// 外观设置视图
    private var appearanceSettingsView: some View {
        VStack(spacing: 20) {
            SettingsGroup(title: "主题设置") {
                SettingsRow(
                    icon: "paintbrush.fill",
                    title: "主题模式",
                    subtitle: "选择应用主题"
                ) {
                    Picker("", selection: $theme) {
                        ForEach(ThemeMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 120)
                }
            }
            
            SettingsGroup(title: "卡片样式") {
                SettingsRow(
                    icon: "square.fill",
                    title: "卡片样式",
                    subtitle: "选择卡片显示样式"
                ) {
                    Picker("", selection: $cardStyle) {
                        ForEach(CardStyle.allCases, id: \.self) { style in
                            Text(style.rawValue).tag(style)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 120)
                }
            }
        }
    }
    
    /// 账户设置视图
    private var accountSettingsView: some View {
        VStack(spacing: 20) {
            SettingsGroup(title: "用户信息") {
                SettingsRow(
                    icon: "person.fill",
                    title: "用户资料",
                    subtitle: "查看和编辑个人信息"
                ) {
                    NavigationLink(destination: MyView()) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
    
    /// 关于设置视图
    private var aboutSettingsView: some View {
        VStack(spacing: 20) {
            SettingsGroup(title: "应用信息") {
                SettingsRow(
                    icon: "app.fill",
                    title: "应用名称",
                    subtitle: "MBA 背单词"
                )
                
                Divider()
                    .padding(.vertical, 4)
                
                SettingsRow(
                    icon: "number",
                    title: "版本",
                    subtitle: "v1.0.0"
                )
                
                Divider()
                    .padding(.vertical, 4)
                
                SettingsRow(
                    icon: "calendar",
                    title: "发布日期",
                    subtitle: "2024-12-23"
                )
            }
            
            SettingsGroup(title: "帮助与支持") {
                NavigationLink(destination: HelpView()) {
                    SettingsRow(
                        icon: "questionmark.circle.fill",
                        title: "使用帮助",
                        subtitle: "查看使用说明和常见问题"
                    ) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - SettingsGroup 组件

/// 设置分组容器
/// 使用 GlassCardView 包装设置项
struct SettingsGroup<Content: View>: View {
    /// 分组标题
    let title: String
    
    /// 分组内容
    let content: Content
    
    /// 初始化
    /// - Parameters:
    ///   - title: 分组标题
    ///   - content: 分组内容视图构建器
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 18, padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                // 标题
                Text(title)
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                // 内容
                content
            }
        }
        .hoverEffect(scale: 1.01, shadowRadius: 8)
    }
}

// MARK: - SettingsRow 组件

/// 设置行组件
/// 可复用的设置项行，支持图标、标题、副标题和控制元素
struct SettingsRow<Content: View>: View {
    /// 图标名称（可选）
    let icon: String?
    
    /// 标题
    let title: String
    
    /// 副标题（可选）
    let subtitle: String?
    
    /// 右侧控制元素（可选）
    let control: Content?
    
    /// 初始化（带控制元素）
    /// - Parameters:
    ///   - icon: 图标名称（可选）
    ///   - title: 标题
    ///   - subtitle: 副标题（可选）
    ///   - control: 右侧控制元素视图构建器（可选）
    init(
        icon: String? = nil,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder control: () -> Content
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.control = control()
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // 左侧：图标（如果有）
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
                    .frame(width: 24, height: 24)
            }
            
            // 中间：标题和副标题
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.body))
                    .foregroundColor(.primary)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(.subheadline))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // 右侧：控制元素（如果有）
            if let control = control {
                control
            }
        }
        .padding(.vertical, 4)
    }
}

/// SettingsRow 扩展：无控制元素版本
extension SettingsRow where Content == EmptyView {
    /// 初始化（无控制元素）
    /// - Parameters:
    ///   - icon: 图标名称（可选）
    ///   - title: 标题
    ///   - subtitle: 副标题（可选）
    init(
        icon: String? = nil,
        title: String,
        subtitle: String? = nil
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.control = nil
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
        .environmentObject(WordRepositoryImpl())
        .frame(width: 900, height: 700)
        .background(
            LinearGradient(
                colors: [.blue.opacity(0.05), .purple.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
}

