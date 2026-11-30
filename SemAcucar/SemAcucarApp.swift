import SwiftUI
import Combine

@main
struct SemAcucarApp: App {
    @State private var store = SugarStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .tint(.kPinkDeep)
                // Vira a meia-noite com o app aberto → atualiza a contagem
                .onReceive(
                    NotificationCenter.default
                        .publisher(for: .NSCalendarDayChanged)
                        .receive(on: DispatchQueue.main)
                ) { _ in store.refreshDay() }
                // Abriu o app de novo → atualiza a contagem
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { store.refreshDay() }
                }
        }
    }
}

struct ContentView: View {
    @Environment(SugarStore.self) private var store

    var body: some View {
        Group {
            if store.startDate == nil {
                OnboardingView()
            } else {
                HomeView()
            }
        }
        .animation(.easeInOut, value: store.startDate == nil)
    }
}
