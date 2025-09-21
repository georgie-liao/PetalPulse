import SwiftUI

struct LiquidGlassBackground: ViewModifier {
    let cornerRadius: CGFloat
    let strokeWidth: CGFloat
    let intensity: GlassIntensity
    let accentColor: Color?
    
    enum GlassIntensity {
        case subtle
        case medium
        case prominent
        
        var material: Material {
            switch self {
            case .subtle: return .ultraThinMaterial
            case .medium: return .thinMaterial
            case .prominent: return .regularMaterial
            }
        }
        
        var overlayOpacity: Double {
            switch self {
            case .subtle: return 0.05
            case .medium: return 0.08
            case .prominent: return 0.12
            }
        }
    }
    
    init(
        cornerRadius: CGFloat = 24, 
        strokeWidth: CGFloat = 0.75,
        intensity: GlassIntensity = .medium,
        accentColor: Color? = nil
    ) {
        self.cornerRadius = cornerRadius
        self.strokeWidth = strokeWidth
        self.intensity = intensity
        self.accentColor = accentColor
    }
    
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        content
            .background {
                if reduceTransparency {
                    accessibilityBackground
                } else {
                    enhancedGlassBackground
                }
            }
    }
    
    private var accessibilityBackground: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color(.systemBackground))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(ColorPalette.glassStroke, lineWidth: strokeWidth)
            }
    }
    
    private var enhancedGlassBackground: some View {
        ZStack {
            // Base glass layer
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(intensity.material)
            
            // Subtle color overlay
            if let accentColor = accentColor {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                accentColor.opacity(intensity.overlayOpacity),
                                accentColor.opacity(intensity.overlayOpacity * 0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Multi-layer glass stroke
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(glassBorderGradient, lineWidth: strokeWidth)
            
            // Inner highlight for glass effect
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(colorScheme == .dark ? 0.15 : 0.3),
                            Color.white.opacity(0.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .center
                    ),
                    lineWidth: strokeWidth * 0.5
                )
                .padding(strokeWidth * 0.5)
        }
    }
    
    private var glassBorderGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(colorScheme == .dark ? 0.2 : 0.4),
                Color.white.opacity(0.1),
                accentColor?.opacity(0.3) ?? Color.white.opacity(0.1),
                Color.white.opacity(0.05)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct GlassCard<Content: View>: View {
    let content: Content
    let padding: CGFloat
    let cornerRadius: CGFloat
    let intensity: LiquidGlassBackground.GlassIntensity
    let accentColor: Color?
    
    init(
        padding: CGFloat = 24,
        cornerRadius: CGFloat = 24,
        intensity: LiquidGlassBackground.GlassIntensity = .medium,
        accentColor: Color? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.intensity = intensity
        self.accentColor = accentColor
    }
    
    var body: some View {
        content
            .padding(padding)
            .modifier(
                LiquidGlassBackground(
                    cornerRadius: cornerRadius,
                    intensity: intensity,
                    accentColor: accentColor
                )
            )
    }
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    let isDisabled: Bool
    let style: ButtonStyle
    
    enum ButtonStyle {
        case filled
        case outlined
        case minimal
    }
    
    init(
        _ title: String,
        style: ButtonStyle = .filled,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.action = action
        self.isDisabled = isDisabled
        self.style = style
    }
    
    @State private var isPressed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        Button(action: action) {
            Typography.buttonLabel(title)
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(backgroundView)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .disabled(isDisabled)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: .infinity,
            pressing: { pressing in
                if !reduceMotion {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPressed = pressing
                    }
                }
            },
            perform: {}
        )
    }
    
    private var foregroundColor: Color {
        switch style {
        case .filled:
            return .white
        case .outlined, .minimal:
            return isDisabled ? ColorPalette.secondaryText : ColorPalette.primaryAction
        }
    }
    
    @ViewBuilder
    private var backgroundView: some View {
        switch style {
        case .filled:
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDisabled ? 
                      AnyShapeStyle(Color(.systemGray4)) : 
                      AnyShapeStyle(ColorPalette.accentGradient))
        case .outlined:
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isDisabled ? Color(.systemGray4) : ColorPalette.primaryAction, lineWidth: 1.5)
        case .minimal:
            Color.clear
        }
    }
}

struct IconButton: View {
    let systemName: String
    let action: () -> Void
    let size: CGFloat
    let backgroundColor: Color?
    
    init(
        systemName: String,
        size: CGFloat = 44,
        backgroundColor: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.systemName = systemName
        self.action = action
        self.size = size
        self.backgroundColor = backgroundColor
    }
    
    @State private var isPressed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundColor(ColorPalette.text)
                .frame(width: size, height: size)
                .background {
                    if let backgroundColor = backgroundColor {
                        Circle()
                            .fill(backgroundColor)
                    } else {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay {
                                Circle()
                                    .stroke(ColorPalette.glassStroke, lineWidth: 0.5)
                            }
                    }
                }
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: .infinity,
            pressing: { pressing in
                if !reduceMotion {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                        isPressed = pressing
                    }
                }
            },
            perform: {}
        )
    }
}

extension View {
    func liquidGlassBackground(
        cornerRadius: CGFloat = 24,
        strokeWidth: CGFloat = 0.75,
        intensity: LiquidGlassBackground.GlassIntensity = .medium,
        accentColor: Color? = nil
    ) -> some View {
        modifier(
            LiquidGlassBackground(
                cornerRadius: cornerRadius,
                strokeWidth: strokeWidth,
                intensity: intensity,
                accentColor: accentColor
            )
        )
    }
}