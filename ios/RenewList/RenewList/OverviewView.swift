import SwiftUI

struct OverviewView: View {
    @EnvironmentObject private var store: RenewListStore
    var onAdd: () -> Void
    var onEdit: (Subscription) -> Void
    @State private var query = ""
    @State private var selectedCategory: SubscriptionCategory = .all

    private var filteredSubscriptions: [Subscription] {
        store.subscriptions.filter { item in
            let matchesCategory = selectedCategory == .all || item.category == selectedCategory
            let matchesQuery = query.isEmpty || item.name.localizedCaseInsensitiveContains(query)
            return matchesCategory && matchesQuery
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                TextField("搜索订阅", text: $query)
                    .textFieldStyle(.roundedBorder)

                Picker("分类", selection: $selectedCategory) {
                    ForEach(SubscriptionCategory.allCases) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(.menu)
            }

            HStack {
                Text("订阅列表")
                    .font(.title3.weight(.black))
                Spacer()
                Text("\(filteredSubscriptions.count) 项")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            List {
                Section {
                    Button {
                        onAdd()
                    } label: {
                        Label("添加订阅", systemImage: "plus")
                    }
                    .font(.headline)

                    ForEach(filteredSubscriptions) { item in
                        Button {
                            onEdit(item)
                        } label: {
                            SubscriptionListRow(subscription: item)
                        }
                    }
                } header: {
                    Text("当前订阅")
                }
            }
            .scrollDisabled(true)
            .frame(height: listHeight)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private var listHeight: CGFloat {
        CGFloat(max(filteredSubscriptions.count, 1)) * 82 + 88
    }
}

private struct SubscriptionListRow: View {
    var subscription: Subscription

    var body: some View {
        HStack(spacing: 12) {
            Text(String(subscription.name.prefix(1)))
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(Color(hex: subscription.colorHex), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(subscription.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text("\(subscription.category.rawValue) · \(subscription.cycle.rawValue) · 每月 \(subscription.renewalDay) 日")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(RenewListFormatters.yuan(subscription.monthlyPrice))
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .monospacedDigit()

                Text(subscription.isActive ? "自动续费" : "已暂停")
                    .font(.caption)
                    .foregroundStyle(subscription.isActive ? .green : .orange)
            }
        }
        .opacity(subscription.isActive ? 1 : 0.58)
        .padding(.vertical, 6)
    }
}
