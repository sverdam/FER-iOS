import Foundation

struct Event: Identifiable {
    let id: Int
    var documentId: String? = nil
    let title: String
    let description: String
    let location: String
    var address: String?
    let dateTime: Date
    var endDateTime: Date?
    let cost: String
    let registerLink: String
    var likes: Int = 0
    var hasLiked: Bool = false
    var isInterested: Bool = false
    var peopleInterested: Int = 0
    let photo: String
    let createdAt: Date
    var updatedAt: Date?
    let audiences: Set<String>
    let levels: Set<String>
}
