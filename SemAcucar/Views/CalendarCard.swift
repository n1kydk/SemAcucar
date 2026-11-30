import SwiftUI

struct CalendarCard: View {
    @Environment(SugarStore.self) private var store
    var onResult: (MarkOutcome) -> Void

    @State private var displayedMonth = Date()
    @State private var selectedDay: Date?

    private var cal: Calendar { store.calendar }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        VStack(spacing: 14) {
            monthHeader

            HStack(spacing: 6) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, s in
                    Text(s)
                        .font(.cute(13, .bold))
                        .foregroundStyle(Color.kTextSoft)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                    if let date {
                        DayCell(
                            day: cal.component(.day, from: date),
                            status: store.status(for: date),
                            isToday: store.isToday(date)
                        )
                        .onTapGesture {
                            guard store.isEditable(date) else { return }
                            Haptics.tap()
                            selectedDay = date
                        }
                    } else {
                        Color.clear.aspectRatio(1, contentMode: .fit)
                    }
                }
            }

            legend
        }
        .cuteCard()
        .confirmationDialog(
            dialogTitle,
            isPresented: Binding(get: { selectedDay != nil }, set: { if !$0 { selectedDay = nil } }),
            titleVisibility: .visible,
            presenting: selectedDay
        ) { day in
            if store.isSugar(day) {
                Button("Desmarcar (não comi açúcar)") { toggle(day) }
            } else {
                Button("Comi açúcar nesse dia 🍬", role: .destructive) { toggle(day) }
            }
            Button("Cancelar", role: .cancel) {}
        }
    }

    private func toggle(_ day: Date) {
        let result = withAnimation(.spring) { store.toggleSugar(on: day) }
        onResult(result)
    }

    // MARK: - Header do mês

    private var monthHeader: some View {
        HStack {
            arrow("chevron.left", -1)
            Spacer()
            Text(monthTitle)
                .font(.cute(19, .heavy))
                .foregroundStyle(Color.kText)
            Spacer()
            arrow("chevron.right", 1)
        }
    }

    private func arrow(_ icon: String, _ delta: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                displayedMonth = cal.date(byAdding: .month, value: delta, to: displayedMonth) ?? displayedMonth
            }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.kPinkDeep)
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color.kBgTop))
        }
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "LLLL 'de' yyyy"
        return f.string(from: displayedMonth).capitalized(with: Locale(identifier: "pt_BR"))
    }

    private var dialogTitle: String {
        guard let selectedDay else { return "" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "d 'de' MMMM"
        return f.string(from: selectedDay)
    }

    // MARK: - Grade

    private var weekdaySymbols: [String] {
        let symbols = cal.veryShortStandaloneWeekdaySymbols // D S T Q Q S S
        let shift = cal.firstWeekday - 1
        return Array(symbols[shift...] + symbols[..<shift])
    }

    private var cells: [Date?] {
        guard
            let interval = cal.dateInterval(of: .month, for: displayedMonth),
            let range = cal.range(of: .day, in: .month, for: displayedMonth)
        else { return [] }

        let first = interval.start
        let weekday = cal.component(.weekday, from: first)
        let leading = (weekday - cal.firstWeekday + 7) % 7

        var result: [Date?] = Array(repeating: nil, count: leading)
        for d in range {
            result.append(cal.date(byAdding: .day, value: d - 1, to: first))
        }
        return result
    }

    // MARK: - Legenda

    private var legend: some View {
        HStack(spacing: 14) {
            legendItem(.kPinkClean, "Sem açúcar")
            legendItem(.kRed, "Comeu")
            legendItem(.kRedDeep, "Zerou 💔")
        }
        .padding(.top, 4)
    }

    private func legendItem(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 12, height: 12)
            Text(text)
                .font(.cute(12, .semibold))
                .foregroundStyle(Color.kTextSoft)
        }
    }
}

struct DayCell: View {
    let day: Int
    let status: DayStatus
    let isToday: Bool

    var body: some View {
        ZStack {
            Circle().fill(fill)

            if status == .clean {
                Image(systemName: "heart.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.white.opacity(0.35))
            }

            Text("\(day)")
                .font(.cute(15, isToday ? .heavy : .semibold))
                .foregroundStyle(textColor)
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay(
            Circle().strokeBorder(Color.kPinkDeep, lineWidth: isToday ? 2.5 : 0)
        )
        .overlay(alignment: .topTrailing) {
            if status == .reset {
                Text("💔").font(.system(size: 11)).offset(x: 2, y: -2)
            }
        }
        .animation(.spring(response: 0.3), value: status)
    }

    private var fill: Color {
        switch status {
        case .clean: return .kPinkClean
        case .today: return .kPinkSoft
        case .sugar: return .kRed
        case .reset: return .kRedDeep
        case .beforeStart, .future: return .clear
        }
    }

    private var textColor: Color {
        switch status {
        case .sugar, .reset: return .white
        case .clean, .today: return .kText
        case .beforeStart, .future: return .kTextSoft.opacity(0.5)
        }
    }
}
