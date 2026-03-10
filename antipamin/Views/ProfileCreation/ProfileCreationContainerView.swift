import SwiftUI
import SwiftData

struct ProfileCreationContainerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    @State private var step: Int = 0
    @State private var direction: Int = 1
    private let totalSteps: Int = 18

    var body: some View {
        @Bindable var draft = appState.draft

        ZStack {
            AppColors.gradient.ignoresSafeArea()

            VStack(spacing: 0) {
                if step > 0 {
                    HStack(spacing: 16) {
                        Button { goBack() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.shameText)
                                .frame(width: 36, height: 36)
                                .background(Color.shameCard)
                                .clipShape(Circle())
                        }
                        ShameProgressBar(current: step, total: totalSteps)
                        Text("\(step)/\(totalSteps)")
                            .font(AppFonts.fine())
                            .foregroundColor(.shameSubtext)
                            .frame(width: 36)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 56)
                    .padding(.bottom, 8)
                }

                if step < 18 {
                    Text(String(localized: "profile.header"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.top, step == 0 ? 60 : 8)

                    HStack {
                        Spacer()
                        NormView(mood: normMoodForStep(step), scale: 1.4)
                            .frame(width: 112, height: 126)
                            .padding(.trailing, 32)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: step)
                    }
                }

                stepView
                    .transition(
                        direction > 0
                        ? .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                          )
                        : .asymmetric(
                            insertion: .move(edge: .leading).combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)
                          )
                    )
                    .id(step)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: step)
            }
        }
    }

    @ViewBuilder
    private var stepView: some View {
        let draft = appState.draft
        switch step {
        case 0:  UsernameStepView(draft: draft)              { advance() }
        case 1:  AgeStepView(draft: draft)                   { advance() }
        case 2:  GenderStepView(draft: draft)                { advance() }
        case 3:  HeightStepView(draft: draft)                { advance() }
        case 4:  WeightStepView(draft: draft)                { advance() }
        case 5:  OccupationStepView(draft: draft)            { advance() }
        case 6:  RelationshipStepView(draft: draft)          { advance() }
        case 7:  ActivityStepView(draft: draft)              { advance() }
        case 8:  GoalStepView                                { advance() }
        case 9:  NotificationIntensityStepView(draft: draft) { advance() }
        case 10...17:
            PsychQuestionView(
                questionIndex: step - 10,
                draft: draft,
                onNext: { advance() }
            )
        case 18:
            ArchetypeResultView(draft: draft) { completeProfile() }
        default:
            EmptyView()
        }
    }

    private func normMoodForStep(_ s: Int) -> NormMood {
        switch s {
        case 0:       return .idle
        case 1:       return .judging
        case 2:       return .idle
        case 3, 4:    return .idle
        case 5:       return .disappointed
        case 6:       return .judging
        case 7:       return .shrug
        case 8:       return .idle
        case 9:       return .shrug
        case 10...17: return .judging
        default:      return .idle
        }
    }

    private func advance() {
        direction = 1
        withAnimation { step += 1 }
    }

    private func goBack() {
        guard step > 0 else { return }
        direction = -1
        withAnimation { step -= 1 }
    }

    private func completeProfile() {
        guard let profile = profiles.first else { return }
        appState.draft.apply(to: profile)
        try? context.save()
        NotificationService.shared.scheduleNotifications(for: profile)
    }
}
