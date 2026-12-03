import SwiftUI

struct AppFrame: View {
    @State private var viewModel = AboutYouViewModel()
    @StateObject private var postVM = PostVM()
    @StateObject private var eventVM = EventVM()
    @State private var selection: NavTab = .feed
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        if viewModel.welcomeCompleted {
            mainApp
        } else {
            WelcomeView { profile, level in
                viewModel.saveWelcome(profile: profile, level: level)
            }
        }
    }

    private var mainApp: some View {
        NavigationStack {
            VStack(spacing: 0) {
                FerHeader()

                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.background)
                    .safeAreaInset(edge: .bottom) {
                        NavBar(selection: $selection)
                    }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task { await postVM.refresh() }
        .task { await eventVM.refresh() }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active, viewModel.welcomeCompleted else { return }
            Task {
                await postVM.refresh()
                await eventVM.refresh()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch selection {
        case .feed:
            MainFeed(postVM: postVM, eventVM: eventVM, onlyFavorites: false, profile: userProfile)
        case .favorites:
            MainFeed(postVM: postVM, eventVM: eventVM, onlyFavorites: true, profile: userProfile)
        case .info:
            FaQ()
        case .settings:
            SettingsView(viewModel: viewModel, onDeletePhoneData: deletePhoneData)
        }
    }

    private var userProfile: UserProfile {
        UserProfile(audience: viewModel.profile.slug, level: viewModel.level.slug)
    }

    private func deletePhoneData() {
        postVM.clearLocalState()
        eventVM.clearLocalState()
        selection = .feed
        viewModel.reset()
    }
}

#Preview {
    AppFrame()
}
