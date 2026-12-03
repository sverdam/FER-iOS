import Foundation
import FirebaseCore
import FirebaseMessaging

protocol TopicMessaging: Sendable {
    func subscribe(to topic: String) async throws
    func unsubscribe(from topic: String) async throws
}

struct FirebaseTopicMessaging: TopicMessaging {
    struct NotConfigured: Error {}

    func subscribe(to topic: String) async throws {
        guard FirebaseApp.app() != nil else { throw NotConfigured() }
        try await Messaging.messaging().subscribe(toTopic: topic)
    }

    func unsubscribe(from topic: String) async throws {
        guard FirebaseApp.app() != nil else { throw NotConfigured() }
        try await Messaging.messaging().unsubscribe(fromTopic: topic)
    }
}

actor TopicSubscriber {
    static let shared = TopicSubscriber(messaging: FirebaseTopicMessaging())

    static let storageKey = "push_topics"

    private let messaging: TopicMessaging
    private let defaults: UserDefaults
    private var wanted: Set<String>?

    init(messaging: TopicMessaging, defaults: UserDefaults = .standard) {
        self.messaging = messaging
        self.defaults = defaults
    }

    var subscribed: Set<String> {
        Set(defaults.stringArray(forKey: Self.storageKey) ?? [])
    }

    func sync(_ topics: Set<String>) async {
        wanted = topics
        await apply()
    }

    func resync() async {
        await apply()
    }

    private func apply() async {
        guard let wanted else { return }
        var current = subscribed

        for topic in current.subtracting(wanted).sorted() {
            do {
                try await messaging.unsubscribe(from: topic)
                current.remove(topic)
            } catch {
                print("TopicSubscriber: no se pudo cancelar \(topic): \(error)")
            }
        }

        for topic in wanted.subtracting(current).sorted() {
            do {
                try await messaging.subscribe(to: topic)
                current.insert(topic)
            } catch {
                print("TopicSubscriber: no se pudo suscribir a \(topic): \(error)")
            }
        }

        defaults.set(current.sorted(), forKey: Self.storageKey)
    }
}
