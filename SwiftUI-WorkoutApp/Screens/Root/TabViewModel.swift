import SWDesignSystem
import SwiftUI

final class TabViewModel: ObservableObject {
    @Published var selectedTab = Tab.map

    func selectTab(_ tab: Tab) {
        selectedTab = tab
    }
}

extension TabViewModel {
    enum Tab: Int, Hashable, CaseIterable {
        case map = 0, events, messages, profile, more

        private var accessibilityId: String {
            switch self {
            case .map: "map"
            case .events: "events"
            case .messages: "messages"
            case .profile: "profile"
            case .more: "more"
            }
        }

        private var title: LocalizedStringKey {
            switch self {
            case .map:
                "Площадки"
            case .events:
                "Мероприятия"
            case .messages:
                "Сообщения"
            case .profile:
                "Профиль"
            case .more:
                "Ещё"
            }
        }

        @ViewBuilder
        private var iconView: some View {
            switch self {
            case .map:
                Image.parkTabIcon
            case .events:
                Icons.Tabbar.events.imageView
            case .messages:
                Icons.Tabbar.messages.imageView
            case .profile:
                Icons.Tabbar.profile.imageView
            case .more:
                Icons.Tabbar.settings.imageView
            }
        }

        var tabItemLabelView: some View {
            Label(
                title: { Text(title) },
                icon: { iconView }
            )
            .environment(\.symbolVariants, .none)
            .accessibilityIdentifier(accessibilityId)
        }

        @MainActor @ViewBuilder
        var screenView: some View {
            switch self {
            case .map:
                ParksMapScreen()
            case .events:
                EventsListScreen()
            case .messages:
                DialogsListScreen()
            case .profile:
                MainUserProfileScreen()
            case .more:
                MoreScreen()
            }
        }
    }
}
