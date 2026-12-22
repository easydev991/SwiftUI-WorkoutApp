import SWDesignSystem
import SwiftUI
import SWModels
import SWNetworkClient
import SWUtils

/// Экран для поиска других пользователей
struct SearchUsersScreen: View {
    @Environment(\.analyticsService) private var analytics
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isNetworkConnected) private var isNetworkConnected
    @EnvironmentObject private var defaults: DefaultsService
    @State private var messagingModel = MessagingModel()
    @State private var users = [UserResponse]()
    @State private var isLoading = false
    @State private var query = ""
    @State private var searchTask: Task<Void, Never>?
    @State private var sendMessageTask: Task<Void, Never>?
    var mode = Mode.regular

    var body: some View {
        ScrollView {
            SectionView(header: "Результаты поиска", mode: .regular) {
                LazyVStack(spacing: 12) {
                    ForEach(users) { model in
                        makeListItemView(for: model)
                            .disabled(model.id == defaults.mainUserInfo?.id)
                            .accessibilityIdentifier("UserViewCell")
                    }
                }
            }
            .padding([.top, .horizontal])
        }
        .opacity(users.isEmpty ? 0 : 1)
        .searchable(
            text: $query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: Text("Имя пользователя на английском")
        )
        .onSubmit(of: .search, performSearch)
        .loadingOverlay(if: isLoading)
        .background(Color.swBackground)
        .navigationBarBackButtonHidden(mode == .chat)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                CloseButton(mode: .text) { dismiss() }
            }
        }
        .sheet(
            item: $messagingModel.recipient,
            onDismiss: { endMessaging() },
            content: makeMessageSheetView
        )
        .onDisappear(perform: cancelTasks)
        .navigationTitle("Поиск пользователей")
        .navigationBarTitleDisplayMode(.inline)
        .trackScreen(.searchUsers)
    }
}

extension SearchUsersScreen {
    enum Mode {
        /// Обычный режим с возможностью перехода в профиль найденного пользователя
        case regular
        /// При нажатии на найденного пользователя открываем окно для отправки сообщения
        case chat
    }
}

private extension SearchUsersScreen {
    @ViewBuilder
    func makeListItemView(for model: UserResponse) -> some View {
        switch mode {
        case .regular:
            NavigationLink(destination: UserDetailsScreen(for: model)) {
                makeUserRowView(with: model)
            }
        case .chat:
            Button {
                messagingModel.recipient = model
            } label: {
                makeUserRowView(with: model)
            }
        }
    }

    func makeUserRowView(with model: UserResponse) -> some View {
        UserRowView(
            mode: .regular(
                .init(
                    imageURL: model.avatarURL,
                    name: model.userName ?? "",
                    address: SWAddress(model.countryId, model.cityId)?.address ?? ""
                )
            )
        )
    }

    func makeMessageSheetView(for recipient: UserResponse) -> some View {
        SendMessageScreen(
            header: .init(recipient.messageFor),
            text: $messagingModel.message,
            isLoading: messagingModel.isLoading,
            isSendButtonDisabled: !messagingModel.canSendMessage,
            sendAction: { sendMessage(to: recipient.id) }
        )
    }

    func sendMessage(to userId: Int) {
        analytics.log(.userAction(action: .sendMessage))
        messagingModel.isLoading = true
        sendMessageTask = Task {
            do {
                #if DEBUG
                let client: MessagesClient = Constants.isUITest
                    ? MockSWClient(instantResponse: true)
                    : SWClient(with: defaults.authHelper)
                #else
                let client: MessagesClient = SWClient(with: defaults.authHelper)
                #endif
                try await client.sendMessage(messagingModel.message, to: userId)
                endMessaging()
            } catch {
                analytics.log(.appError(kind: .sendMessageFailed, error: error))
                SWAlert.shared.presentDefaultUIKit(error)
            }
            messagingModel.isLoading = false
        }
    }

    func endMessaging(isSuccess: Bool = true) {
        if isSuccess {
            messagingModel.message = ""
            messagingModel.recipient = nil
        }
    }

    func performSearch() {
        analytics.log(.userAction(action: .searchUsers))
        guard !SWAlert.shared.presentNoConnection(isNetworkConnected) else { return }
        isLoading = true
        searchTask = Task {
            do {
                #if DEBUG
                let client: FriendsClient = Constants.isUITest
                    ? MockSWClient(instantResponse: true)
                    : SWClient(with: defaults.authHelper)
                #else
                let client: FriendsClient = SWClient(with: defaults.authHelper)
                #endif
                let foundUsers = try await client
                    .findUsers(with: query.withoutSpaces)
                users = foundUsers
                if foundUsers.isEmpty {
                    SWAlert.shared.presentDefaultUIKit(message: Strings.Alert.userNotFound)
                }
            } catch {
                analytics.log(.appError(kind: .searchUsersFailed, error: error))
                SWAlert.shared.presentDefaultUIKit(error)
            }
            isLoading = false
        }
    }

    func cancelTasks() {
        [searchTask, sendMessageTask].forEach { $0?.cancel() }
    }
}

#if DEBUG
#Preview {
    SearchUsersScreen()
        .environmentObject(DefaultsService(authHelper: MockAuthHelper()))
}
#endif
