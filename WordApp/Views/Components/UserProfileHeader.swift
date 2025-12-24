//
//  UserProfileHeader.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  用户资料头部组件，展示用户头像和基本信息
//

import SwiftUI

/// 用户资料头部组件
/// 展示用户头像、用户名和编辑按钮
public struct UserProfileHeader: View {
    /// 用户资料
    let userProfile: UserProfile?
    
    /// 编辑按钮点击回调
    let onEditTap: () -> Void
    
    /// 初始化
    /// - Parameters:
    ///   - userProfile: 用户资料（可选）
    ///   - onEditTap: 编辑按钮点击回调
    public init(
        userProfile: UserProfile?,
        onEditTap: @escaping () -> Void
    ) {
        self.userProfile = userProfile
        self.onEditTap = onEditTap
    }
    
    public var body: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 20, padding: 24) {
            HStack(spacing: 20) {
                // 头像
                avatarView
                
                // 用户信息
                VStack(alignment: .leading, spacing: 8) {
                    Text(userProfile?.username ?? "用户")
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    if let email = userProfile?.email, !email.isEmpty {
                        Text(email)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // 编辑按钮
                Button(action: onEditTap) {
                    Label("修改信息", systemImage: "pencil.circle.fill")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
            }
        }
    }
    
    /// 头像视图
    private var avatarView: some View {
        Group {
            if let avatarPath = userProfile?.avatar,
               let image = NSImage(contentsOfFile: avatarPath) {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
        .frame(width: 80, height: 80)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
        )
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

/// 用户资料头部预览
#Preview {
    UserProfileHeader(
        userProfile: UserProfile(
            username: "测试用户",
            email: "test@example.com"
        ),
        onEditTap: {
            print("编辑按钮被点击")
        }
    )
    .padding()
    .frame(width: 600, height: 200)
    .background(
        LinearGradient(
            colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
}

