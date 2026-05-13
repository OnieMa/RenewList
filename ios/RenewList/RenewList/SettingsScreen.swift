import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject private var store: RenewListStore

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("设置")
                    .font(.title3.weight(.black))
                Spacer()
                Text("\(store.activeSubscriptions.count) 个启用中")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 0) {
                SettingValueRow(title: "月度预算", value: RenewListFormatters.yuan(store.budget)) {
                    store.budget += 20
                }

                SettingValueRow(title: "续费提醒", value: "提前 3 天") {}
                SettingValueRow(title: "默认货币", value: "CNY") {}

                Toggle(isOn: $store.darkMode) {
                    Text("深色模式")
                        .font(.headline.weight(.bold))
                }
                .toggleStyle(.switch)
                .padding(.horizontal, 16)
                .frame(height: 58)
            }
            .glassCard()
        }
    }
}

private struct SettingValueRow: View {
    var title: String
    var value: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(value)
                    .font(.headline.weight(.black))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 16)
            .frame(height: 58)
        }
        .buttonStyle(.plain)
    }
}
