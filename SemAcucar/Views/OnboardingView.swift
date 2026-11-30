import SwiftUI

struct OnboardingView: View {
    @Environment(SugarStore.self) private var store
    @State private var name = ""
    @State private var start = Date()

    var body: some View {
        ZStack {
            PolkaBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Text("🎀")
                        .font(.system(size: 90))
                        .padding(.top, 50)

                    VStack(spacing: 8) {
                        Text("Diário sem açúcar")
                            .font(.cute(32, .heavy))
                            .foregroundStyle(Color.kText)
                        Text("Um dia de cada vez, com muito carinho 💗")
                            .font(.cute(16, .medium))
                            .foregroundStyle(Color.kTextSoft)
                            .multilineTextAlignment(.center)
                    }

                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Como posso te chamar?")
                                .font(.cute(15, .bold))
                                .foregroundStyle(Color.kText)
                            TextField("Seu nome ou apelido", text: $name)
                                .font(.cute(17, .medium))
                                .padding(14)
                                .background(RoundedRectangle(cornerRadius: 16).fill(Color.kBgBottom))
                                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.kPinkSoft, lineWidth: 2))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Desde quando você está sem açúcar?")
                                .font(.cute(15, .bold))
                                .foregroundStyle(Color.kText)
                            DatePicker("", selection: $start, in: ...Date(), displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .environment(\.locale, Locale(identifier: "pt_BR"))
                        }

                        RulesView()
                    }
                    .cuteCard()

                    Button("Começar 💗") {
                        store.name = name.trimmingCharacters(in: .whitespaces)
                        store.startDate = start
                        Haptics.success()
                    }
                    .buttonStyle(CuteButtonStyle())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

struct RulesView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Como funciona")
                .font(.cute(15, .bold))
                .foregroundStyle(Color.kText)
            rule("🌸", "Cada dia sem açúcar soma +1 automaticamente.")
            rule("🍬", "Comeu açúcar? O dia não conta, mas a sequência continua.")
            rule("💔", "Comeu 2 vezes na mesma semana? Aí a contagem zera.")
        }
    }

    private func rule(_ emoji: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(emoji)
            Text(text)
                .font(.cute(14, .medium))
                .foregroundStyle(Color.kTextSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
