//
//  ReminderSettingsView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  提醒设置界面，支持设置提醒时间、提醒日期和本地通知
//

import SwiftUI
import UserNotifications

/// 提醒设置视图
public struct ReminderSettingsView: View {
    /// 提醒服务
    @StateObject private var reminderService = ReminderService()
    
    /// 提醒设置
    @State private var settings: ReminderSettings?
    
    /// 是否启用提醒
    @State private var enabled: Bool = false
    
    /// 提醒时间
    @State private var reminderTime: Date = {
        var components = DateComponents()
        components.hour = 9
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date()
    }()
    
    /// 提醒日期（周一到周日，1-7）
    @State private var reminderDays: Set<Int> = [1,2,3,4,5,6,7]
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 保存成功提示
    @State private var showSuccessAlert = false
    
    /// 通知权限状态
    @State private var notificationAuthorizationStatus: UNAuthorizationStatus = .notDetermined
    
    /// 关闭回调
    let onDismiss: () -> Void
    
    /// 星期名称映射
    private let dayNames: [Int: String] = [
        1: "周日",
        2: "周一",
        3: "周二",
        4: "周三",
        5: "周四",
        6: "周五",
        7: "周六"
    ]
    
    public var body: some View {
        NavigationStack {
            Form {
                // 提醒开关
                Section {
                    Toggle("启用提醒", isOn: $enabled)
                        .onChange(of: enabled) { newValue in
                            if newValue {
                                checkNotificationPermission()
                            }
                        }
                } header: {
                    Text("提醒设置")
                } footer: {
                    if notificationAuthorizationStatus == .denied {
                        Text("通知权限被拒绝，请在系统设置中开启通知权限")
                            .foregroundColor(Theme.Colors.error)
                    }
                }
                
                if enabled {
                    // 时间选择器
                    Section {
                        DatePicker("提醒时间", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    } header: {
                        Text("提醒时间")
                    }
                    
                    // 日期选择器
                    Section {
                        ForEach([1,2,3,4,5,6,7], id: \.self) { day in
                            Toggle(
                                dayNames[day] ?? "未知",
                                isOn: Binding(
                                    get: { reminderDays.contains(day) },
                                    set: { isOn in
                                        if isOn {
                                            reminderDays.insert(day)
                                        } else {
                                            reminderDays.remove(day)
                                        }
                                    }
                                )
                            )
                        }
                    } header: {
                        Text("提醒日期")
                    }
                }
            }
            .navigationTitle("提醒设置")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        onDismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveSettings()
                    }
                    .disabled(isLoading)
                }
            }
            .onAppear {
                loadSettings()
                checkNotificationPermission()
            }
            .alert("保存成功", isPresented: $showSuccessAlert) {
                Button("确定") {
                    onDismiss()
                }
            }
        }
        .frame(width: 500, height: 400)
    }
    
    /// 加载提醒设置
    private func loadSettings() {
        isLoading = true
        
        Task {
            do {
                let loadedSettings = try await reminderService.getReminderSettings()
                await MainActor.run {
                    if let loadedSettings = loadedSettings {
                        self.settings = loadedSettings
                        self.enabled = loadedSettings.enabled
                        self.reminderDays = Set(loadedSettings.reminderDays)
                        
                        // 解析提醒时间
                        let timeComponents = loadedSettings.reminderTime.split(separator: ":")
                        if timeComponents.count == 2,
                           let hour = Int(timeComponents[0]),
                           let minute = Int(timeComponents[1]) {
                            var components = DateComponents()
                            components.hour = hour
                            components.minute = minute
                            if let date = Calendar.current.date(from: components) {
                                self.reminderTime = date
                            }
                        }
                    } else {
                        // 创建默认设置
                        self.settings = ReminderSettings()
                        self.enabled = false
                        self.reminderDays = [1,2,3,4,5,6,7]
                    }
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
    
    /// 检查通知权限
    private func checkNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.notificationAuthorizationStatus = settings.authorizationStatus
            }
        }
    }
    
    /// 保存提醒设置
    private func saveSettings() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // 格式化提醒时间
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                let timeString = formatter.string(from: reminderTime)
                
                // 创建或更新设置
                var updatedSettings: ReminderSettings
                if let existing = settings {
                    updatedSettings = ReminderSettings(
                        id: existing.id,
                        enabled: enabled,
                        reminderTime: timeString,
                        reminderDays: Array(reminderDays),
                        userId: existing.userId,
                        createdAt: existing.createdAt,
                        updatedAt: nil
                    )
                } else {
                    updatedSettings = ReminderSettings(
                        enabled: enabled,
                        reminderTime: timeString,
                        reminderDays: Array(reminderDays)
                    )
                }
                
                // 保存设置
                try await reminderService.updateReminderSettings(updatedSettings)
                
                // 安排通知
                try await reminderService.scheduleReminder()
                
                await MainActor.run {
                    self.settings = updatedSettings
                    self.isLoading = false
                    self.showSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "保存失败: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}

/// 提醒设置视图预览
#Preview {
    ReminderSettingsView(onDismiss: {})
}

