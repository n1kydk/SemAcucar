import SwiftUI
import Observation

@Observable
final class SugarStore {
    private enum Keys {
        static let name = "name"
        static let startKey = "startKey"
        static let sugarDays = "sugarDays"
    }

    let calendar: Calendar
    private let engine: SugarEngine
    private let defaults = UserDefaults.standard

    var name: String {
        didSet { defaults.set(name, forKey: Keys.name) }
    }

    /// Dia em que ela começou. `nil` = ainda não fez o onboarding.
    var startDate: Date? {
        didSet {
            if let startDate {
                defaults.set(engine.key(for: startDate), forKey: Keys.startKey)
            } else {
                defaults.removeObject(forKey: Keys.startKey)
            }
            recompute()
        }
    }

    private(set) var sugarDays: Set<String> {
        didSet {
            defaults.set(Array(sugarDays).sorted(), forKey: Keys.sugarDays)
            recompute()
        }
    }

    private(set) var now = Date()
    private(set) var summary = StreakSummary()

    init() {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "pt_BR")
        cal.timeZone = .current
        cal.firstWeekday = 1 // semana começa no domingo
        let eng = SugarEngine(calendar: cal)
        let ud = UserDefaults.standard
        calendar = cal
        engine = eng

        name = ud.string(forKey: Keys.name) ?? ""
        sugarDays = Set(ud.stringArray(forKey: Keys.sugarDays) ?? [])
        startDate = ud.string(forKey: Keys.startKey).flatMap { eng.date(fromKey: $0) }
        recompute()
    }

    // MARK: - Dia muda sozinho

    /// Chamado quando o app volta pro primeiro plano ou quando vira a meia-noite.
    func refreshDay() {
        now = Date()
        recompute()
    }

    private func recompute() {
        guard let startDate else {
            summary = StreakSummary()
            return
        }
        summary = engine.summary(start: startDate, sugarDays: sugarDays, today: now)
    }

    // MARK: - Consultas

    var today: Date { calendar.startOfDay(for: now) }

    var ateSugarToday: Bool { isSugar(today) }

    func isSugar(_ date: Date) -> Bool {
        sugarDays.contains(engine.key(for: date))
    }

    func isToday(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: now)
    }

    /// Pode marcar/desmarcar: entre o início e hoje.
    func isEditable(_ date: Date) -> Bool {
        guard let startDate else { return false }
        let d = calendar.startOfDay(for: date)
        return d >= calendar.startOfDay(for: startDate) && d <= today
    }

    func status(for date: Date) -> DayStatus {
        guard let startDate else { return .future }
        let d = calendar.startOfDay(for: date)
        if d < calendar.startOfDay(for: startDate) { return .beforeStart }
        if d > today { return .future }
        let k = engine.key(for: d)
        if summary.resetDays.contains(k) { return .reset }
        if sugarDays.contains(k) { return .sugar }
        return isToday(d) ? .today : .clean
    }

    // MARK: - Ações

    @discardableResult
    func toggleSugar(on date: Date) -> MarkOutcome {
        let k = engine.key(for: date)
        if sugarDays.contains(k) {
            sugarDays.remove(k)
            return .removed
        }
        sugarDays.insert(k)
        return summary.resetDays.contains(k) ? .reset : .counted
    }

    func startOver() {
        sugarDays = []
        startDate = today
    }
}
