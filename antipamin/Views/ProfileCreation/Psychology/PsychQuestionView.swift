import SwiftUI

struct PsychQuestion {
    let prompt: String
    let type: QuestionType

    enum QuestionType {
        case likert
        case multiChoice([String])
    }
}

let psychQuestions: [PsychQuestion] = [
    .init(prompt: "When I get a notification, I check my phone...",
          type: .multiChoice(["Immediately, no question", "Within a minute", "Eventually", "Only if it vibrates twice"])),
    .init(prompt: "The last thing I do before sleeping is...",
          type: .likert),
    .init(prompt: "I open social media apps because...",
          type: .multiChoice(["I'm bored", "I'm procrastinating", "I have nothing better to do", "I'm \"just checking\""])),
    .init(prompt: "How guilty do you feel after a long phone session?",
          type: .likert),
    .init(prompt: "I take my phone to the bathroom...",
          type: .multiChoice(["Always", "Usually", "Only for long visits", "I'm concerned you asked this"])),
    .init(prompt: "How often do you compare your life to what you see online?",
          type: .likert),
    .init(prompt: "When someone calls instead of texting, I feel...",
          type: .multiChoice(["Attacked", "Confused", "Mildly annoyed", "Fine, I'm not a coward"])),
    .init(prompt: "How present are you during meals with others?",
          type: .likert),
]

struct PsychQuestionView: View {
    let questionIndex: Int
    let draft: ProfileDraft
    let onNext: () -> Void

    var body: some View {
        let q = psychQuestions[min(questionIndex, psychQuestions.count - 1)]

        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Question \(questionIndex + 1) of \(psychQuestions.count)")
                            .font(AppFonts.fine())
                            .foregroundColor(.shameSubtext)
                            .tracking(1.5)
                        Text(q.prompt)
                            .font(AppFonts.headline(22))
                            .foregroundColor(.shameText)
                    }

                    switch q.type {
                    case .likert:
                        LikertScale(
                            value: Binding(
                                get: { draft.psychAnswers[safe: questionIndex] ?? 3 },
                                set: { draft.psychAnswers[safe: questionIndex] = $0 }
                            )
                        )
                    case .multiChoice(let options):
                        VStack(spacing: 10) {
                            ForEach(Array(options.enumerated()), id: \.offset) { idx, opt in
                                SelectionChip(
                                    title: opt,
                                    isSelected: (draft.psychAnswers[safe: questionIndex] ?? 0) == idx
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        draft.psychAnswers[safe: questionIndex] = idx
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }

            Spacer()

            Button(action: onNext) {
                Text(String(localized: "common.next"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        get { indices.contains(index) ? self[index] : nil }
        set {
            guard indices.contains(index), let v = newValue else { return }
            self[index] = v
        }
    }
}
