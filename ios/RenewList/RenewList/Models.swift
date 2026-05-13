import Foundation
import SwiftUI

enum SubscriptionCategory: String, CaseIterable, Codable, Identifiable {
    case all = "全部"
    case video = "影音"
    case productivity = "效率"
    case learning = "学习"
    case cloud = "云服务"
    case life = "生活"

    var id: String { rawValue }
}

enum BillingCycle: String, CaseIterable, Codable, Identifiable {
    case monthly = "月付"
    case yearly = "年付"

    var id: String { rawValue }
}

enum AppTab: String, CaseIterable, Identifiable {
    case overview = "总览"
    case calendar = "日历"
    case insights = "洞察"
    case settings = "设置"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .overview:
            return "house"
        case .calendar:
            return "calendar"
        case .insights:
            return "chart.bar"
        case .settings:
            return "gearshape"
        }
    }
}

struct Subscription: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var category: SubscriptionCategory
    var cycle: BillingCycle
    var monthlyPrice: Decimal
    var renewalDay: Int
    var colorHex: String
    var isActive: Bool
    var reminderDaysBefore: Int

    init(
        id: UUID = UUID(),
        name: String,
        category: SubscriptionCategory,
        cycle: BillingCycle,
        monthlyPrice: Decimal,
        renewalDay: Int,
        colorHex: String,
        isActive: Bool = true,
        reminderDaysBefore: Int = 3
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.cycle = cycle
        self.monthlyPrice = monthlyPrice
        self.renewalDay = renewalDay
        self.colorHex = colorHex
        self.isActive = isActive
        self.reminderDaysBefore = reminderDaysBefore
    }

    static let samples: [Subscription] = [
        .init(name: "Netflix", category: .video, cycle: .monthly, monthlyPrice: 89, renewalDay: 16, colorHex: "E50914"),
        .init(name: "Notion AI", category: .productivity, cycle: .monthly, monthlyPrice: 74, renewalDay: 21, colorHex: "111827"),
        .init(name: "iCloud+", category: .cloud, cycle: .monthly, monthlyPrice: 21, renewalDay: 10, colorHex: "2563EB"),
        .init(name: "ChatGPT", category: .learning, cycle: .monthly, monthlyPrice: 145, renewalDay: 27, colorHex: "10A37F"),
        .init(name: "Keep", category: .life, cycle: .yearly, monthlyPrice: 18, renewalDay: 5, colorHex: "FF7A1A", isActive: false)
    ]
}

struct BillingMonth: Codable, Equatable {
    var year: Int
    var month: Int

    var label: String {
        "\(year) 年 \(month) 月"
    }

    static let current = BillingMonth(year: 2026, month: 5)
}

extension Decimal {
    var doubleValue: Double {
        NSDecimalNumber(decimal: self).doubleValue
    }
}

extension Color {
    init(hex: String) {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&int)

        let red: UInt64
        let green: UInt64
        let blue: UInt64

        switch sanitized.count {
        case 6:
            red = (int >> 16) & 0xFF
            green = (int >> 8) & 0xFF
            blue = int & 0xFF
        default:
            red = 37
            green = 99
            blue = 235
        }

        self.init(.sRGB, red: Double(red) / 255, green: Double(green) / 255, blue: Double(blue) / 255, opacity: 1)
    }
}
