import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case nodes = "Nodes"
    case tools = "Tools"
    case me = "Me"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .home: "house.fill"
        case .nodes: "network"
        case .tools: "wrench.and.screwdriver.fill"
        case .me: "person.crop.circle.fill"
        }
    }
}

enum NodeFilter: String, CaseIterable, Identifiable {
    case smart = "智能"
    case streaming = "流媒体"
    case developer = "开发"

    var id: String { rawValue }
}

struct FluxNode: Identifiable, Equatable {
    let id = UUID()
    let region: String
    let name: String
    let detail: String
    let bars: Int
}

struct NetworkTool: Identifiable {
    let id = UUID()
    let title: String
    let symbolName: String
}

let sampleNodes = [
    FluxNode(region: "JP", name: "Tokyo Edge 03", detail: "28 ms · 98% 稳定", bars: 3),
    FluxNode(region: "SG", name: "Singapore Core", detail: "46 ms · AI / Dev 优化", bars: 2),
    FluxNode(region: "US", name: "Los Angeles Stream", detail: "122 ms · Streaming Plus", bars: 1)
]

let networkTools = [
    NetworkTool(title: "Speed Test", symbolName: "speedometer"),
    NetworkTool(title: "DNS Check", symbolName: "server.rack"),
    NetworkTool(title: "Split Rules", symbolName: "slider.horizontal.3"),
    NetworkTool(title: "Leak Test", symbolName: "arrow.up.right.circle.fill")
]
