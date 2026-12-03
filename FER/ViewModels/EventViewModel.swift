import Foundation
import Combine

@MainActor
final class EventVM: ObservableObject {
    @Published private(set) var events: [Event] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?

    private let api = EventsAPI()
    private let store = LocalStateStore()
    private var likedIds = LocalStateStore().getIds(LocalStateStore.likedEvents)
    private var interestedIds = LocalStateStore().getIds(LocalStateStore.interestedEvents)

    var likedEvents: [Event] { events.filter { $0.hasLiked } }

    func refresh() async {
        let task = Task { @MainActor in
            await self.loadEvents()
        }
        await task.value
    }

    private func loadEvents() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await api.getEvents()
            var newEvents = (response.data ?? []).compactMap { $0.toModel() }

            for i in newEvents.indices {
                let liked = likedIds.contains(newEvents[i].id)
                let interested = interestedIds.contains(newEvents[i].id)
                newEvents[i].hasLiked = liked
                newEvents[i].likes = liked ? 1 : 0
                newEvents[i].isInterested = interested
                newEvents[i].peopleInterested = interested ? 1 : 0
            }
            events = newEvents
        } catch is CancellationError {
        } catch let urlError as URLError where urlError.code == .cancelled {
        } catch {
            print("EventVM: error al cargar eventos: \(error)")
            self.error = "No se pudieron cargar los eventos."
        }
    }

    func clearLocalState() {
        likedIds = []
        interestedIds = []
        store.saveIds(LocalStateStore.likedEvents, likedIds)
        store.saveIds(LocalStateStore.interestedEvents, interestedIds)

        for i in events.indices {
            events[i].hasLiked = false
            events[i].likes = 0
            events[i].isInterested = false
            events[i].peopleInterested = 0
        }
    }

    func toggleLike(eventId: Int) {
        if likedIds.contains(eventId) {
            likedIds.remove(eventId)
        } else {
            likedIds.insert(eventId)
        }
        store.saveIds(LocalStateStore.likedEvents, likedIds)

        guard let i = events.firstIndex(where: { $0.id == eventId }) else { return }
        events[i].hasLiked = likedIds.contains(eventId)
        events[i].likes = events[i].hasLiked ? 1 : 0
    }

    func toggleInterest(eventId: Int) {
        if interestedIds.contains(eventId) {
            interestedIds.remove(eventId)
        } else {
            interestedIds.insert(eventId)
        }
        store.saveIds(LocalStateStore.interestedEvents, interestedIds)

        guard let i = events.firstIndex(where: { $0.id == eventId }) else { return }
        events[i].isInterested = interestedIds.contains(eventId)
        events[i].peopleInterested = events[i].isInterested ? 1 : 0
    }
}
