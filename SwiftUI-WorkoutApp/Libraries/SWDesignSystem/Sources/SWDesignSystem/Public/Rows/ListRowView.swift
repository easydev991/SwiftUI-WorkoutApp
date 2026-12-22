import SwiftUI

/// В фигме называется "Элемент списка"
public struct ListRowView: View {
    @Environment(\.isEnabled) private var isEnabled
    private let leadingContent: LeadingContent
    private let trailingContent: TrailingContent
    private let hint: String?

    /// Инициализирует `ListRowView`
    /// - Parameters:
    ///   - leadingContent: Контент слева
    ///   - trailingContent: Контент справа
    ///   - hint: Подсказка для отображения под основным контентом
    public init(
        leadingContent: LeadingContent,
        trailingContent: TrailingContent = .empty,
        hint: String? = nil
    ) {
        self.leadingContent = leadingContent
        self.trailingContent = trailingContent
        self.hint = hint
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 16) {
                leadingContent.contentView
                    .frame(maxWidth: .infinity, alignment: .leading)
                trailingContent.makeView(isEnabled: isEnabled)
                    .animation(.default, value: isEnabled)
            }
            .padding(.vertical, 10)
            if let hint {
                Text(hint)
                    .foregroundStyle(Color.swSmallElements)
                    .font(.callout)
            }
        }
    }
}

public extension ListRowView {
    /// Контент слева
    enum LeadingContent {
        /// Текст
        case text(String)
        /// Иконка с текстом
        case iconWithText(Icons.Regular, String)

        @ViewBuilder
        var contentView: some View {
            switch self {
            case let .text(text):
                makeTextView(with: .init(text))
            case let .iconWithText(iconName, text):
                HStack(spacing: 12) {
                    ListRowView.LeadingContent.makeIconView(with: iconName)
                    makeTextView(with: .init(text))
                }
            }
        }

        public static func makeIconView(with name: Icons.Regular) -> some View {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.swTintedButton)
                .frame(width: 34, height: 34)
                .overlay {
                    Image(systemName: name.rawValue)
                        .foregroundStyle(Color.swAccent)
                }
        }

        private func makeTextView(with text: LocalizedStringKey) -> some View {
            Text(text).foregroundStyle(Color.swMainText)
        }
    }

    /// Контент справа
    @MainActor
    enum TrailingContent {
        /// Пусто
        case empty
        /// Шеврон
        case chevron
        /// Текст
        case text(String)
        /// Текст с шевроном
        case textWithChevron(String)

        @ViewBuilder
        func makeView(isEnabled: Bool) -> some View {
            switch self {
            case .empty:
                EmptyView()
            case .chevron:
                if isEnabled {
                    ChevronView()
                }
            case let .text(text):
                if !text.isEmpty {
                    makeTextView(with: .init(text))
                }
            case let .textWithChevron(text):
                HStack(spacing: 12) {
                    if !text.isEmpty {
                        makeTextView(with: .init(text))
                    }
                    if isEnabled {
                        ChevronView()
                    }
                }
            }
        }

        private func makeTextView(with text: LocalizedStringKey) -> some View {
            Text(text).foregroundStyle(Color.swSmallElements)
        }
    }
}

#if DEBUG
#Preview {
    let models: [(left: ListRowView.LeadingContent, right: ListRowView.TrailingContent)] = [
        (.text("Текст"), .empty),
        (.text("Текст"), .chevron),
        (.text("Текст"), .text("подпись")),
        (.text("Текст"), .textWithChevron("подпись")),
        (.iconWithText(.signPost, "Text"), .empty),
        (.iconWithText(.signPost, "Text"), .chevron),
        (.iconWithText(.signPost, "Text"), .text("подпись")),
        (.iconWithText(.signPost, "Text"), .textWithChevron("подпись"))
    ]
    return ScrollView {
        LazyVStack(spacing: 12) {
            ForEach(Array(zip(models.indices, models)), id: \.0) { _, model in
                ListRowView(leadingContent: model.left, trailingContent: model.right)
                ListRowView(
                    leadingContent: model.left,
                    trailingContent: model.right,
                    hint: "Подсказка с дополнительной информацией для пользователя"
                )
            }
        }
        .padding(.horizontal)
    }
}
#endif
