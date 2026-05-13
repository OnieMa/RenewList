import SwiftUI

struct SubscriptionEditor: View {
    @EnvironmentObject private var store: RenewListStore
    @Environment(\.dismiss) private var dismiss

    private var originalID: UUID?
    @State private var name: String
    @State private var category: SubscriptionCategory
    @State private var cycle: BillingCycle
    @State private var price: Double
    @State private var renewalDay: Int
    @State private var isActive: Bool
    @State private var colorHex: String

    init(subscription: Subscription?) {
        originalID = subscription?.id
        _name = State(initialValue: subscription?.name ?? "")
        _category = State(initialValue: subscription?.category ?? .video)
        _cycle = State(initialValue: subscription?.cycle ?? .monthly)
        _price = State(initialValue: subscription?.monthlyPrice.doubleValue ?? 30)
        _renewalDay = State(initialValue: subscription?.renewalDay ?? 15)
        _isActive = State(initialValue: subscription?.isActive ?? true)
        _colorHex = State(initialValue: subscription?.colorHex ?? "2563EB")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("订阅详情") {
                    TextField("例如 Spotify", text: $name)
                    TextField("金额", value: $price, format: .number)
                        .keyboardType(.decimalPad)
                    Stepper("续费日：\(renewalDay)", value: $renewalDay, in: 1...31)
                }

                Section("分类") {
                    Picker("分类", selection: $category) {
                        ForEach(SubscriptionCategory.allCases.filter { $0 != .all }) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }

                    Picker("周期", selection: $cycle) {
                        ForEach(BillingCycle.allCases) { cycle in
                            Text(cycle.rawValue).tag(cycle)
                        }
                    }
                }

                Section {
                    Toggle("自动续费记录启用", isOn: $isActive)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppBackground())
            .navigationTitle(originalID == nil ? "添加订阅" : "编辑订阅")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .fontWeight(.bold)
                }
            }
        }
    }

    private func save() {
        let subscription = Subscription(
            id: originalID ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "新订阅" : name,
            category: category,
            cycle: cycle,
            monthlyPrice: Decimal(price),
            renewalDay: renewalDay,
            colorHex: colorHex,
            isActive: isActive
        )
        store.upsert(subscription)
        dismiss()
    }
}
