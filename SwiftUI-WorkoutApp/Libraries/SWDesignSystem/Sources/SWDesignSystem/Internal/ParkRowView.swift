import SwiftUI

/// Вьюшка с площадкой (в списке площадок)
struct ParkRowView: View {
    private let imageURL: URL?
    private let title: String
    private let address: String?
    private let usersTrainHereText: String

    init(
        imageURL: URL?,
        title: String,
        address: String?,
        usersTrainHereText: String
    ) {
        self.imageURL = imageURL
        self.title = title
        self.address = address
        self.usersTrainHereText = usersTrainHereText
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            leadingImageView
            VStack(alignment: .leading, spacing: 6) {
                parkTitleView
                    .padding(.bottom, 2)
                addressView
                participantsInfoView
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .insideCardBackground()
    }
}

private extension ParkRowView {
    var leadingImageView: some View {
        CachedImage(url: imageURL, mode: .parkListItem)
    }

    var parkTitleView: some View {
        Text(title)
            .foregroundStyle(Color.swMainText)
            .font(.headline)
            .lineLimit(2)
            .multilineTextAlignment(.leading)
    }

    @ViewBuilder
    var addressView: some View {
        if let address {
            HStack(spacing: 6) {
                SystemImageWithFrame(Icons.Regular.location.rawValue)
                makeSubtitleView(with: address)
            }
        }
    }

    var participantsInfoView: some View {
        HStack(spacing: 6) {
            SystemImageWithFrame(Icons.Regular.person.rawValue)
            makeSubtitleView(with: usersTrainHereText)
        }
    }

    func makeSubtitleView(with text: String) -> some View {
        Text(text)
            .foregroundStyle(Color.swSmallElements)
            .font(.subheadline)
            .multilineTextAlignment(.leading)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 12) {
        Button {
            print("tap!")
        } label: {
            ParkRowView(
                imageURL: URL(string: "https://workout.su/uploads/userfiles/измайлово.jpg"),
                title: "N° 3 Легендарная / Средняя",
                address: "м. Партизанская, улица 2-я Советская",
                usersTrainHereText: "Тренируются 5 человек"
            )
        }
        ParkRowView(
            imageURL: URL(string: "https://workout.su/uploads/userfiles/измайлово.jpg"),
            title: "N° 3 Легендарная / Средняя",
            address: nil,
            usersTrainHereText: "Тренируются 5 человек"
        )
        ParkRowView(
            imageURL: URL(string: "https://workout.su/uploads/userfiles/измайлово.jpg"),
            title: "N° 3 Легендарная / Средняя",
            address: " ",
            usersTrainHereText: "Тренируются 5 человек"
        )
        ParkRowView(
            imageURL: URL(string: "https://workout.su/uploads/userfiles/измайлово.jpg"),
            title: "N° 3 Легендарная / Средняя",
            address: "м. Партизанская, улица 2-я Советская",
            usersTrainHereText: "Здесь пока никто не тренируется"
        )
    }
    .padding(.horizontal)
}
#endif
