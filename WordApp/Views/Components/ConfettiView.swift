//
//  ConfettiView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  彩色纸屑效果组件，使用 SwiftUI Canvas 实现轻量级粒子系统
//

import SwiftUI

/// 纸屑粒子数据模型
private struct ConfettiParticle {
    var position: CGPoint
    var velocity: CGVector
    var color: Color
    var size: CGFloat
    var rotation: Double
    var rotationSpeed: Double
    var opacity: Double
    var life: Double // 0.0 到 1.0，表示生命周期
}

/// 彩色纸屑效果视图
/// 使用 SwiftUI Canvas 实现轻量级粒子系统
public struct ConfettiView: View {
    /// 是否显示纸屑效果
    @Binding var isActive: Bool
    
    /// 纸屑颜色列表（默认使用主题颜色）
    let colors: [Color]
    
    /// 粒子数量
    let particleCount: Int
    
    /// 动画时长（秒）
    let duration: Double
    
    /// 粒子数组
    @State private var particles: [ConfettiParticle] = []
    
    /// 动画时间
    @State private var animationTime: Double = 0
    
    /// 初始化
    /// - Parameters:
    ///   - isActive: 是否显示纸屑效果（双向绑定）
    ///   - colors: 纸屑颜色列表（默认使用主题颜色：blue, purple, green）
    ///   - particleCount: 粒子数量（默认 50）
    ///   - duration: 动画时长（秒，默认 2.0）
    public init(
        isActive: Binding<Bool>,
        colors: [Color] = [
            Theme.Colors.primary,
            Color.purple,
            Theme.Colors.success
        ],
        particleCount: Int = 50,
        duration: Double = 2.0
    ) {
        self._isActive = isActive
        self.colors = colors
        self.particleCount = particleCount
        self.duration = duration
    }
    
    public var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                guard isActive else { return }
                
                // 绘制每个粒子
                for particle in particles {
                    // 根据生命周期调整透明度
                    let alpha = particle.opacity * (1.0 - particle.life)
                    
                    // 创建变换矩阵（旋转 + 平移）
                    let rotation = particle.rotation
                    let cosR = cos(rotation)
                    let sinR = sin(rotation)
                    
                    // 创建圆角矩形路径（在原点）
                    let halfSize = particle.size / 2
                    let cornerRadius = particle.size * 0.2
                    let rect = CGRect(
                        x: -halfSize,
                        y: -halfSize,
                        width: particle.size,
                        height: particle.size
                    )
                    
                    // 创建路径并应用变换
                    var path = Path(roundedRect: rect, cornerRadius: cornerRadius)
                    
                    // 应用旋转和平移变换
                    let transform = CGAffineTransform(translationX: particle.position.x, y: particle.position.y)
                        .rotated(by: rotation)
                    
                    path = path.applying(transform)
                    
                    // 绘制粒子
                    context.fill(path, with: .color(particle.color.opacity(alpha)))
                }
            }
            .onChange(of: isActive) { newValue in
                if newValue {
                    startAnimation(in: geometry.size)
                } else {
                    resetAnimation()
                }
            }
            .onAppear {
                if isActive {
                    startAnimation(in: geometry.size)
                }
            }
        }
    }
    
    /// 开始动画
    private func startAnimation(in size: CGSize) {
        // 重置粒子数组
        particles = []
        
        // 创建新粒子
        for _ in 0..<particleCount {
            particles.append(createParticle(in: size))
        }
        
        // 开始动画循环
        animationTime = 0
        animate(in: size)
    }
    
    /// 重置动画
    private func resetAnimation() {
        particles = []
        animationTime = 0
    }
    
    /// 创建单个粒子
    private func createParticle(in size: CGSize) -> ConfettiParticle {
        // 从屏幕中央发射
        let startX = size.width / 2
        let startY = size.height / 2
        
        // 随机速度（向上和向外）
        let angle = Double.random(in: 0...(2 * .pi))
        let speed = Double.random(in: 100...300)
        let velocityX = cos(angle) * speed
        let velocityY = sin(angle) * speed - 200 // 向上偏移
        
        return ConfettiParticle(
            position: CGPoint(x: startX, y: startY),
            velocity: CGVector(dx: velocityX, dy: velocityY),
            color: colors.randomElement() ?? Theme.Colors.primary,
            size: CGFloat.random(in: 6...12),
            rotation: Double.random(in: 0...(2 * .pi)),
            rotationSpeed: Double.random(in: -180...180),
            opacity: Double.random(in: 0.6...1.0),
            life: 0.0
        )
    }
    
    /// 动画循环
    private func animate(in size: CGSize) {
        guard isActive else { return }
        
        let frameDuration = 1.0 / 60.0 // 60 FPS
        animationTime += frameDuration
        
        // 更新每个粒子
        for index in particles.indices {
            var particle = particles[index]
            
            // 更新位置（考虑重力）
            let gravity: Double = 500
            particle.velocity.dy += gravity * frameDuration
            particle.position.x += particle.velocity.dx * frameDuration
            particle.position.y += particle.velocity.dy * frameDuration
            
            // 更新旋转
            particle.rotation += particle.rotationSpeed * frameDuration
            
            // 更新生命周期
            particle.life = animationTime / duration
            
            particles[index] = particle
        }
        
        // 移除过期的粒子
        particles.removeAll { $0.life >= 1.0 }
        
        // 如果还有粒子，继续动画
        if !particles.isEmpty && animationTime < duration {
            DispatchQueue.main.asyncAfter(deadline: .now() + frameDuration) {
                animate(in: size)
            }
        } else {
            // 动画结束
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isActive = false
            }
        }
    }
}

/// 彩色纸屑效果预览
#Preview {
    struct PreviewWrapper: View {
        @State private var showConfetti = false
        
        var body: some View {
            ZStack {
                // 背景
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
                
                VStack(spacing: 20) {
                    Button("触发纸屑效果") {
                        showConfetti = true
                    }
                    .buttonStyle(ModernButtonStyle())
                    
                    GlassCardView {
                        VStack(spacing: 16) {
                            Image(systemName: "trophy.fill")
                                .font(.system(size: 48))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("恭喜完成！")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        .padding(40)
                    }
                }
                
                // 纸屑效果（在背景层）
                ConfettiView(isActive: $showConfetti)
            }
            .frame(width: 800, height: 600)
        }
    }
    
    return PreviewWrapper()
}

