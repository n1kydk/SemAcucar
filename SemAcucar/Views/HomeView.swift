import SwiftUI

struct HomeView: View {
    @Environment(SugarStore.self) private var store
    @State private var notice: CuteNotice?
    @State private var showSettings = false

    var body: some View {
        ZStack {
            PolkaBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    CounterCard()
                    WeekStatusCard()
                    sugarSection
                    CalendarCard(onResult: handle)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }

            if let notice {
                CuteNoticeView(notice: notice) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { self.notice = nil }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
                .zIndex(1)
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.name.isEmpty ? "Oi, docinho 🎀" : "Oi, \(store.name) 🎀")
                    .font(.cute(28, .heavy))
                    .foregroundStyle(Color.kText)
                Text(todayText)
                    .font(.cute(15, .medium))
                    .foregroundStyle(Color.kTextSoft)
            }
            Spacer()
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.kPinkDeep)
                    .padding(12)
                    .background(Circle().fill(.white))
                    .shadow(color: Color.kPinkDeep.opacity(0.15), radius: 6, y: 3)
            }
        }
    }

    private var todayText: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "EEEE, d 'de' MMMM"
        return f.string(from: store.now).capitalized(with: Locale(identifier: "pt_BR"))
    }

    // MARK: - Botão "Comi açúcar"

    @ViewBuilder
    private var sugarSection: some View {
        if store.ateSugarToday {
            VStack(spacing: 10) {
                Text("🍬 Hoje não contou")
                    .font(.cute(18, .bold))
                    .foregroundStyle(Color.kRed)
                Text("Tudo bem! Amanhã é um novo dia pra somar 💗")
                    .font(.cute(14, .medium))
                    .foregroundStyle(Color.kTextSoft)
                    .multilineTextAlignment(.center)
                Button("Desfazer (marquei sem querer)") {
                    _ = withAnimation(.spring) { store.toggleSugar(on: store.today) }
                    Haptics.tap()
                }
                .font(.cute(14, .semibold))
                .foregroundStyle(Color.kPinkDeep)
                .padding(.top, 2)
            }
            .cuteCard()
        } else {
            Button {
                let result = withAnimation(.spring) { store.toggleSugar(on: store.today) }
                handle(result)
            } label: {
                Label("Comi açúcar", systemImage: "birthday.cake.fill")
            }
            .buttonStyle(CuteButtonStyle(fill: .kRed))
        }
    }

    // MARK: - Avisos

    private func handle(_ result: MarkOutcome) {
        switch result {
        case .counted:
            Haptics.warning()
            show(CuteNotice(
                emoji: "🍬",
                title: "Tudo bem, acontece!",
                message: "Esse dia não vai contar, mas a sua sequência continua 💗\n\nAtenção: se comer açúcar de novo nessa semana, a contagem zera.",
                tint: .kPinkDeep
            ))
        case .reset:
            Haptics.error()
            show(CuteNotice(
                emoji: "💔",
                title: "A contagem zerou",
                message: "Foi a 2ª vez nessa semana, então a sequência recomeçou do zero.\n\nAmanhã é um novo começo, você consegue! 🎀",
                tint: .kRed
            ))
        case .removed:
            Haptics.tap()
        }
    }

    private func show(_ n: CuteNotice) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { notice = n }
    }
}

#Preview {
    HomeView().environment(SugarStore())
}
