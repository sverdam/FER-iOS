import Foundation
import Observation

enum PushTarget: Hashable {
    case post(documentId: String)
    case event(documentId: String)

    init?(userInfo: [AnyHashable: Any]) {
        if let id = Self.nonBlank(userInfo["eventId"]) {
            self = .event(documentId: id)
        } else if let id = Self.nonBlank(userInfo["postId"]) {
            self = .post(documentId: id)
        } else {
            return nil
        }
    }

    private static func nonBlank(_ value: Any?) -> String? {
        guard let text = value as? String, !text.isEmpty else { return nil }
        return text
    }
}

@MainActor
@Observable
final class PushRouter {
    static let shared = PushRouter()

    var pending: PushTarget?
}
