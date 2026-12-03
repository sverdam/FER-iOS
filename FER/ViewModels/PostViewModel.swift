import Foundation
import Combine

@MainActor
final class PostVM: ObservableObject {
    @Published private(set) var posts: [Post] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?

    private let api = PostsAPI()
    private let store = LocalStateStore()
    private var likedIds = LocalStateStore().getIds(LocalStateStore.likedPosts)

    var likedPosts: [Post] { posts.filter { $0.hasLiked } }

    func refresh() async {
        let task = Task { @MainActor in
            await self.loadPosts()
        }
        await task.value
    }

    private func loadPosts() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await api.getPosts()
            var newPosts = (response.data ?? []).compactMap { $0.toModel() }

            for i in newPosts.indices {
                let liked = likedIds.contains(newPosts[i].id)
                newPosts[i].hasLiked = liked
                newPosts[i].likes = liked ? 1 : 0
            }
            posts = newPosts
        } catch is CancellationError {
        } catch let urlError as URLError where urlError.code == .cancelled {
        } catch {
            print("PostVM: error al cargar posts: \(error)")
            self.error = "No se pudieron cargar las publicaciones."
        }
    }

    func clearLocalState() {
        likedIds = []
        store.saveIds(LocalStateStore.likedPosts, likedIds)

        for i in posts.indices {
            posts[i].hasLiked = false
            posts[i].likes = 0
        }
    }

    func toggleLike(postId: Int) {
        if likedIds.contains(postId) {
            likedIds.remove(postId)
        } else {
            likedIds.insert(postId)
        }
        store.saveIds(LocalStateStore.likedPosts, likedIds)

        guard let i = posts.firstIndex(where: { $0.id == postId }) else { return }
        posts[i].hasLiked = likedIds.contains(postId)
        posts[i].likes = posts[i].hasLiked ? 1 : 0
    }
}
