import SwiftUI

struct SettingsView: View {
    @Environment(SugarStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            Form {
                Section("Você") {
                    TextField("Nome ou apelido", text: $store.name)
                }

                Section {
                    DatePicker(
                        "Comecei em",
                        selection: Binding(
                            get: { store.startDate ?? Date() },
                            set: { store.startDate = $0 }
                        ),
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .environment(\.locale, Locale(identifier: "pt_BR"))
                } header: {
                    Text("Desafio")
                } footer: {
                    Text("Você também pode tocar em qualquer dia do calendário pra marcar ou desmarcar açúcar.")
                }

                Section {
                    RulesView()
                        .padding(.vertical, 4)
                }

                Section {
                    Button("Recomeçar do zero", role: .destructive) {
                        confirmReset = true
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.kBgBottom)
            .navigationTitle("Ajustes 🎀")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Pronto") { dismiss() }
                        .font(.cute(17, .bold))
                }
            }
            .confirmationDialog(
                "Apagar todo o histórico e começar hoje?",
                isPresented: $confirmReset,
                titleVisibility: .visible
            ) {
                Button("Recomeçar", role: .destructive) {
                    store.startOver()
                    dismiss()
                }
                Button("Cancelar", role: .cancel) {}
            }
        }
    }
}
