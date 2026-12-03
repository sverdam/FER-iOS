import SwiftUI

struct MainFeed: View {
    @ObservedObject var postVM: PostVM
    @ObservedObject var eventVM: EventVM
    let onlyFavorites: Bool
    var profile: UserProfile = UserProfile()

    @State private var searchText = ""

    enum FeedItem: Identifiable {
        case post(Post)
        case event(Event)

        var id: String {
            switch self {
            case .post(let post): return "post-\(post.id)"
            case .event(let event): return "event-\(event.id)"
            }
        }

        var createdAt: Date {
            switch self {
            case .post(let post): return post.createdAt
            case .event(let event): return event.createdAt
            }
        }
    }

    private var filteredFeed: [FeedItem] {
        let posts = onlyFavorites ? postVM.likedPosts : postVM.posts
        let events = onlyFavorites ? eventVM.likedEvents : eventVM.events

        let combined: [FeedItem] = posts.map { .post($0) }
            + events.map { .event($0) }

        let forProfile = combined.filter { item in
            switch item {
            case .post(let post):
                return matchesProfile(audiences: post.audiences, levels: post.levels, profile: profile)
            case .event(let event):
                return matchesProfile(audiences: event.audiences, levels: event.levels, profile: profile)
            }
        }

        let filtered = searchText.isEmpty
            ? forProfile
            : forProfile.filter { item in
                switch item {
                case .post(let post):
                    return (post.title ?? "").localizedCaseInsensitiveContains(searchText) ||
                           (post.description ?? "").localizedCaseInsensitiveContains(searchText)
                case .event(let event):
                    return event.title.localizedCaseInsensitiveContains(searchText) ||
                           event.description.localizedCaseInsensitiveContains(searchText)
                }
            }

        return filtered.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if onlyFavorites {
                    Text("Mis Likes")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                searchBar

                if postVM.isLoading || eventVM.isLoading {
                    ProgressView("Cargando...")
                        .padding(.top, 20)
                } else if let message = postVM.error ?? eventVM.error {
                    VStack(spacing: 12) {
                        Text(message)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                        Button("Reintentar") {
                            Task { await reload() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.top, 20)
                } else if filteredFeed.isEmpty {
                    Text(onlyFavorites && searchText.isEmpty
                         ? "Aún no has dado like a nada"
                         : "Sin resultados para “\(searchText)”")
                        .foregroundStyle(.secondary)
                        .padding(.top, 40)
                }

                ForEach(filteredFeed) { item in
                    feedRow(for: item)
                }
            }
            .padding(16)
        }
        .refreshable {
            await reload()
        }
        .toolbarBackground(AppTheme.headerBlue, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func reload() async {
        await postVM.refresh()
        await eventVM.refresh()
    }

    @ViewBuilder
    private func feedRow(for item: FeedItem) -> some View {
        switch item {
        case .post(let post):
            NavigationLink {
                PublicacionDetalle(viewModel: postVM, postId: post.id)
            } label: {
                ContentCard(content: .post(post)) {
                    postVM.toggleLike(postId: post.id)
                }
            }
            .buttonStyle(.plain)

        case .event(let event):
            NavigationLink {
                EventDetail(viewModel: eventVM, initialEvent: event)
            } label: {
                ContentCard(content: .event(event)) {
                    eventVM.toggleLike(eventId: event.id)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.title3)
                .foregroundStyle(.secondary)
            TextField("Buscar en publicaciones...", text: $searchText)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(AppTheme.surface, in: Capsule())
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }
}

#Preview {
    NavigationStack {
        MainFeed(postVM: PostVM(), eventVM: EventVM(), onlyFavorites: false)
    }
}
