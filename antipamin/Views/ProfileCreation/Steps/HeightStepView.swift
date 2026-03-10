import SwiftUI

struct HeightStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    @State private var useImperial: Bool = false
    @State private var cmValue: Double = 170
    @State private var feetValue: Double = 5
    @State private var inchesValue: Double = 7

    private var displayText: String {
        useImperial ? "\(Int(feetValue))'\(Int(inchesValue))\"" : "\(Int(cmValue)) cm"
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.height.title"))
                        .font(AppFonts.display(30))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.height.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                HStack {
                    Spacer()
                    Picker("", selection: $useImperial) {
                        Text("cm").tag(false)
                        Text("ft/in").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 160)
                    .onChange(of: useImperial) { _, _ in syncDraftHeight() }
                }

                Text(displayText)
                    .font(AppFonts.display(60))
                    .foregroundColor(.shamePrimary)
                    .frame(maxWidth: .infinity)
                    .contentTransition(.numericText())

                if useImperial {
                    LabelledSlider(label: "Feet", value: $feetValue, range: 3...8, step: 1) { syncDraftHeight() }
                    LabelledSlider(label: "Inches", value: $inchesValue, range: 0...11, step: 1) { syncDraftHeight() }
                } else {
                    LabelledSlider(label: "cm", value: $cmValue, range: 100...220, step: 1) { syncDraftHeight() }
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
        .onAppear {
            cmValue = draft.heightCm
            let totalInches = cmValue / 2.54
            feetValue = floor(totalInches / 12)
            inchesValue = totalInches.truncatingRemainder(dividingBy: 12).rounded()
        }
    }

    private func syncDraftHeight() {
        draft.heightImperial = useImperial
        draft.heightCm = useImperial ? (feetValue * 12 + inchesValue) * 2.54 : cmValue
    }
}

struct LabelledSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
                .tracking(1.5)
            Slider(value: $value, in: range, step: step)
                .tint(.shamePrimary)
                .onChange(of: value) { _, _ in onChange() }
        }
    }
}
