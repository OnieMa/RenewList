import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: RenewListStore
    @State private var selectedTab: AppTab = .overview
    @State private var showingEditor = false
    @State private var editingSubscription: Subscription?
    @State private var showingMonthPicker = false

    var body: some View {
        ZStack(alignment: .bottom) {
            AppBackground()

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        Color.clear.frame(height: 0).id("top")
                        header
                        SummaryCard()

                        Group {
                            switch selectedTab {
                            case .overview:
                                OverviewView(editingSubscription: $editingSubscription)
                            case .calendar:
                                CalendarScreen()
                            case .insights:
                                InsightsScreen()
                            case .settings:
                                SettingsScreen()
                            }
                        }
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 110)
                }
                .onChange(of: selectedTab) {
                    withAnimation(.snappy) {
                        proxy.scrollTo("top", anchor: .top)
                    }
                }
            }

            if selectedTab == .overview {
                Button {
                    editingSubscription = nil
                    showingEditor = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 62, height: 62)
                        .background(Color.blue.gradient, in: Circle())
                        .shadow(color: .blue.opacity(0.28), radius: 20, y: 10)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 18)
                .padding(.bottom, 82)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }

            GlassTabBar(selection: $selectedTab)
        }
        .sheet(item: $editingSubscription) { subscription in
            SubscriptionEditor(subscription: subscription)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingEditor) {
            SubscriptionEditor(subscription: nil)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingMonthPicker) {
            MonthPickerSheet()
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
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
                    HStack(spacing: 5) {
                        Text(store.selectedMonth.label)
                            .font(.title2.weight(.black))
                        Image(systemName: "chevron.down")
                            .font(.subheadline.weight(.bold))
                    }
                }
                .buttonStyle(.plain)
            }

            Spacer()

            GlassIconButton(systemName: "bell") {}
        }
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

private struct GlassTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 8) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    withAnimation(.snappy) {
                        selection = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.symbolName)
                            .font(.system(size: 19, weight: .semibold))
                        Text(tab.rawValue)
                            .font(.caption2.weight(.bold))
                    }
                    .foregroundStyle(selection == tab ? .blue : .secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(selection == tab ? Color.blue.opacity(0.14) : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.32), lineWidth: 1)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
