/*
import Foundation
import Observation

@Observable
class EventViewModel : ObservableObject {
    var events: [Event] = []
    init() {
        loadEvents()
    }
    func loadEvents() {
        events = [
            Event(
                id: 1,
                title: "Evento Increible para becados",
                description: "Los invitamos al primer Encuentro Comunidad FER Talento Sonorense ⭐️ \n Este es un evento exclusivo para becarios de nivel preparatoria y universidad. Acompáñanos y confirma tu asistencia para ser parte de este encuentro. 🙌 ",
                location: "Teatro COBACH",
                address: "COBACH Villa de Seris, Hermosillo",
                dateTime: Calendar.current.date(
                    from: DateComponents(year: 2026, month: 11, day: 25, hour: 14, minute: 30)
                    )!,
                endDateTime: Calendar.current.date(
                    from: DateComponents(year: 2026, month: 11, day: 25, hour: 16, minute: 00)
                    )!,
                cost: "Gratis",
                registerLink: "example.com",
                photo: "fer1",
                createdAt: Date(),
                updatedAt: Date(),
                audiences: ["Becados", "Aspirantes", "Otros"],
                levels: ["Preparatoria", "Universidad", "Maestría"]
            )
        ]
    }
    
    func toggleLike(eventId: Int) {
        guard let index = events.firstIndex(where: { $0.id == eventId }) else { return }
        events[index].hasLiked.toggle()
        events[index].likes = events[index].hasLiked ? 1 : 0
    }
}
*/

//parte de strapi tambien 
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
        guard !isLoading else { return }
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
