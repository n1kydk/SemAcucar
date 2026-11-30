import SwiftUI

struct CuteNotice: Identifiable {
    let id = UUID()
    let emoji: String
    let title: String
    let message: String
    let tint: Color
}

/// Pop-up fofo usado nos avisos de "comi açúcar" e "contagem zerou".
struct CuteNoticeView: View {
    let notice: CuteNotice
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.kText.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)

            VStack(spacing: 14) {
                Text(notice.emoji)
                    .font(.system(size: 64))
                Text(notice.title)
                    .font(.cute(24, .heavy))
                    .foregroundStyle(notice.tint)
                    .multilineTextAlignment(.center)
                Text(notice.message)
                    .font(.cute(16, .medium))
                    .foregroundStyle(Color.kText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Entendi 💗", action: onClose)
                    .buttonStyle(CuteButtonStyle(fill: notice.tint))
                    .padding(.top, 6)
            }
            .padding(26)
            .background(
                RoundedRectangle(cornerRadius: 32, style: .continuous).fill(.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .strokeBorder(Color.kPinkSoft, lineWidth: 3)
            )
            .overlay(alignment: .top) {
                Text("🎀").font(.system(size: 44)).offset(y: -26)
            }
            .padding(.horizontal, 32)
        }
    }
}
