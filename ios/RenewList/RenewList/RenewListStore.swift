import Foundation

@MainActor
final class RenewListStore: ObservableObject {
    @Published var subscriptions: [Subscription] {
        didSet { persist() }
    }

    @Published var budget: Decimal {
        didSet { persist() }
    }

    @Published var selectedMonth: BillingMonth {
        didSet { persist() }
    }

    @Published var darkMode: Bool {
        didSet { persist() }
    }

    private let storageKey = "renewlist.native.state.v1"

    init() {
        if let state = Self.loadState(storageKey: storageKey) {
            subscriptions = state.subscriptions
            budget = state.budget
            selectedMonth = state.selectedMonth
            darkMode = state.darkMode
        } else {
            subscriptions = Subscription.samples
            budget = 420
            selectedMonth = .current
            darkMode = false
        }
    }

    var activeSubscriptions: [Subscription] {
        subscriptions.filter(\.isActive)
    }

    var monthlyTotal: Decimal {
        activeSubscriptions.reduce(Decimal.zero) { $0 + $1.monthlyPrice }
    }

    var budgetProgress: Double {
        guard budget > 0 else { return 0 }
        return min(monthlyTotal.doubleValue / budget.doubleValue, 1)
    }

    var upcomingSubscription: (subscription: Subscription, daysLeft: Int)? {
        let today = Calendar.current.component(.day, from: Date())
        return activeSubscriptions
            .map { ($0, ($0.renewalDay - today + 31) % 31) }
            .sorted { $0.1 < $1.1 }
            .first
    }

    var renewalSchedule: [Subscription] {
        subscriptions.sorted { $0.renewalDay < $1.renewalDay }
    }

    func categoryTotal(_ category: SubscriptionCategory) -> Decimal {
        activeSubscriptions
            .filter { $0.category == category }
            .reduce(Decimal.zero) { $0 + $1.monthlyPrice }
    }

    func upsert(_ subscription: Subscription) {
        if let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) {
            subscriptions[index] = subscription
        } else {
            subscriptions.insert(subscription, at: 0)
        }
    }

    func delete(_ subscription: Subscription) {
        subscriptions.removeAll { $0.id == subscription.id }
    }

    private func persist() {
        let state = PersistedState(
            subscriptions: subscriptions,
            budget: budget,
            selectedMonth: selectedMonth,
            darkMode: darkMode
        )

        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private static func loadState(storageKey: String) -> PersistedState? {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(PersistedState.self, from: data)
    }
}

private struct PersistedState: Codable {
    var subscriptions: [Subscription]
    var budget: Decimal
    var selectedMonth: BillingMonth
    var darkMode: Bool
}
