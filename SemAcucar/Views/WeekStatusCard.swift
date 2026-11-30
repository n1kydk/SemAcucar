import SwiftUI

struct WeekStatusCard: View {
    @Environment(SugarStore.self) private var store

    private var count: Int { store.summary.sugarThisWeek }

    var body: some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                ForEach(0..<2, id: \.self) { i in
                    ZStack {
                        Circle()
                            .fill(i < count ? Color.kRed : Color.kBgTop)
                            .frame(width: 40, height: 40)
                        Text(i < count ? "🍬" : "💗")
                            .font(.system(size: 18))
                    }
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Essa semana")
                    .font(.cute(13, .bold))
                    .foregroundStyle(Color.kTextSoft)
                    .textCase(.uppercase)
                Text(message)
                    .font(.cute(15, .semibold))
                    .foregroundStyle(count == 1 ? Color.kRed : Color.kText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .cuteCard()
    }

    private var message: String {
        if count == 1 {
            return "1 deslize. Mais um e a contagem zera ⚠️"
        }
        if store.summary.resetThisWeek {
            return "A contagem zerou essa semana. Bora recomeçar! 🎀"
        }
        return "Nenhum deslize! A semana renova no domingo ✨"
    }
}
