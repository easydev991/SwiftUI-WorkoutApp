import SWDesignSystem
import SwiftUI

enum ImagePickerViews {}

extension ImagePickerViews {
    static func makeHeaderString(for count: Int) -> String {
        String.localizedStringWithFormat(
            NSLocalizedString("photoSectionHeader", comment: ""),
            count
        )
    }

    @ViewBuilder @MainActor
    static func makeSubtitleView(selectionLimit: Int, isEmpty: Bool) -> some View {
        let subtitle = if selectionLimit > 0 {
            if isEmpty {
                String(format: NSLocalizedString("Добавьте фото, максимум %lld", comment: ""), selectionLimit)
            } else {
                String(format: NSLocalizedString("Можно добавить ещё %lld", comment: ""), selectionLimit)
            }
        } else {
            NSLocalizedString("Добавлено максимальное количество фотографий", comment: "")
        }
        Text(subtitle)
            .font(.subheadline)
            .foregroundStyle(Color.swMainText)
            .multilineTextAlignment(.leading)
    }

    @MainActor
    static func makeGridView(
        items: [PickedImageView.Model],
        action: @escaping (_ index: Int, _ action: PickedImageView.Action) -> Void
    ) -> some View {
        LazyVGrid(
            columns: .init(
                repeating: .init(.flexible(minimum: 50), spacing: 11),
                count: 3
            ),
            spacing: 12
        ) {
            ForEach(Array(zip(items.indices, items)), id: \.0) { index, model in
                GeometryReader { geo in
                    PickedImageView(
                        model: model,
                        height: geo.size.width,
                        action: { action(index, $0) }
                    )
                }
                .aspectRatio(1, contentMode: .fit)
                .cornerRadius(8)
            }
        }
    }
}
