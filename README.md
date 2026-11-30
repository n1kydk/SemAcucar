# Sem Açúcar 🎀

App iOS (SwiftUI, iOS 17+) pra acompanhar os dias sem açúcar.

## Regras
- Cada dia sem açúcar soma +1 sozinho (hoje já conta, a menos que ela marque "Comi açúcar").
- "Comi açúcar": o dia não conta, mas a sequência continua. Aparece um aviso de que mais um deslize na semana zera.
- 2º açúcar na mesma semana (domingo → sábado): a contagem zera e aparece o aviso 💔.
- Calendário: rosa = sem açúcar, vermelho = comeu, vermelho escuro com 💔 = dia em que zerou.
- Tocando num dia passado do calendário dá pra marcar/desmarcar (se ela esquecer ou marcar sem querer).
- Tudo é recalculado a partir de (data de início + dias com açúcar), então desfazer uma marcação desfaz o reset também.
- Os dados ficam no aparelho (UserDefaults).

## Rodar

### Opção A: XcodeGen (mais rápido)
```bash
brew install xcodegen
cd SemAcucar
xcodegen
open SemAcucar.xcodeproj
```

### Opção B: manual
1. Xcode → New Project → iOS App → nome `SemAcucar`, Interface SwiftUI, Storage None.
2. Apague o `ContentView.swift` e o `SemAcucarApp.swift` gerados.
3. Arraste as pastas `Models`, `Theme`, `Views` e o `SemAcucarApp.swift` pro projeto (marque "Copy items if needed").
4. Substitua o `Assets.xcassets` pelo daqui (tem o ícone).
5. Deployment target: iOS 17.

## Instalar no iPhone dela
1. Signing & Capabilities → Team → seu Apple ID.
2. Plugue o iPhone, ative o Modo Desenvolvedor (Ajustes → Privacidade e Segurança).
3. Selecione o iPhone e dê Run (⌘R).

Com Apple ID gratuito o app expira em 7 dias (é só rodar de novo pelo Xcode). Com a conta paga (US$ 99/ano) dura 1 ano, ou dá pra mandar via TestFlight.
