import SwiftUI
import UIKit

@main
struct FERApp: App {
    var body: some Scene {
        WindowGroup {
            AppFrame()
                .modifier(AppearanceApplier())
                .modifier(TextSizeApplier())
        }
    }
}

private struct AppearanceApplier: ViewModifier {
    @AppStorage("appearance") private var appearance: AppearanceMode = .system

    func body(content: Self.Content) -> some View {
        content
            .onAppear { apply(appearance) }
            .onChange(of: appearance) { _, newValue in apply(newValue) }
    }

    private func apply(_ mode: AppearanceMode) {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .forEach { $0.overrideUserInterfaceStyle = mode.userInterfaceStyle }
    }
}

private struct TextSizeApplier: ViewModifier {
    @AppStorage("textSize") private var textSize: TextSizeOption = .normal
    @Environment(\.dynamicTypeSize) private var systemTextSize

    func body(content: Self.Content) -> some View {
        content.dynamicTypeSize(textSize.applied(to: systemTextSize))
    }
}
