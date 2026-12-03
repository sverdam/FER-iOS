import SwiftUI

struct PushDestination: View {
    let target: PushTarget
    @ObservedObject var postVM: PostVM
    @ObservedObject var eventVM: EventVM

    @Environment(\.dismiss) private var dismiss
    @State private var didRefresh = false

    var body: some View {
        Group {
            switch target {
            case .post(let documentId):
                if let post = postVM.posts.first(where: { $0.documentId == documentId }) {
                    PublicacionDetalle(viewModel: postVM, postId: post.id)
                } else {
                    placeholder(
                        loading: !didRefresh || postVM.isLoading,
                        message: "No se encontró la publicación"
                    )
                }
            case .event(let documentId):
                if let event = eventVM.events.first(where: { $0.documentId == documentId }) {
                    EventDetail(viewModel: eventVM, initialEvent: event)
                } else {
                    placeholder(
                        loading: !didRefresh || eventVM.isLoading,
                        message: "No se encontró el evento"
                    )
                }
            }
        }
        .task(id: target) { await refreshIfMissing() }
    }

    private func refreshIfMissing() async {
        switch target {
        case .post(let documentId):
            if !postVM.posts.contains(where: { $0.documentId == documentId }) {
                await postVM.refresh()
            }
        case .event(let documentId):
            if !eventVM.events.contains(where: { $0.documentId == documentId }) {
                await eventVM.refresh()
            }
        }
        didRefresh = true
    }

    @ViewBuilder
    private func placeholder(loading: Bool, message: String) -> some View {
        if loading {
            ProgressView("Cargando...")
        } else {
            VStack(spacing: 16) {
                Text(message)
                    .foregroundStyle(.secondary)
                Button("Regresar") { dismiss() }
            }
        }
    }
}
