import Foundation

enum NotificationTopics {
    static func topics(
        notices: Set<NoticeTopic>,
        audience: String,
        level: String
    ) -> Set<String> {
        Set(notices.map { notice in
            switch notice {
            case .eventosSociales:
                return "events-\(audience)-\(level)"
            case .convocatorias, .renovacion, .anuncios:
                return "posts-\(notice.slug)-\(audience)-\(level)"
            }
        })
    }
}
