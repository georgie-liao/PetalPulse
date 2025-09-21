import SwiftUI

struct AnimationHelpers {
    static let springBouncy = Animation.spring(response: 0.6, dampingFraction: 0.7, blendDuration: 0.1)
    static let springSmooth = Animation.spring(response: 0.4, dampingFraction: 0.8, blendDuration: 0.1)
    static let springSubtle = Animation.spring(response: 0.3, dampingFraction: 0.9, blendDuration: 0.1)
    static let easeInOutSmooth = Animation.easeInOut(duration: 0.4)
    static let petalFlip = Animation.spring(response: 0.8, dampingFraction: 0.6, blendDuration: 0.2)
}

struct FlipEffect: ViewModifier {
    let isFlipped: Bool
    let axis: (x: CGFloat, y: CGFloat, z: CGFloat)
    
    func body(content: Content) -> some View {
        content
            .rotation3DEffect(
                .degrees(isFlipped ? 180 : 0),
                axis: axis
            )
            .opacity(isFlipped ? 0 : 1)
    }
}

struct PetalCardFlip: ViewModifier {
    @State private var isFlipping = false
    let trigger: Bool
    
    func body(content: Content) -> some View {
        content
            .rotation3DEffect(
                .degrees(isFlipping ? 180 : 0),
                axis: (x: 0, y: 1, z: 0)
            )
            .opacity(isFlipping ? 0.3 : 1.0)
            .scaleEffect(isFlipping ? 0.95 : 1.0)
            .onChange(of: trigger) { _, _ in
                performFlip()
            }
    }
    
    private func performFlip() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            isFlipping = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                isFlipping = false
            }
        }
    }
}

struct ShimmerEffect: ViewModifier {
    @State private var animationOffset: CGFloat = -1
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.clear,
                                Color.white.opacity(0.3),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .offset(x: animationOffset * UIScreen.main.bounds.width)
                    .animation(
                        Animation.linear(duration: 2.0)
                            .repeatForever(autoreverses: false),
                        value: animationOffset
                    )
                    .onAppear {
                        animationOffset = 1
                    }
                    .allowsHitTesting(false)
            )
            .clipped()
    }
}

struct ParticleSystem: View {
    @State private var particles: [Particle] = []
    let particleCount: Int
    let colors: [Color]
    
    init(particleCount: Int = 15, colors: [Color] = [ColorPalette.leafMint, ColorPalette.petalPurple, ColorPalette.bloomPink]) {
        self.particleCount = particleCount
        self.colors = colors
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles.indices, id: \.self) { index in
                    let particle = particles[index]
                    Circle()
                        .fill(particle.color.opacity(particle.opacity))
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .scaleEffect(particle.scale)
                        .animation(
                            .easeInOut(duration: particle.duration)
                            .repeatForever(autoreverses: true)
                            .delay(particle.delay),
                            value: particle.scale
                        )
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
            }
        }
    }
    
    private func generateParticles(in size: CGSize) {
        particles = (0..<particleCount).map { index in
            Particle(
                position: CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: CGFloat.random(in: 0...size.height)
                ),
                size: CGFloat.random(in: 2...6),
                color: colors.randomElement() ?? ColorPalette.leafMint,
                opacity: Double.random(in: 0.3...0.8),
                scale: CGFloat.random(in: 0.5...1.5),
                duration: Double.random(in: 2...4),
                delay: Double.random(in: 0...2)
            )
        }
    }
}

struct Particle {
    let position: CGPoint
    let size: CGFloat
    let color: Color
    let opacity: Double
    let scale: CGFloat
    let duration: Double
    let delay: Double
}

struct PullToRefreshIndicator: View {
    let progress: Double
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(ColorPalette.leafMint)
                .frame(width: 8, height: 8)
                .scaleEffect(progress > 0.3 ? 1.2 : 0.8)
                .animation(.spring(response: 0.3), value: progress)
            
            Circle()
                .fill(ColorPalette.petalPurple)
                .frame(width: 8, height: 8)
                .scaleEffect(progress > 0.6 ? 1.2 : 0.8)
                .animation(.spring(response: 0.3).delay(0.1), value: progress)
            
            Circle()
                .fill(ColorPalette.bloomPink)
                .frame(width: 8, height: 8)
                .scaleEffect(progress > 0.9 ? 1.2 : 0.8)
                .animation(.spring(response: 0.3).delay(0.2), value: progress)
        }
        .opacity(progress)
    }
}

extension View {
    func petalCardFlip(trigger: Bool) -> some View {
        modifier(PetalCardFlip(trigger: trigger))
    }
    
    func shimmerEffect() -> some View {
        modifier(ShimmerEffect())
    }
    
    func flipEffect(isFlipped: Bool, axis: (x: CGFloat, y: CGFloat, z: CGFloat) = (0, 1, 0)) -> some View {
        modifier(FlipEffect(isFlipped: isFlipped, axis: axis))
    }
}