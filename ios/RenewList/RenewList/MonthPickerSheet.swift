import SwiftUI

struct MonthPickerOverlay: View {
    @EnvironmentObject private var store: RenewListStore
    @Binding var isPresented: Bool
    @State private var displayYear: Int = 2026

    private let months = Array(1...12)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.28)
                .ignoresSafeArea()
                .onTapGesture {
                    close()
                }

            VStack(spacing: 18) {
                Capsule()
                    .fill(.secondary.opacity(0.35))
                    .frame(width: 42, height: 5)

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
                        close()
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
                        if isSelected(month) {
                            monthButton(month)
                                .buttonStyle(.borderedProminent)
                        } else {
                            monthButton(month)
                                .buttonStyle(.bordered)
                        }
                    }
                }
            }
            .padding(18)
            .padding(.bottom, 8)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(.white.opacity(0.24), lineWidth: 1)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
        }
        .onAppear {
            displayYear = store.selectedMonth.year
        }
    }

    private func close() {
        withAnimation(.snappy) {
            isPresented = false
        }
    }

    private func monthButton(_ month: Int) -> some View {
        Button {
            store.selectedMonth = BillingMonth(year: displayYear, month: month)
            close()
        } label: {
            Text("\(month)月")
                .font(.headline.weight(.black))
                .frame(maxWidth: .infinity)
                .frame(height: 46)
        }
        .buttonBorderShape(.roundedRectangle(radius: 14))
        .controlSize(.large)
    }

    private func isSelected(_ month: Int) -> Bool {
        store.selectedMonth.year == displayYear && store.selectedMonth.month == month
    }
}
