import SwiftUI

struct CounterCard: View {
    @Environment(SugarStore.self) private var store
    @State private var beat = false

    private var streak: Int { store.summary.currentStreak }

    var body: some View {
        VStack(spacing: 6) {
            Text("💗")
                .font(.system(size: 34))
                .scaleEffect(beat ? 1.12 : 0.95)
                .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: beat)
                .onAppear { beat = true }

            Text("\(streak)")
                .font(.cute(96, .heavy))
                .foregroundStyle(
                    LinearGradient(colors: [.kPink, .kPinkDeep], startPoint: .top, endPoint: .bottom)
                )
                .contentTransition(.numericText(value: Double(streak)))
                .animation(.spring, value: streak)

            Text(streak == 1 ? "dia sem açúcar" : "dias sem açúcar")
                .font(.cute(20, .bold))
                .foregroundStyle(Color.kText)

            Text(milestoneText)
                .font(.cute(14, .medium))
                .foregroundStyle(Color.kTextSoft)
                .multilineTextAlignment(.center)
                .padding(.top, 4)

            HStack(spacing: 10) {
                pill("🏆", "Recorde", store.summary.bestStreak)
                pill("🌸", "Total", store.summary.totalCleanDays)
            }
            .padding(.top, 10)
        }
        .padding(.vertical, 8)
        .cuteCard()
        .overlay(alignment: .topTrailing) {
            Text("🎀")
                .font(.system(size: 40))
                .rotationEffect(.degrees(18))
                .offset(x: 6, y: -14)
        }
    }

    private func pill(_ emoji: String, _ label: String, _ value: Int) -> some View {
        HStack(spacing: 6) {
            Text(emoji)
            Text("\(label): \(value)")
                .font(.cute(14, .bold))
                .foregroundStyle(Color.kPinkDeep)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Capsule().fill(Color.kBgTop))
    }

    private var milestoneText: String {
        let goals: [(Int, String)] = [
            (7, "1 semana"), (14, "2 semanas"), (30, "1 mês"),
            (60, "2 meses"), (100, "100 dias"), (180, "6 meses"), (365, "1 ano")
        ]
        if streak == 0 {
            return store.summary.resetThisWeek
                ? "Recomeço também é coragem ✨"
                : "Hoje começa uma nova sequência ✨"
        }
        if let hit = goals.first(where: { $0.0 == streak }) {
            return "🎉 \(hit.1) sem açúcar! Que orgulho!"
        }
        if let next = goals.first(where: { $0.0 > streak }) {
            let left = next.0 - streak
            return "Faltam \(left) \(left == 1 ? "dia" : "dias") pra \(next.1) 💪"
        }
        return "Você é imparável! 👑"
    }
}
