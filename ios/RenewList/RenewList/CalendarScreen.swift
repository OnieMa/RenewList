import SwiftUI

struct CalendarScreen: View {
    @EnvironmentObject private var store: RenewListStore

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("续费日历")
                    .font(.title3.weight(.black))
                Spacer()
                Text("按日期排序")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            ForEach(store.renewalSchedule) { item in
                HStack(spacing: 12) {
                    VStack(spacing: 0) {
                        Text("\(store.selectedMonth.month)月")
                            .font(.caption2.weight(.black))
                        Text("\(item.renewalDay)")
                            .font(.title3.weight(.black))
                            .monospacedDigit()
                    }
                    .foregroundStyle(.blue)
                    .frame(width: 54, height: 54)
                    .background(.blue.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.name)
                            .font(.headline.weight(.black))
                        Text(item.isActive ? "\(item.category.rawValue) · \(item.cycle.rawValue)" : "已暂停，不计入本月预算")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(RenewListFormatters.yuan(item.monthlyPrice))
                        .font(.headline.weight(.black))
                        .monospacedDigit()
                }
                .padding(12)
                .glassCard(radius: 18)
            }
        }
    }
}
