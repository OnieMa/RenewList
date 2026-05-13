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

            List {
                Section {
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
                            .frame(width: 46, height: 46)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name)
                                    .font(.headline)
                                Text(item.isActive ? "\(item.category.rawValue) · \(item.cycle.rawValue)" : "已暂停，不计入本月预算")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(RenewListFormatters.yuan(item.monthlyPrice))
                                .font(.headline.weight(.semibold))
                                .monospacedDigit()
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
            .scrollDisabled(true)
            .frame(height: CGFloat(max(store.renewalSchedule.count, 1)) * 78 + 66)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}
