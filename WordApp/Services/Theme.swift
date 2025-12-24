//
//  Theme.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  主题和样式管理系统，支持深色模式
//

import SwiftUI

/// 主题管理器
/// 提供统一的颜色、字体和布局常量，支持深色模式适配
public struct Theme {
    /// 颜色定义
    public struct Colors {
        /// 主色（品牌色）
        public static var primary: Color {
            Color(light: .blue, dark: .blue)
        }
        
        /// 次色（辅助色）
        public static var secondary: Color {
            Color(light: .gray, dark: .gray)
        }
        
        /// 背景色
        public static var background: Color {
            Color(NSColor.controlBackgroundColor)
        }
        
        /// 次要背景色
        public static var secondaryBackground: Color {
            Color(NSColor.textBackgroundColor)
        }
        
        /// 文本主色
        public static var textPrimary: Color {
            Color(NSColor.labelColor)
        }
        
        /// 文本次色
        public static var textSecondary: Color {
            Color(NSColor.secondaryLabelColor)
        }
        
        /// 成功色（绿色）
        public static var success: Color {
            Color(light: .green, dark: .green)
        }
        
        /// 警告色（黄色）
        public static var warning: Color {
            Color(light: .yellow, dark: .yellow)
        }
        
        /// 错误色（红色）
        public static var error: Color {
            Color(light: .red, dark: .red)
        }
        
        /// 信息色（蓝色）
        public static var info: Color {
            Color(light: .blue, dark: .blue)
        }
        
        /// 边框色
        public static var border: Color {
            Color(NSColor.separatorColor)
        }
        
        /// 阴影色
        public static var shadow: Color {
            Color(light: .black.opacity(0.1), dark: .black.opacity(0.3))
        }
    }
    
    /// 字体定义
    public struct Fonts {
        /// 大标题
        public static var largeTitle: Font {
            .system(.largeTitle, design: .default)
        }
        
        /// 标题
        public static var title: Font {
            .system(.title, design: .default)
        }
        
        /// 标题 2
        public static var title2: Font {
            .system(.title2, design: .default)
        }
        
        /// 标题 3
        public static var title3: Font {
            .system(.title3, design: .default)
        }
        
        /// 标题（粗体）
        public static var headline: Font {
            .system(.headline, design: .default)
        }
        
        /// 正文
        public static var body: Font {
            .system(.body, design: .default)
        }
        
        /// 小字
        public static var caption: Font {
            .system(.caption, design: .default)
        }
        
        /// 小字 2
        public static var caption2: Font {
            .system(.caption2, design: .default)
        }
        
        /// 副标题
        public static var subheadline: Font {
            .system(.subheadline, design: .default)
        }
        
        /// 等宽字体（用于代码）
        public static func monospaced(_ size: CGFloat) -> Font {
            .system(size: size, design: .monospaced)
        }
    }
    
    /// 布局常量
    public struct Layout {
        /// 间距
        public struct Spacing {
            /// 极小间距
            public static let tiny: CGFloat = 4
            /// 小间距
            public static let small: CGFloat = 8
            /// 中等间距
            public static let medium: CGFloat = 16
            /// 大间距
            public static let large: CGFloat = 24
            /// 极大间距
            public static let extraLarge: CGFloat = 32
        }
        
        /// 圆角
        public struct CornerRadius {
            /// 小圆角
            public static let small: CGFloat = 4
            /// 中等圆角
            public static let medium: CGFloat = 8
            /// 大圆角
            public static let large: CGFloat = 12
            /// 极大圆角
            public static let extraLarge: CGFloat = 20
        }
        
        /// 阴影
        public struct Shadow {
            /// 小阴影
            public static let small: CGFloat = 2
            /// 中等阴影
            public static let medium: CGFloat = 4
            /// 大阴影
            public static let large: CGFloat = 8
        }
        
        /// 内边距
        public struct Padding {
            /// 小内边距
            public static let small: CGFloat = 8
            /// 中等内边距
            public static let medium: CGFloat = 16
            /// 大内边距
            public static let large: CGFloat = 24
        }
    }
    
    /// 按钮样式
    public struct ButtonStyle {
        /// 主要按钮样式
        public static var primary: PrimaryButtonStyle {
            PrimaryButtonStyle()
        }
        
        /// 次要按钮样式
        public static var secondary: SecondaryButtonStyle {
            SecondaryButtonStyle()
        }
        
        /// 危险按钮样式
        public static var destructive: DestructiveButtonStyle {
            DestructiveButtonStyle()
        }
    }
}

/// 颜色扩展：支持浅色/深色模式
extension Color {
    /// 根据颜色方案创建颜色
    /// - Parameters:
    ///   - light: 浅色模式颜色
    ///   - dark: 深色模式颜色
    init(light: Color, dark: Color) {
        #if os(macOS)
        // 在 macOS 上，使用 NSColor 的动态颜色
        let lightNSColor = NSColor(light)
        let darkNSColor = NSColor(dark)
        self.init(NSColor(name: nil) { appearance in
            switch appearance.name {
            case .darkAqua, .vibrantDark, .accessibilityHighContrastDarkAqua, .accessibilityHighContrastVibrantDark:
                return darkNSColor
            default:
                return lightNSColor
            }
        })
        #else
        // 在 iOS 上使用 UIColor
        let lightUIColor = UIColor(light)
        let darkUIColor = UIColor(dark)
        self.init(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? darkUIColor : lightUIColor
        })
        #endif
    }
}

/// 主要按钮样式
public struct PrimaryButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(Theme.Colors.primary)
            .foregroundColor(.white)
            .cornerRadius(Theme.Layout.CornerRadius.medium)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// 次要按钮样式
public struct SecondaryButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(Theme.Colors.secondaryBackground)
            .foregroundColor(Theme.Colors.textPrimary)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                    .stroke(Theme.Colors.border, lineWidth: 1)
            )
            .cornerRadius(Theme.Layout.CornerRadius.medium)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// 危险按钮样式
public struct DestructiveButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
            .background(Theme.Colors.error)
            .foregroundColor(.white)
            .cornerRadius(Theme.Layout.CornerRadius.medium)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// 主题预览
#Preview {
    VStack(spacing: Theme.Layout.Spacing.large) {
        // 颜色示例
        HStack(spacing: Theme.Layout.Spacing.medium) {
            Circle()
                .fill(Theme.Colors.primary)
                .frame(width: 50, height: 50)
            Circle()
                .fill(Theme.Colors.success)
                .frame(width: 50, height: 50)
            Circle()
                .fill(Theme.Colors.warning)
                .frame(width: 50, height: 50)
            Circle()
                .fill(Theme.Colors.error)
                .frame(width: 50, height: 50)
        }
        
        // 按钮样式示例
        VStack(spacing: Theme.Layout.Spacing.medium) {
            Button("主要按钮") {}
                .buttonStyle(Theme.ButtonStyle.primary)
            
            Button("次要按钮") {}
                .buttonStyle(Theme.ButtonStyle.secondary)
            
            Button("危险按钮") {}
                .buttonStyle(Theme.ButtonStyle.destructive)
        }
        
        // 字体示例
        VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
            Text("大标题")
                .font(Theme.Fonts.largeTitle)
            Text("标题")
                .font(Theme.Fonts.title)
            Text("正文")
                .font(Theme.Fonts.body)
            Text("小字")
                .font(Theme.Fonts.caption)
        }
    }
    .padding()
    .frame(width: 400, height: 500)
}

