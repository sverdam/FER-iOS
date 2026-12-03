import SwiftUI

struct AppFrame: View {
    @State private var viewModel = AboutYouViewModel()
    @StateObject private var postVM = PostVM()
    @StateObject private var eventVM = EventVM()
    @State private var selection: NavTab = .feed
    @State private var path: [PushTarget] = []
    @State private var pushRouter = PushRouter.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if viewModel.welcomeCompleted {
                mainApp
            } else {
                WelcomeView { profile, level in
                    viewModel.saveWelcome(profile: profile, level: level)
                    Task { await NotificationPermission.requestIfNotDetermined() }
                }
            }
        }
        .task(id: wantedTopics) {
            await TopicSubscriber.shared.sync(wantedTopics)
        }
    }

    private var wantedTopics: Set<String> {
        guard viewModel.welcomeCompleted else { return [] }
        return NotificationTopics.topics(
            notices: viewModel.notices,
            audience: viewModel.profile.slug,
            level: viewModel.level.slug
        )
    }

    private var mainApp: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                FerHeader()

                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.background)
                    .safeAreaInset(edge: .bottom) {
                        NavBar(selection: $selection)
                            .background(alignment: .bottom) {
                                LinearGradient(
                                    stops: [
                                        .init(color: AppTheme.background.opacity(0), location: 0.3),
                                        .init(color: AppTheme.background.opacity(0.85), location: 0.55),
                                        .init(color: AppTheme.background, location: 1)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .padding(.top, -80)
                                .ignoresSafeArea(edges: .bottom)
                                .allowsHitTesting(false)
                            }
                    }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: PushTarget.self) { target in
                PushDestination(target: target, postVM: postVM, eventVM: eventVM)
            }
        }
        .onChange(of: pushRouter.pending, initial: true) { _, target in
            guard let target else { return }
            selection = .feed
            path = [target]
            pushRouter.pending = nil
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
        path = []
        selection = .feed
        viewModel.reset()
    }
}

#Preview {
    AppFrame()
}
