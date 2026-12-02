import SwiftUI

struct AboutYouView: View {
    var viewModel: AboutYouViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    choiceSection(title: "Nivel Educativo") {
                        ForEach(EducationLevel.allCases) { level in
                            AboutYouChoiceRow(
                                title: level.rawValue,
                                isOn: viewModel.level == level
                            ) {
                                viewModel.onLevelSelected(level)
                            }
                        }
                    }

                    choiceSection(title: "Perfil") {
                        ForEach(ScholarshipProfile.allCases) { profile in
                            AboutYouChoiceRow(
                                title: profile.rawValue,
                                isOn: viewModel.profile == profile
                            ) {
                                viewModel.onProfileSelected(profile)
                            }
                        }
                    }

                    choiceSection(title: "Notificaciones") {
                        ForEach(NoticeTopic.allCases) { topic in
                            AboutYouChoiceRow(
                                title: topic.rawValue,
                                isOn: viewModel.isNoticeOn(topic)
                            ) {
                                viewModel.toggleNotice(topic)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 22)
                .padding(.bottom, 28)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(spacing: 2) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.semibold))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Atrás")

            Text("Sobre ti")
                .font(.title2.bold())

            Spacer()
        }
        .foregroundStyle(.white)
        .padding(.trailing, 16)
        .background(AppTheme.accentBlue.ignoresSafeArea(edges: .top))
    }

    private func choiceSection<Rows: View>(
        title: String,
        @ViewBuilder rows: () -> Rows
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.bottom, 6)

            Rectangle()
                .fill(Color.primary.opacity(0.28))
                .frame(height: 1)

            rows()
        }
    }
}

private struct AboutYouChoiceRow: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(title)
                    .font(.body)
                    .foregroundStyle(AppTheme.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 12)
                AboutYouMark(isOn: isOn)
            }
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

private struct AboutYouMark: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            if isOn {
                Circle()
                    .strokeBorder(AppTheme.accentBlue, lineWidth: 2.5)
                Circle()
                    .fill(AppTheme.accentBlue)
                    .padding(6)
            } else {
                Circle()
                    .fill(AppTheme.choiceOff)
            }
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}

#Preview {
    NavigationStack {
        AboutYouView(viewModel: AboutYouViewModel())
    }
}
