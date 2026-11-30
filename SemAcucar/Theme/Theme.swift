import SwiftUI
import UIKit

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    static let kBgTop      = Color(hex: 0xFFE4EF)
    static let kBgBottom   = Color(hex: 0xFFF5F9)
    static let kPinkSoft   = Color(hex: 0xFFD3E3)
    static let kPinkClean  = Color(hex: 0xFFB3CE)
    static let kPink       = Color(hex: 0xFF8DB7)
    static let kPinkDeep   = Color(hex: 0xEC5C93)
    static let kText       = Color(hex: 0x6E2C4D)
    static let kTextSoft   = Color(hex: 0xA8698A)
    static let kRed        = Color(hex: 0xE0122F)
    static let kRedDeep    = Color(hex: 0xA90B24)
}

extension Font {
    static func cute(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

struct CuteCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.kPinkSoft, lineWidth: 2)
            )
            .shadow(color: Color.kPinkDeep.opacity(0.15), radius: 14, y: 6)
    }
}

extension View {
    func cuteCard() -> some View { modifier(CuteCard()) }
}

/// Fundo rosa com bolinhas brancas.
struct PolkaBackground: View {
    var body: some View {
        Canvas { ctx, size in
            let spacing: CGFloat = 34
            var row = 0
            var y: CGFloat = 0
            while y < size.height + spacing {
                var x: CGFloat = row.isMultiple(of: 2) ? 0 : spacing / 2
                while x < size.width + spacing {
                    let rect = CGRect(x: x - 3.5, y: y - 3.5, width: 7, height: 7)
                    ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.6)))
                    x += spacing
                }
                y += spacing
                row += 1
            }
        }
        .background(
            LinearGradient(colors: [.kBgTop, .kBgBottom], startPoint: .top, endPoint: .bottom)
        )
        .ignoresSafeArea()
    }
}

/// Botão grande e fofinho.
struct CuteButtonStyle: ButtonStyle {
    var fill: Color = .kPinkDeep

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.cute(19, .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                Capsule().fill(fill)
                    .shadow(color: fill.opacity(0.4), radius: 10, y: 6)
            )
            .overlay(Capsule().strokeBorder(.white.opacity(0.5), lineWidth: 2))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

enum Haptics {
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    static func error() { UINotificationFeedbackGenerator().notificationOccurred(.error) }
    static func tap() { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
}
