import Foundation

enum NoticeTopic: String, CaseIterable, Identifiable {
    case convocatorias = "Convocatorias"
    case renovacion = "Renovación"
    case eventosSociales = "Eventos sociales"
    case anuncios = "Anuncios"

    var id: Self { self }

    var slug: String {
        switch self {
        case .convocatorias: return "convocatorias"
        case .renovacion: return "renovacion"
        case .eventosSociales: return "eventos-sociales"
        case .anuncios: return "anuncios"
        }
    }
}
