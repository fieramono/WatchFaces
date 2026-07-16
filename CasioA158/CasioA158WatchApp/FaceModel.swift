import Foundation
import SwiftUI
import WatchKit

// Configurable "complications": what each LCD slot of the face displays.

enum SlotContent: String, CaseIterable, Identifiable {
    case day       // día de la semana (como el original)
    case date      // día del mes (como el original)
    case battery   // % de batería del Apple Watch
    case timezone2 // hora en una segunda zona horaria
    case week      // número de semana ISO
    case none      // apagado

    var id: String { rawValue }

    var label: String {
        switch self {
        case .day: return "Día de la semana"
        case .date: return "Fecha (día del mes)"
        case .battery: return "Batería %"
        case .timezone2: return "Hora 2ª zona"
        case .week: return "Semana del año"
        case .none: return "Vacío"
        }
    }
}

enum DayLanguage: String, CaseIterable, Identifiable {
    case english, spanish
    var id: String { rawValue }
    var label: String { self == .english ? "Inglés (SU MO TU…)" : "Español (DO LU MA…)" }
}

struct FaceSettings: DynamicProperty {
    @AppStorage("use24h") var use24h = false
    @AppStorage("dayLanguage") var dayLanguage: DayLanguage = .english
    @AppStorage("slotCenter") var slotCenter: SlotContent = .day
    @AppStorage("slotRight") var slotRight: SlotContent = .date
    @AppStorage("tz2Offset") var tz2Offset = -6   // horas respecto a UTC
    @AppStorage("showSignal") var showSignal = true
    @AppStorage("showBell") var showBell = true
    @AppStorage("blinkColon") var blinkColon = true
}

enum SlotText {
    static let daysEN = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"]
    static let daysES = ["DO", "LU", "MA", "MI", "JU", "VI", "SA"]

    /// Two-character text for a slot at a given moment.
    static func text(for content: SlotContent, date: Date,
                     language: DayLanguage, tz2Offset: Int) -> String {
        let cal = Calendar.current
        switch content {
        case .day:
            let weekday = cal.component(.weekday, from: date) - 1
            let days = language == .english ? daysEN : daysES
            return days[weekday]
        case .date:
            return String(format: "%2d", cal.component(.day, from: date))
        case .battery:
            let device = WKInterfaceDevice.current()
            let level = device.batteryLevel
            guard level >= 0 else { return "--" }
            let pct = min(99, max(0, Int((level * 100).rounded())))
            return String(format: "%2d", pct)
        case .timezone2:
            var cal2 = Calendar(identifier: .gregorian)
            if let tz = TimeZone(secondsFromGMT: tz2Offset * 3600) {
                cal2.timeZone = tz
            }
            return String(format: "%02d", cal2.component(.hour, from: date))
        case .week:
            var iso = Calendar(identifier: .iso8601)
            iso.timeZone = cal.timeZone
            return String(format: "%2d", iso.component(.weekOfYear, from: date))
        case .none:
            return "  "
        }
    }
}
