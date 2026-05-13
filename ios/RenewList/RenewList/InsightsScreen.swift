import SwiftUI

struct InsightsScreen: View {
    @EnvironmentObject private var store: RenewListStore

    private var activeCategories: [SubscriptionCategory] {
        SubscriptionCategory.allCases.filter { $0 != .all }
    }

    private var topTotal: Double {
        max(activeCategories.map { store.categoryTotal($0).doubleValue }.max() ?? 1, 1)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("花费洞察")
                    .font(.title3.weight(.black))
                Spacer()
                Text("\(Int(store.budgetProgress * 100))% 预算使用")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                MetricCard(title: "平均每类", value: averagePerCategory)
                MetricCard(title: "剩余额度", value: RenewListFormatters.yuan(max(store.budget - store.monthlyTotal, 0)))
            }

            VStack(alignment: .leading, spacing: 14) {
                Text("分类占比")
                    .font(.headline.weight(.black))

                ForEach(activeCategories) { category in
                    let total = store.categoryTotal(category)
                    HStack(spacing: 10) {
                        Text(category.rawValue)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 52, alignment: .leading)

                        ProgressView(value: total.doubleValue / topTotal)
                            .tint(.blue)

                        Text(RenewListFormatters.yuan(total))
                            .font(.subheadline.weight(.black))
                            .monospacedDigit()
                            .frame(width: 58, alignment: .trailing)
                    }
                }
            }
            .padding(16)
            .glassCard()
        }
    }

    private var averagePerCategory: String {
        let usedCategories = activeCategories.filter { store.categoryTotal($0) > 0 }
        let count = max(usedCategories.count, 1)
        return RenewListFormatters.yuan(store.monthlyTotal / Decimal(count))
    }
}

private struct MetricCard: View {
    var title: String
    var value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.black))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassCard()
    }
}
