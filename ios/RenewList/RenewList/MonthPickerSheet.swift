import SwiftUI

struct MonthPickerSheet: View {
    @EnvironmentObject private var store: RenewListStore
    @Environment(\.dismiss) private var dismiss
    @State private var displayYear: Int = 2026

    private let months = Array(1...12)

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("账单月份")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .tracking(1.2)
                    Text("选择月份")
                        .font(.title2.weight(.black))
                }

                Spacer()

                GlassIconButton(systemName: "xmark") {
                    dismiss()
                }
            }

            HStack {
                GlassIconButton(systemName: "chevron.left") {
                    displayYear -= 1
                }

                Spacer()

                Text("\(displayYear) 年")
                    .font(.title3.weight(.black))

                Spacer()

                GlassIconButton(systemName: "chevron.right") {
                    displayYear += 1
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(months, id: \.self) { month in
                    Button {
                        store.selectedMonth = BillingMonth(year: displayYear, month: month)
                        dismiss()
                    } label: {
                        Text("\(month)月")
                            .font(.headline.weight(.black))
                            .foregroundStyle(isSelected(month) ? .white : .primary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(isSelected(month) ? Color.blue : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .background(AppBackground())
        .onAppear {
            displayYear = store.selectedMonth.year
        }
    }

    private func isSelected(_ month: Int) -> Bool {
        store.selectedMonth.year == displayYear && store.selectedMonth.month == month
    }
}
