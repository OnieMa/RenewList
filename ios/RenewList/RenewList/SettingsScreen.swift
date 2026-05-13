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

            Form {
                Section {
                    Button {
                        store.budget += 20
                    } label: {
                        LabeledContent("月度预算", value: RenewListFormatters.yuan(store.budget))
                    }

                    LabeledContent("续费提醒", value: "提前 3 天")
                    LabeledContent("默认货币", value: "CNY")
                    Toggle("深色模式", isOn: $store.darkMode)
                }
            }
            .scrollDisabled(true)
            .frame(height: 258)
            .scrollContentBackground(.hidden)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}
