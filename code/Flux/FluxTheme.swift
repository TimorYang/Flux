import SwiftUI

enum FluxTheme {
    static let background = Color(red: 0.012, green: 0.024, blue: 0.078)
    static let backgroundTwo = Color(red: 0.031, green: 0.067, blue: 0.149)
    static let surface = Color.white.opacity(0.065)
    static let surfaceStrong = Color.white.opacity(0.11)
    static let stroke = Color(red: 0.66, green: 0.80, blue: 1.0).opacity(0.16)
    static let strokeStrong = Color(red: 0.46, green: 0.91, blue: 1.0).opacity(0.40)
    static let text = Color(red: 0.96, green: 0.97, blue: 1.0)
    static let muted = Color(red: 0.57, green: 0.64, blue: 0.75)
    static let mutedTwo = Color(red: 0.38, green: 0.44, blue: 0.56)
    static let cyan = Color(red: 0.38, green: 0.90, blue: 1.0)
    static let blue = Color(red: 0.22, green: 0.46, blue: 1.0)
    static let violet = Color(red: 0.49, green: 0.24, blue: 1.0)
    static let green = Color(red: 0.39, green: 0.96, blue: 0.65)
    static let danger = Color(red: 1.0, green: 0.33, blue: 0.44)

    static let primaryGradient = LinearGradient(
        colors: [violet, blue, cyan],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct FluxBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.004, green: 0.008, blue: 0.03),
                    Color(red: 0.027, green: 0.075, blue: 0.16),
                    Color(red: 0.004, green: 0.008, blue: 0.03)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [FluxTheme.blue.opacity(0.32), .clear],
                center: UnitPoint(x: 0.18, y: 0.10),
                startRadius: 8,
                endRadius: 260
            )

            RadialGradient(
                colors: [FluxTheme.cyan.opacity(0.18), .clear],
                center: UnitPoint(x: 0.88, y: 0.18),
                startRadius: 8,
                endRadius: 230
            )

            RadialGradient(
                colors: [FluxTheme.violet.opacity(0.22), .clear],
                center: UnitPoint(x: 0.55, y: 0.92),
                startRadius: 12,
                endRadius: 300
            )
        }
        .ignoresSafeArea()
    }
}

struct GlassPanel: ViewModifier {
    let radius: CGFloat
    let strokeOpacity: Double

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    .regular.tint(FluxTheme.surface).interactive(),
                    in: .rect(cornerRadius: radius)
                )
        } else {
            content
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(Color.white.opacity(strokeOpacity), lineWidth: 1)
                }
        }
    }
}

extension View {
    func glassPanel(radius: CGFloat = 26, strokeOpacity: Double = 0.12) -> some View {
        modifier(GlassPanel(radius: radius, strokeOpacity: strokeOpacity))
    }

    @ViewBuilder
    func liquidGlassCircle(tint: Color = FluxTheme.surface, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(
                interactive ? .regular.tint(tint).interactive() : .regular.tint(tint),
                in: .circle
            )
        } else {
            self
                .background(.ultraThinMaterial)
                .clipShape(Circle())
        }
    }

    @ViewBuilder
    func liquidGlassCapsule(tint: Color = FluxTheme.surface, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(
                interactive ? .regular.tint(tint).interactive() : .regular.tint(tint),
                in: .capsule
            )
        } else {
            self
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
        }
    }
}
