import SwiftUI

struct UsernameStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    @FocusState private var focused: Bool

    var body: some View {
        @Bindable var d = draft

        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(String(localized: "step.username.title"))
                            .font(AppFonts.display(30))
                            .foregroundColor(.shameText)

                        Text(String(localized: "step.username.subtitle"))
                            .font(AppFonts.caption())
                            .foregroundColor(.shameSubtext)
                    }

                    TextField(String(localized: "step.username.placeholder"), text: $d.username)
                        .font(AppFonts.headline(22))
                        .foregroundColor(.shameText)
                        .tint(.shamePrimary)
                        .padding(18)
                        .background(Color.shameCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(focused ? Color.shamePrimary : Color.shameCardAlt, lineWidth: 2)
                        )
                        .focused($focused)
                        .onChange(of: draft.username) { _, v in
                            if v.count > 20 { draft.username = String(v.prefix(20)) }
                        }

                    HStack {
                        Spacer()
                        Text("\(draft.username.count)/20")
                            .font(AppFonts.fine())
                            .foregroundColor(draft.username.count > 18 ? .shamePrimary : .shameSubtext)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }

            Spacer()

            Button {
                guard !draft.username.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                focused = false
                onNext()
            } label: {
                Text(String(localized: "common.next"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(draft.username.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1.0)
            .disabled(draft.username.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .onAppear { focused = true }
    }
}
