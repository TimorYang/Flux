import SwiftUI

struct PageHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            MiniLabel(eyebrow)
            Text(title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(FluxTheme.text)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(FluxTheme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct MiniLabel: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .black))
            .tracking(1.8)
            .foregroundStyle(FluxTheme.cyan)
    }
}

struct StatusPill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.black))
            .foregroundStyle(FluxTheme.green)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .liquidGlassCapsule(tint: FluxTheme.green.opacity(0.18))
    }
}

struct MiniConnectionController: View {
    let isConnected: Bool
    let selectedNode: FluxNode
    let reduceMotion: Bool
    let onToggleConnection: () -> Void
    @State private var floating = false

    var body: some View {
        HStack(spacing: 12) {
            Button {
            } label: {
                HStack(spacing: 12) {
                    Image("FluxLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 42, height: 42)
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(isConnected ? selectedNode.name : "Flux standby")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(FluxTheme.text)
                            .lineLimit(1)
                        Text(isConnected ? "28 ms · Protected" : "Tap power to connect")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(FluxTheme.muted)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)
                }
                .frame(minHeight: 56)
                .padding(.leading, 12)
                .padding(.trailing, 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("查看当前 VPN 连接详情")

            Button {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.75)) {
                    onToggleConnection()
                }
            } label: {
                Image(systemName: "power")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(isConnected ? FluxTheme.text : FluxTheme.muted)
                    .frame(width: 52, height: 52)
                    .liquidGlassCircle(tint: isConnected ? FluxTheme.blue.opacity(0.48) : FluxTheme.surfaceStrong, interactive: true)
            }
            .accessibilityLabel(isConnected ? "断开 VPN，当前已连接 \(selectedNode.name)" : "连接 VPN")
        }
        .padding(6)
        .glassPanel(radius: 24, strokeOpacity: 0.18)
        .shadow(color: FluxTheme.cyan.opacity(0.20), radius: 30, y: 16)
        .offset(y: floating ? -2 : 2)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                floating = true
            }
        }
    }
}
