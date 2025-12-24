//
//  LinearProgressView.swift
//  WordApp
//
//  Created on 2024-01-15.
//  自定义线性进度条组件，用于替代系统的 ProgressView 以避免 macOS 上的约束问题
//

import SwiftUI

/// 自定义线性进度条视图
/// 用于替代系统的 ProgressView，避免 macOS 上的布局约束问题
public struct LinearProgressView: View {
    /// 当前进度值（0.0 - 1.0）
    let value: Double
    
    /// 总进度值（默认 1.0）
    let total: Double
    
    /// 进度条高度
    let height: CGFloat
    
    /// 进度条颜色
    let progressColor: Color
    
    /// 背景颜色
    let backgroundColor: Color
    
    /// 初始化
    /// - Parameters:
    ///   - value: 当前进度值（0.0 - 1.0）
    ///   - total: 总进度值（默认 1.0）
    ///   - height: 进度条高度（默认 4.0）
    ///   - progressColor: 进度条颜色（默认系统蓝色）
    ///   - backgroundColor: 背景颜色（默认浅灰色）
    public init(
        value: Double,
        total: Double = 1.0,
        height: CGFloat = 4.0,
        progressColor: Color = .blue,
        backgroundColor: Color = Color(NSColor.controlBackgroundColor).opacity(0.3)
    ) {
        self.value = max(0, min(value, total))
        self.total = total
        self.height = height
        self.progressColor = progressColor
        self.backgroundColor = backgroundColor
    }
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // 背景
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(backgroundColor)
                    .frame(height: height)
                
                // 进度条
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(progressColor)
                    .frame(
                        width: geometry.size.width * CGFloat(value / total),
                        height: height
                    )
                    .animation(.linear(duration: 0.2), value: value)
            }
        }
        .frame(height: height)
    }
}

/// 线性进度条预览
#Preview {
    VStack(spacing: 20) {
        Text("自定义线性进度条")
            .font(.headline)
        
        VStack(alignment: .leading, spacing: 8) {
            Text("进度: 0%")
            LinearProgressView(value: 0.0)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("进度: 25%")
            LinearProgressView(value: 0.25)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("进度: 50%")
            LinearProgressView(value: 0.5)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("进度: 75%")
            LinearProgressView(value: 0.75)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("进度: 100%")
            LinearProgressView(value: 1.0)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("自定义颜色")
            LinearProgressView(
                value: 0.6,
                progressColor: .green,
                backgroundColor: .gray.opacity(0.2)
            )
        }
    }
    .padding()
    .frame(width: 400)
}

