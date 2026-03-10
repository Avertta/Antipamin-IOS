import SwiftUI

struct WeightStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    @State private var kgValue: Double = 70
    @State private var useImperial: Bool = false

    private var displayText: String {
        useImperial ? "\(Int(kgValue * 2.205)) lbs" : "\(Int(kgValue)) kg"
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.weight.title"))
                        .font(AppFonts.display(30))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.weight.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                HStack {
                    Spacer()
                    Picker("", selection: $useImperial) {
                        Text("kg").tag(false)
                        Text("lbs").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 140)
                }

                VStack(spacing: 4) {
                    Text(displayText)
                        .font(AppFonts.display(60))
                        .foregroundColor(.shamePrimary)
                        .frame(maxWidth: .infinity)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3), value: kgValue)

                    Text(String(localized: "step.weight.norm.silence"))
                        .font(AppFonts.fine())
                        .foregroundColor(.shameSubtext.opacity(0.5))
                        .italic()
                }

                if useImperial {
                    LabelledSlider(
                        label: "lbs",
                        value: Binding(
                            get: { kgValue * 2.205 },
                            set: { kgValue = $0 / 2.205 }
                        ),
                        range: 66...660,
                        step: 1
                    ) { draft.weightKg = kgValue }
                } else {
                    LabelledSlider(label: "kg", value: $kgValue, range: 30...300, step: 0.5) {
                        draft.weightKg = kgValue
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)

            Spacer()

            Button(action: onNext) {
                Text(String(localized: "common.next"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .onAppear { kgValue = draft.weightKg }
    }
}
