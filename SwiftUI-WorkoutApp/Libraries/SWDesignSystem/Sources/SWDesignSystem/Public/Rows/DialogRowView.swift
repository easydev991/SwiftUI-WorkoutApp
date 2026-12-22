import SwiftUI

public struct DialogRowView: View {
    private let model: Model

    public init(model: Model) {
        self.model = model
    }

    public var body: some View {
        HStack(spacing: 12) {
            leadingImageView
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 12) {
                    authorNameView
                    dateTextView
                }
                HStack(spacing: 12) {
                    messageView
                    BadgeView(value: model.unreadCount)
                }
            }
            .lineLimit(1)
        }
    }
}

public extension DialogRowView {
    struct Model {
        let avatarURL: URL?
        let authorName: String
        let dateText: String
        let messageText: String
        let unreadCount: Int

        public init(
            avatarURL: URL?,
            authorName: String,
            dateText: String,
            messageText: String,
            unreadCount: Int
        ) {
            self.avatarURL = avatarURL
            self.authorName = authorName
            self.dateText = dateText
            self.messageText = messageText
            self.unreadCount = unreadCount
        }
    }
}

private extension DialogRowView {
    var leadingImageView: some View {
        CachedImage(url: model.avatarURL, mode: .userListItem)
            .borderedCircleClipShape()
    }

    var authorNameView: some View {
        Text(model.authorName)
            .foregroundStyle(Color.swMainText)
            .font(.headline)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    var dateTextView: some View {
        Text(model.dateText)
            .foregroundStyle(Color.swSmallElements)
            .font(.footnote.weight(.medium))
    }

    var messageView: some View {
        Text(model.messageText)
            .font(.subheadline)
            .foregroundStyle(Color.swSmallElements)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
#Preview("Все прочитаны") {
    DialogRowView(
        model: .init(
            avatarURL: .init(string: "https://workout.su/uploads/avatars/2019/10/2019-10-07-01-10-08-yow.jpg")!,
            authorName: "angryswan732",
            dateText: "12:30",
            messageText: "Привет)) Давай в 18:30?",
            unreadCount: 0
        )
    )
    .padding(.horizontal)
}

#Preview("3 непрочитанных") {
    DialogRowView(
        model: .init(
            avatarURL: .init(string: "https://workout.su/uploads/avatars/2019/10/2019-10-07-01-10-08-yow.jpg")!,
            authorName: "angryswan732",
            dateText: "12:30",
            messageText: "Привет)) Давай в 18:30?",
            unreadCount: 3
        )
    )
    .padding(.horizontal)
}
#endif
