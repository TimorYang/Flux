import SwiftUI

struct ToolsView: View {
    var body: some View {
        ZStack {
            FluxBackground()

            GeometryReader { proxy in
                let compact = proxy.size.height < 850
                VStack(alignment: .leading, spacing: compact ? 14 : 18) {
                    PageHeader(
                        eyebrow: "Network Lab",
                        title: "网络工具箱",
                        subtitle: "把 VPN 从“开关”升级成可观察、可修复的网络控制台。"
                    )

                    DiagnosticCard(compact: compact)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 18),
                            GridItem(.flexible(), spacing: 18)
                        ],
                        spacing: 18
                    ) {
                        ForEach(networkTools) { tool in
                            ToolButton(tool: tool, compact: compact)
                        }
                    }

                    LogCard()
                }
                .padding(.horizontal, 20)
                .padding(.top, compact ? 12 : 18)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }
}

struct DiagnosticCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let compact: Bool
    @State private var scanning = false

    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle()
                    .stroke(FluxTheme.cyan.opacity(0.20), lineWidth: 10)
                    .frame(width: compact ? 70 : 88, height: compact ? 70 : 88)
                Circle()
                    .trim(from: 0, to: 0.74)
                    .stroke(FluxTheme.primaryGradient, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: compact ? 70 : 88, height: compact ? 70 : 88)
                    .rotationEffect(.degrees(scanning ? 360 : 0))
            }
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 5).repeatForever(autoreverses: false)) {
                    scanning = true
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                StatusPill(text: "健康度 96")
                Text("链路清爽")
                    .font((compact ? Font.headline : Font.title3).bold())
                    .foregroundStyle(FluxTheme.text)
                Text("DNS、出口 IP、丢包和 WebRTC 泄漏检测均通过。")
                    .font(compact ? .caption : .subheadline)
                    .foregroundStyle(FluxTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(compact ? 16 : 20)
        .glassPanel(radius: 28)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("网络健康度 96，链路清爽")
    }
}

struct ToolButton: View {
    let tool: NetworkTool
    let compact: Bool

    var body: some View {
        Button {
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: tool.symbolName)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(FluxTheme.cyan)
                    .frame(width: compact ? 40 : 46, height: compact ? 40 : 46)
                    .glassPanel(radius: 15, strokeOpacity: 0.10)

                Text(tool.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(FluxTheme.text)
            }
            .frame(maxWidth: .infinity, minHeight: compact ? 100 : 128, alignment: .leading)
            .padding(compact ? 14 : 16)
            .glassPanel(radius: 22)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tool.title)
    }
}

struct LogCard: View {
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            HStack(spacing: 7) {
                Circle()
                    .fill(FluxTheme.green)
                    .frame(width: 8, height: 8)
                Text("12:04")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(FluxTheme.text)
            }

            Text("自动切换到 Tokyo Edge 03，原因：低延迟 + 无丢包。")
                .font(.subheadline)
                .foregroundStyle(FluxTheme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .glassPanel(radius: 22)
    }
}
