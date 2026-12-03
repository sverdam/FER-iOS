import SwiftUI

/// Shared layout for the post and event detail screens.
/// - The image and the action buttons (ContentActionButtons) stay fixed.
/// - The white sheet scrolls up and stops just below the buttons;
///   if there is more content, it keeps scrolling inside the sheet.
struct DetailLayout<Content: View>: View {
    let thumbnail: String?
    let shareText: String
    let hasLiked: Bool
    let onLike: () -> Void
    @ViewBuilder let content: () -> Content

    // Must match ContentActionButtons: height 320, buttons 44pt tall at .padding(.top, 56)
    private let headerHeight: CGFloat = 320
    private let buttonsBottom: CGFloat = 56 + 44
    private let cardOverlap: CGFloat = 40
    private let gapBelowButtons: CGFloat = 12

    var body: some View {
        let clipTop = buttonsBottom + gapBelowButtons          // where the sheet stops
        let spacerHeight = headerHeight - cardOverlap - clipTop // distance to the sheet's resting spot

        ZStack(alignment: .top) {
            AppTheme.background
                .ignoresSafeArea()

            // Fixed: image + back / share / like buttons
            ContentActionButtons(
                thumbnail: thumbnail,
                shareText: shareText,
                hasLiked: hasLiked,
                onLike: onLike
            )

            // Scrolling area starts below the buttons
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        // Transparent gap so the image shows through until the sheet starts
                        Color.clear
                            .frame(height: spacerHeight)

                        VStack(alignment: .leading, spacing: 12) {
                            content()
                        }
                        .padding(24)
                        .padding(.bottom, proxy.safeAreaInsets.bottom)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: proxy.size.height - spacerHeight,
                            alignment: .topLeading
                        )
                        .background(
                            AppTheme.surface,
                            in: UnevenRoundedRectangle(
                                topLeadingRadius: 40,
                                topTrailingRadius: 40
                            )
                        )
                        .foregroundStyle(AppTheme.textPrimary)
                    }
                }
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 40,
                        topTrailingRadius: 40
                    )
                )
            }
            .padding(.top, clipTop)
            .ignoresSafeArea(edges: .bottom)
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}
