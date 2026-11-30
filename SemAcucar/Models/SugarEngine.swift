import Foundation

/// Status visual de cada dia no calendário.
enum DayStatus {
    case beforeStart   // antes de começar o desafio
    case future        // ainda não chegou
    case clean         // dia sem açúcar ✅
    case today         // hoje, ainda sem açúcar (em andamento)
    case sugar         // comeu açúcar (não conta, mas não zera)
    case reset         // 2º açúcar na mesma semana → zerou a contagem
}

/// Resultado de marcar/desmarcar açúcar num dia.
enum MarkOutcome {
    case counted   // marcou, primeira vez na semana: dia não conta, sequência segue
    case reset     // marcou, segunda vez na semana: sequência zerou
    case removed   // desmarcou
}

struct StreakSummary {
    var currentStreak = 0
    var bestStreak = 0
    var totalCleanDays = 0
    /// Açúcares na semana atual desde o último reset (0 ou 1).
    var sugarThisWeek = 0
    /// Se a contagem já foi zerada na semana atual.
    var resetThisWeek = false
    /// Dias (chave yyyy-MM-dd) em que a contagem zerou.
    var resetDays: Set<String> = []
}

/// Toda a regra de negócio fica aqui, pura e derivada de (início + dias com açúcar).
/// Por ser derivada, desfazer uma marcação também desfaz um reset automaticamente.
struct SugarEngine {
    let calendar: Calendar

    func key(for date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    func date(fromKey key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    /// Regras:
    /// - Todo dia sem açúcar (incluindo hoje) soma +1 na sequência.
    /// - Dia com açúcar não soma, mas não zera.
    /// - 2º dia com açúcar na mesma semana (domingo→sábado) zera a sequência.
    ///   Depois de zerar, o contador semanal recomeça.
    func summary(start: Date, sugarDays: Set<String>, today: Date) -> StreakSummary {
        var s = StreakSummary()
        let startDay = calendar.startOfDay(for: start)
        let todayDay = calendar.startOfDay(for: today)
        guard startDay <= todayDay else { return s }

        var day = startDay
        var weekStart: Date?
        var weekCount = 0
        var resetInWeek = false

        while day <= todayDay {
            let ws = calendar.dateInterval(of: .weekOfYear, for: day)?.start
            if ws != weekStart {
                weekStart = ws
                weekCount = 0
                resetInWeek = false
            }

            let k = key(for: day)
            if sugarDays.contains(k) {
                weekCount += 1
                if weekCount >= 2 {
                    s.currentStreak = 0
                    weekCount = 0
                    resetInWeek = true
                    s.resetDays.insert(k)
                }
            } else {
                s.currentStreak += 1
                s.totalCleanDays += 1
                s.bestStreak = max(s.bestStreak, s.currentStreak)
            }

            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = calendar.startOfDay(for: next)
        }

        // A última iteração foi a semana de hoje.
        s.sugarThisWeek = weekCount
        s.resetThisWeek = resetInWeek
        return s
    }
}
