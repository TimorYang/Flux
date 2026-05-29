import SwiftUI

struct NodesView: View {
    let store: FluxStore

    var body: some View {
        ZStack {
            FluxBackground()

            ScrollView(showsIndicators: false) {
                GlassEffectContainer(spacing: 22) {
                    VStack(alignment: .leading, spacing: 22) {
                        PageHeader(
                            eyebrow: "Node Matrix",
                            title: "选择最快出口",
                            subtitle: "按场景、延迟和稳定性排序，保留你的最近选择。"
                        )

                        Picker(
                            "Node filters",
                            selection: Binding(
                                get: { store.state.nodeFilter },
                                set: { store.send(.selectFilter($0)) }
                            )
                        ) {
                            ForEach(NodeFilter.allCases) { filter in
                                Text(filter.rawValue).tag(filter)
                            }
                        }
                        .pickerStyle(.segmented)
                        .tint(FluxTheme.cyan)
                        .accessibilityLabel("Node filters")

                        VStack(spacing: 14) {
                            ForEach(sampleNodes) { node in
                                NodeCard(
                                    node: node,
                                    isSelected: node == store.state.selectedNode
                                ) {
                                    store.send(.selectNode(node))
                                    store.send(.showNodeDetails(node))
                                }
                            }
                        }

                        InsightCard()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 18)
                    .padding(.bottom, 170)
                }
            }
        }
    }
}

struct NodeCard: View {
    let node: FluxNode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(node.region)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(isSelected ? FluxTheme.cyan : FluxTheme.text)
                    .frame(width: 48, height: 48)
                    .liquidGlassCircle(tint: isSelected ? FluxTheme.blue.opacity(0.36) : FluxTheme.surfaceStrong, interactive: true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(node.name)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(FluxTheme.text)
                    Text(node.detail)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(FluxTheme.muted)
                }

                Spacer()

                SignalBars(activeCount: node.bars)
            }
            .padding(16)
            .frame(minHeight: 76)
            .glassPanel(radius: 24, strokeOpacity: isSelected ? 0.42 : 0.12)
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(FluxTheme.cyan.opacity(0.34), lineWidth: 1.5)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("选择节点 \(node.name)，\(node.detail)")
    }
}

struct SignalBars: View {
    let activeCount: Int

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(0..<3, id: \.self) { index in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(index < activeCount ? FluxTheme.green : FluxTheme.mutedTwo.opacity(0.45))
                    .frame(width: 6, height: CGFloat(12 + index * 7))
            }
        }
        .accessibilityHidden(true)
    }
}

struct InsightCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MiniLabel("Flux 建议")
            Text("东京节点比你上次连接快 31%，适合今天的主要网络环境。")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(FluxTheme.text)
                .lineSpacing(4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 26, strokeOpacity: 0.18)
    }
}

struct NodeDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let node: FluxNode

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                NodeCard(node: node, isSelected: true) {
                }
                SheetMetric(title: "协议", value: "WireGuard")
                SheetMetric(title: "倍率", value: "1.0x")
                SheetMetric(title: "拥塞", value: "低")
                SheetMetric(title: "出口 IP", value: "203.0.113.42")
                Spacer()
            }
            .padding(20)
            .background {
                FluxBackground()
            }
            .navigationTitle("节点详情")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct SheetMetric: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(FluxTheme.muted)
            Spacer()
            Text(value)
                .fontWeight(.bold)
                .foregroundStyle(FluxTheme.text)
        }
        .padding(16)
        .glassPanel(radius: 18)
    }
}
