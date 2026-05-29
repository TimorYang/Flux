import SwiftUI

struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var store = FluxStore()

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(
                selection: Binding(
                    get: { store.state.selectedTab },
                    set: { store.send(.selectTab($0)) }
                )
            ) {
                HomeView(
                    isConnected: store.state.isConnected,
                    selectedNode: store.state.selectedNode
                )
                    .tabItem {
                        Label(AppTab.home.rawValue, systemImage: AppTab.home.symbolName)
                    }
                    .tag(AppTab.home)

                NodesView(store: store)
                .tabItem {
                    Label(AppTab.nodes.rawValue, systemImage: AppTab.nodes.symbolName)
                }
                .tag(AppTab.nodes)

                ToolsView()
                    .tabItem {
                        Label(AppTab.tools.rawValue, systemImage: AppTab.tools.symbolName)
                    }
                    .tag(AppTab.tools)

                ProfileView()
                    .tabItem {
                        Label(AppTab.me.rawValue, systemImage: AppTab.me.symbolName)
                    }
                    .tag(AppTab.me)
            }
            .tint(FluxTheme.cyan)

            MiniConnectionController(
                isConnected: store.state.isConnected,
                selectedNode: store.state.selectedNode,
                reduceMotion: reduceMotion,
                onToggleConnection: {
                    store.send(.toggleConnection)
                }
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 86)
        }
        .ignoresSafeArea(.keyboard)
        .preferredColorScheme(.dark)
        .sheet(
            item: Binding(
                get: { store.state.selectedNodeDetails },
                set: { store.send(.showNodeDetails($0)) }
            )
        ) { node in
            NodeDetailSheet(node: node)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }
}

struct HomeView: View {
    let isConnected: Bool
    let selectedNode: FluxNode

    var body: some View {
        ZStack {
            FluxBackground()

            GeometryReader { proxy in
                let compact = proxy.size.height < 850
                GlassEffectContainer(spacing: compact ? 14 : 18) {
                    VStack(spacing: compact ? 14 : 18) {
                        TopBrandRow()

                        ConnectionStatusCard(
                            isConnected: isConnected,
                            selectedNode: selectedNode,
                            compact: compact
                        )

                        SpeedGrid(compact: compact)

                        RouteCard(compact: compact)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, compact ? 8 : 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
            }
        }
    }
}

struct TopBrandRow: View {
    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Image("FluxLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: FluxTheme.blue.opacity(0.34), radius: 18, y: 10)

                VStack(alignment: .leading, spacing: 2) {
                    Text("flux")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(FluxTheme.text)
                    Text("Secure tunnel")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(FluxTheme.muted)
                }
            }

            Spacer()

            Button {
            } label: {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(FluxTheme.cyan)
                    .frame(width: 46, height: 46)
                    .glassPanel(radius: 16)
            }
            .accessibilityLabel("Open security settings")
        }
    }
}

struct ConnectionStatusCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isConnected: Bool
    let selectedNode: FluxNode
    let compact: Bool
    @State private var pulse = false

    var body: some View {
        VStack(spacing: compact ? 10 : 14) {
            ZStack {
                Circle()
                    .stroke(FluxTheme.cyan.opacity(0.18), lineWidth: 1)
                    .frame(width: compact ? 144 : 164, height: compact ? 144 : 164)
                    .scaleEffect(pulse ? 1.06 : 0.96)

                Circle()
                    .stroke(FluxTheme.violet.opacity(0.24), lineWidth: 1)
                    .frame(width: compact ? 110 : 126, height: compact ? 110 : 126)
                    .scaleEffect(pulse ? 0.94 : 1.08)

                Circle()
                    .fill(FluxTheme.primaryGradient)
                    .frame(width: compact ? 88 : 100, height: compact ? 88 : 100)
                    .shadow(color: FluxTheme.cyan.opacity(0.32), radius: 38, y: 16)
                    .overlay {
                        Circle()
                            .fill(Color.white.opacity(0.16))
                            .frame(width: 48, height: 48)
                            .offset(x: -28, y: -28)
                            .blur(radius: 12)
                    }

                Image(systemName: "power.circle.fill")
                    .font(.system(size: compact ? 42 : 48, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.94))
            }
            .frame(height: compact ? 142 : 164)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }

            VStack(spacing: 8) {
                StatusPill(text: isConnected ? "已连接 · WireGuard" : "未连接 · Standby")
                Text(isConnected ? selectedNode.name : "Ready to connect")
                    .font(.system(size: compact ? 26 : 29, weight: .bold, design: .rounded))
                    .foregroundStyle(FluxTheme.text)
                Text(isConnected ? "延迟 28 ms，正在保护所有流量" : "点击底部开关开启安全隧道")
                    .font((compact ? Font.caption : Font.subheadline).weight(.semibold))
                    .foregroundStyle(FluxTheme.muted)
            }
        }
        .padding(.vertical, compact ? 16 : 20)
        .frame(maxWidth: .infinity)
        .glassPanel(radius: 34, strokeOpacity: 0.14)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isConnected ? "已连接 WireGuard，当前节点 \(selectedNode.name)，延迟 28 ms" : "VPN 未连接")
    }
}

struct SpeedGrid: View {
    let compact: Bool

    var body: some View {
        HStack(spacing: 14) {
            SpeedMetric(title: "下载", value: "184.6", unit: "Mbps", compact: compact)
            SpeedMetric(title: "上传", value: "42.1", unit: "Mbps", compact: compact)
        }
    }
}

struct SpeedMetric: View {
    let title: String
    let value: String
    let unit: String
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(FluxTheme.muted)
            Text(value)
                .font(.system(size: compact ? 29 : 34, weight: .bold, design: .rounded))
                .foregroundStyle(FluxTheme.text)
            Text(unit)
                .font(.caption.weight(.bold))
                .foregroundStyle(FluxTheme.mutedTwo)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .glassPanel(radius: 24)
    }
}

struct RouteCard: View {
    let compact: Bool

    var body: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                MiniLabel("当前策略")
                Text("智能分流")
                    .font((compact ? Font.headline : Font.title3).bold())
                    .foregroundStyle(FluxTheme.text)
                Text("视频、AI、开发工具自动走高速节点")
                    .font(compact ? .caption : .subheadline)
                    .foregroundStyle(FluxTheme.muted)
            }

            Spacer()

            Image(systemName: "point.topleft.down.curvedto.point.bottomright.up.fill")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(FluxTheme.cyan)
        }
        .padding(compact ? 16 : 20)
        .glassPanel(radius: 26)
    }
}
