//
//  UserProfileEditView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  用户信息编辑界面，支持头像、用户名、邮箱编辑
//

import SwiftUI
import AppKit

/// 用户信息编辑视图
public struct UserProfileEditView: View {
    /// 用户信息服务
    @StateObject private var profileService = UserProfileService()
    
    /// 当前用户信息
    @State private var userProfile: UserProfile?
    
    /// 用户名
    @State private var username: String = ""
    
    /// 邮箱
    @State private var email: String = ""
    
    /// 头像路径
    @State private var avatarPath: String? = nil
    
    /// 加载状态
    @State private var isLoading = false
    
    /// 错误信息
    @State private var errorMessage: String? = nil
    
    /// 保存成功提示
    @State private var showSuccessAlert = false
    
    /// 关闭回调
    let onDismiss: () -> Void
    
    public var body: some View {
        NavigationStack {
            Form {
                // 头像区域
                Section {
                    VStack(spacing: Theme.Layout.Spacing.medium) {
                        // 头像显示
                        if let avatarPath = avatarPath, let image = NSImage(contentsOfFile: avatarPath) {
                            Image(nsImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Theme.Colors.border, lineWidth: 2))
                        } else {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 100, height: 100)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        
                        Button(action: {
                            selectAvatar()
                        }) {
                            Label("选择头像", systemImage: "photo")
                        }
                        .buttonStyle(.bordered)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(Theme.Layout.Spacing.medium)
                } header: {
                    Text("头像")
                }
                
                // 用户信息
                Section("用户信息") {
                    TextField("用户名", text: $username)
                    
                    TextField("邮箱（可选）", text: $email)
                        #if os(iOS)
                        .textContentType(.emailAddress)
                        #endif
                }
            }
            .navigationTitle("编辑用户信息")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        onDismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveProfile()
                    }
                    .disabled(username.isEmpty || isLoading)
                }
            }
            .onAppear {
                loadProfile()
            }
            .alert("保存成功", isPresented: $showSuccessAlert) {
                Button("确定") {
                    onDismiss()
                }
            }
        }
        .frame(width: 500, height: 400)
    }
    
    /// 加载用户信息
    private func loadProfile() {
        isLoading = true
        
        Task {
            do {
                let profile = try await profileService.getCurrentUserProfile()
                await MainActor.run {
                    if let profile = profile {
                        self.userProfile = profile
                        self.username = profile.username
                        self.email = profile.email ?? ""
                        self.avatarPath = profile.avatar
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
    
    /// 选择头像
    private func selectAvatar() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                avatarPath = url.path
            }
        }
    }
    
    /// 保存用户信息
    private func saveProfile() {
        guard !username.isEmpty else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                var profile: UserProfile
                
                if let existingProfile = userProfile {
                    // 更新现有用户信息
                    profile = UserProfile(
                        id: existingProfile.id,
                        username: username,
                        avatar: avatarPath,
                        email: email.isEmpty ? nil : email,
                        createdAt: existingProfile.createdAt,
                        updatedAt: nil
                    )
                    try await profileService.updateUserProfile(profile)
                } else {
                    // 创建新用户信息
                    profile = try await profileService.createUserProfile(
                        username: username,
                        avatar: avatarPath,
                        email: email.isEmpty ? nil : email
                    )
                }
                
                await MainActor.run {
                    self.userProfile = profile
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

/// 用户信息编辑视图预览
#Preview {
    UserProfileEditView(onDismiss: {})
}

