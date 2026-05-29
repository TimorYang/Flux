import SwiftUI

struct FluxAppState {
    var selectedTab: AppTab = .home
    var isConnected = true
    var selectedNode = sampleNodes[0]
    var nodeFilter: NodeFilter = .smart
    var selectedNodeDetails: FluxNode?
}

enum FluxAppAction {
    case selectTab(AppTab)
    case setConnection(Bool)
    case toggleConnection
    case selectNode(FluxNode)
    case selectFilter(NodeFilter)
    case showNodeDetails(FluxNode?)
}

func fluxAppReducer(state: inout FluxAppState, action: FluxAppAction) {
    switch action {
    case let .selectTab(tab):
        state.selectedTab = tab
    case let .setConnection(isConnected):
        state.isConnected = isConnected
    case .toggleConnection:
        state.isConnected.toggle()
    case let .selectNode(node):
        state.selectedNode = node
    case let .selectFilter(filter):
        state.nodeFilter = filter
    case let .showNodeDetails(node):
        state.selectedNodeDetails = node
    }
}

@Observable
final class FluxStore {
    private(set) var state = FluxAppState()

    func send(_ action: FluxAppAction) {
        fluxAppReducer(state: &state, action: action)
    }
}
