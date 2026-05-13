import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: RenewListStore
    @State private var selectedTab: AppTab = .overview
    @State private var editorRoute: SubscriptionEditorRoute?
    @State private var showingMonthPicker = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                TabView(selection: $selectedTab) {
                    tabPage(.overview) {
                        OverviewView(
                            onAdd: {
                                editorRoute = SubscriptionEditorRoute(subscription: nil)
                            },
                            onEdit: { subscription in
                                editorRoute = SubscriptionEditorRoute(subscription: subscription)
                            }
                        )
                    }

                    tabPage(.calendar) {
                        CalendarScreen()
                    }

                    tabPage(.insights) {
                        InsightsScreen()
                    }

                    tabPage(.settings) {
                        SettingsScreen()
                    }
                }
                .tint(.blue)
                .background(.clear)

                if showingMonthPicker {
                    MonthPickerOverlay(isPresented: $showingMonthPicker)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .zIndex(20)
                }
            }
            .animation(.snappy, value: showingMonthPicker)
            .navigationDestination(item: $editorRoute) { route in
                SubscriptionEditor(subscription: route.subscription)
            }
        }
    }

    private func tabPage<Content: View>(_ tab: AppTab, @ViewBuilder content: @escaping () -> Content) -> some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    Color.clear.frame(height: 0).id("top")
                    header
                    SummaryCard()
                    content()
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 28)
            }
            .onChange(of: selectedTab) {
                withAnimation(.snappy) {
                    proxy.scrollTo("top", anchor: .top)
                }
            }
        }
        .tabItem {
            Label(tab.rawValue, systemImage: tab.symbolName)
        }
        .tag(tab)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("RENEWLIST")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .tracking(1.2)

                Button {
                    showingMonthPicker = true
                } label: {
                    Label(store.selectedMonth.label, systemImage: "chevron.down")
                        .font(.title3.weight(.black))
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.regular)
            }

            Spacer()

            Button {} label: {
                Image(systemName: "bell")
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.circle)
            .controlSize(.large)
        }
    }
}

private struct SubscriptionEditorRoute: Identifiable, Hashable {
    let id = UUID()
    var subscription: Subscription?

    static func == (lhs: SubscriptionEditorRoute, rhs: SubscriptionEditorRoute) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

private struct SummaryCard: View {
    @EnvironmentObject private var store: RenewListStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("本月订阅花销")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)

                Spacer()

                Label("预算 \(RenewListFormatters.yuan(store.budget))", systemImage: "slider.horizontal.3")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.blue)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.blue.opacity(0.12), in: Capsule())
            }

            Text(RenewListFormatters.yuan(store.monthlyTotal))
                .font(.system(size: 38, weight: .black, design: .rounded))
                .monospacedDigit()

            HStack(spacing: 10) {
                ProgressView(value: store.budgetProgress)
                    .tint(.blue)
                Text("\(Int(store.budgetProgress * 100))%")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            if let upcoming = store.upcomingSubscription {
                Label("最近续费：\(upcoming.subscription.name)，\(upcoming.daysLeft == 0 ? "今天" : "\(upcoming.daysLeft) 天后")", systemImage: "calendar")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(16)
        .glassCard()
    }
}
