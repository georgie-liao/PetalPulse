import SwiftUI
import UIKit

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    let applicationActivities: [UIActivity]?
    
    init(items: [Any], applicationActivities: [UIActivity]? = nil) {
        self.items = items
        self.applicationActivities = applicationActivities
    }
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: applicationActivities
        )
        
        controller.excludedActivityTypes = [
            .assignToContact,
            .saveToCameraRoll,
            .addToReadingList,
            .openInIBooks
        ]
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
    }
}

struct CustomShareCard: View {
    let affirmation: Affirmation
    let userName: String?
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "leaf.fill")
                        .foregroundColor(ColorPalette.leafMint)
                    Typography.caption("Daily Petal")
                    Spacer()
                    Image(systemName: affirmation.theme.icon)
                        .foregroundColor(ColorPalette.themeColor(for: affirmation.theme))
                }
                
                Typography.affirmationText(personalizedText)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                HStack {
                    Spacer()
                    Typography.caption(affirmation.theme.rawValue)
                    Spacer()
                }
            }
            .padding(32)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(ColorPalette.brandGradient)
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(ColorPalette.glassStroke, lineWidth: 1)
                    }
            }
            
            HStack {
                Spacer()
                Typography.caption("🌸 From PetalPulse")
                    .foregroundColor(ColorPalette.secondaryText)
                Spacer()
            }
        }
        .frame(width: 350)
        .padding(20)
        .background(ColorPalette.background)
    }
    
    private var personalizedText: String {
        var text = affirmation.text
        
        if let userName = userName, !userName.isEmpty {
            text = text.replacingOccurrences(of: "You", with: userName)
                .replacingOccurrences(of: "you", with: userName.lowercased())
        }
        
        return text
    }
}

struct ShareableImageView: View {
    let affirmation: Affirmation
    let userName: String?
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Rectangle()
                    .fill(ColorPalette.brandGradient)
                    .frame(height: geometry.size.height * 0.4)
                    .overlay {
                        VStack(spacing: 16) {
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 40, weight: .light))
                                .foregroundColor(.white.opacity(0.9))
                            
                            Typography.title("PetalPulse")
                                .foregroundColor(.white)
                        }
                    }
                
                VStack(spacing: 24) {
                    Typography.affirmationText(personalizedText)
                        .foregroundColor(ColorPalette.text)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    
                    HStack(spacing: 16) {
                        Image(systemName: affirmation.theme.icon)
                            .foregroundColor(ColorPalette.themeColor(for: affirmation.theme))
                        Typography.bodySecondary(affirmation.theme.rawValue)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(ColorPalette.background)
            }
        }
        .frame(width: 400, height: 600)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private var personalizedText: String {
        var text = affirmation.text
        
        if let userName = userName, !userName.isEmpty {
            text = text.replacingOccurrences(of: "You", with: userName)
                .replacingOccurrences(of: "you", with: userName.lowercased())
        }
        
        return text
    }
}

extension View {
    func snapshot() -> UIImage {
        let controller = UIHostingController(rootView: self)
        let view = controller.view
        
        let targetSize = controller.view.intrinsicContentSize
        view?.bounds = CGRect(origin: .zero, size: targetSize)
        view?.backgroundColor = .clear
        
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            view?.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        CustomShareCard(
            affirmation: Affirmation(
                text: "You are exactly where you need to be in this moment of your beautiful journey.",
                theme: .gratitude
            ),
            userName: "Alex"
        )
        
        ShareableImageView(
            affirmation: Affirmation(
                text: "Your resilience shines brighter than any challenge you face today.",
                theme: .strength
            ),
            userName: nil
        )
        .frame(width: 300, height: 450)
    }
}