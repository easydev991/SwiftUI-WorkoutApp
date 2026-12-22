import SwiftUI

/// Вьюшка с мероприятием (в списке мероприятий)
public struct EventRowView: View {
    private let imageURL: URL?
    private let title: String
    private let dateTimeText: String
    private let locationText: String?

    public init(
        imageURL: URL?,
        title: String,
        dateTimeText: String,
        locationText: String?
    ) {
        self.imageURL = imageURL
        self.title = title
        self.dateTimeText = dateTimeText
        self.locationText = locationText
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            leadingImageView
            VStack(alignment: .leading, spacing: 8) {
                eventTitleView
                eventDateTimeInfoView
                locationInfoView
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .insideCardBackground()
    }
}

private extension EventRowView {
    var leadingImageView: some View {
        CachedImage(url: imageURL, mode: .eventListItem)
    }

    var eventTitleView: some View {
        Text(title)
            .foregroundStyle(Color.swMainText)
            .font(.headline)
            .lineLimit(2)
            .multilineTextAlignment(.leading)
    }

    var eventDateTimeInfoView: some View {
        HStack(spacing: 6) {
            SystemImageWithFrame(Icons.Regular.clock.rawValue, isCircle: false)
            Text(dateTimeText)
                .foregroundStyle(Color.swSmallElements)
                .font(.subheadline)
                .lineLimit(1)
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    @ViewBuilder
    var locationInfoView: some View {
        if let locationText {
            HStack(spacing: 6) {
                SystemImageWithFrame(Icons.Regular.location.rawValue)
                Text(locationText)
                    .foregroundStyle(Color.swSmallElements)
                    .font(.subheadline)
                    .lineLimit(1)
            }
        }
    }
}

#if DEBUG
#Preview {
    EventRowView(
        imageURL: nil,
        title: "Открытая воскресная тренировка #3 в 2023 году (участники)",
        dateTimeText: "22 янв, 12:00",
        locationText: "Россия, Москва"
    )
    .padding(.horizontal)
}
#endif
