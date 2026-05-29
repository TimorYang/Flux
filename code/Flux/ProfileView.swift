import SwiftUI

struct ProfileView: View {
    var body: some View {
        ZStack {
            FluxBackground()

            ScrollView(showsIndicators: false) {
                GlassEffectContainer(spacing: 22) {
                    VStack(alignment: .leading, spacing: 22) {
                        PageHeader(
                            eyebrow: "Account",
                            title: "我的网络",
                            subtitle: "管理订阅、安全偏好和常用规则。"
                        )

                        VStack(spacing: 14) {
                            ProfileRow(symbol: "person.badge.shield.checkmark.fill", title: "Flux Pro", subtitle: "有效期至 2027-05-28")
                            ProfileRow(symbol: "lock.rotation", title: "自动保护", subtitle: "公共 Wi-Fi 下自动连接")
                            ProfileRow(symbol: "bell.badge.fill", title: "连接提醒", subtitle: "节点切换和健康度异常通知")
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 18)
                    .padding(.bottom, 170)
                }
            }
        }
    }
}

struct ProfileRow: View {
    let symbol: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(FluxTheme.cyan)
                .frame(width: 48, height: 48)
                .glassPanel(radius: 16, strokeOpacity: 0.10)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(FluxTheme.text)
                Text(subtitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(FluxTheme.muted)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(FluxTheme.mutedTwo)
        }
        .padding(16)
        .glassPanel(radius: 22)
    }
}
