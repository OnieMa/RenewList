import SwiftUI

struct OverviewView: View {
    @EnvironmentObject private var store: RenewListStore
    @Binding var editingSubscription: Subscription?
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
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("搜索订阅", text: $query)
                        .textInputAutocapitalization(.never)
                }
                .padding(.horizontal, 14)
                .frame(height: 48)
                .glassCard(radius: 16)

                GlassIconButton(systemName: "slider.horizontal.3") {}
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(SubscriptionCategory.allCases) { category in
                        Button {
                            withAnimation(.snappy) {
                                selectedCategory = category
                            }
                        } label: {
                            Text(category.rawValue)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(selectedCategory == category ? .white : .primary)
                                .padding(.horizontal, 15)
                                .frame(height: 38)
                                .background(selectedCategory == category ? Color.blue : Color.clear, in: Capsule())
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack {
                Text("订阅列表")
                    .font(.title3.weight(.black))
                Spacer()
                Text("\(filteredSubscriptions.count) 项")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                ForEach(filteredSubscriptions) { item in
                    SubscriptionRow(subscription: item) {
                        editingSubscription = item
                    }
                }
            }
        }
    }
}

private struct SubscriptionRow: View {
    var subscription: Subscription
    var onEdit: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(String(subscription.name.prefix(1)))
                .font(.title3.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(Color(hex: subscription.colorHex), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(subscription.name)
                        .font(.headline.weight(.black))
                        .lineLimit(1)

                    Text(subscription.isActive ? "自动续费" : "已暂停")
                        .font(.caption.weight(.black))
                        .foregroundStyle(subscription.isActive ? .green : .orange)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background((subscription.isActive ? Color.green : Color.orange).opacity(0.14), in: Capsule())
                }

                Text("\(subscription.category.rawValue) · \(subscription.cycle.rawValue) · 每月 \(subscription.renewalDay) 日")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 8) {
                Text(RenewListFormatters.yuan(subscription.monthlyPrice))
                    .font(.headline.weight(.black))
                    .monospacedDigit()

                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .opacity(subscription.isActive ? 1 : 0.66)
        .glassCard(radius: 18)
    }
}
