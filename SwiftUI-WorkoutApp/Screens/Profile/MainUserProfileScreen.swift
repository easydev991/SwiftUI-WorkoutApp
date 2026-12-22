import SWDesignSystem
import SwiftUI
import SWModels
import SWNetworkClient
import SWUtils

/// Экран с профилем главного пользователя
struct MainUserProfileScreen: View {
    @Environment(\.analyticsService) private var analytics
    @Environment(\.isNetworkConnected) private var isNetworkConnected
    @EnvironmentObject private var viewModel: ViewModel
    @EnvironmentObject private var defaults: DefaultsService
    @State private var showLogoutDialog = false
    @State private var showSearchUsersScreen = false

    var body: some View {
        NavigationStack {
            ZStack {
                if defaults.isAuthorized {
                    authorizedContentView
                        .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    IncognitoProfileView()
                }
            }
            .animation(.spring, value: defaults.isAuthorized)
            .background(Color.swBackground)
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task { await askForUserInfo() }
        .trackScreen(.profileMainUser)
    }
}

private extension MainUserProfileScreen {
    var authorizedContentView: some View {
        ScrollView {
            if let user = defaults.mainUserInfo {
                makeProfileContentView(for: user)
            }
        }
        .frame(maxWidth: .infinity)
        .background(Color.swBackground)
        .refreshable { await askForUserInfo(refresh: true) }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                searchUsersButtonView
            }
        }
    }

    func makeProfileContentView(for user: UserResponse) -> some View {
        VStack(spacing: 0) {
            ProfileViews.makeUserInfoView(for: user)
                .id(defaults.mainUserInfo?.avatarURL)
            editProfileButtonView
                .swBadge(user.badgeValue)
            VStack(spacing: 12) {
                ProfileViews.makeFriendsView(
                    for: user,
                    isMainUser: true,
                    friendRequestsCount: defaults.friendRequestsList.count
                )
                ProfileViews.makeUsedParksView(for: user)
                ProfileViews.makeAddedParksView(for: user)
                ProfileViews.makeJournalsView(for: user, isMainUser: true)
                blocklistButtonView
            }
            logoutButtonView
        }
        .padding(.horizontal)
    }

    var searchUsersButtonView: some View {
        Button {
            analytics.log(.userAction(action: .searchUsers))
            showSearchUsersScreen = true
        } label: {
            Icons.Regular.magnifyingglass.imageView
        }
        .tint(.accent)
        .accessibilityIdentifier("searchUsersButton")
        .sheet(isPresented: $showSearchUsersScreen) {
            NavigationStack {
                SearchUsersScreen()
            }
        }
    }

    var editProfileButtonView: some View {
        NavigationLink(destination: EditProfileScreen()) {
            Text("Изменить профиль")
        }
        .buttonStyle(SWButtonStyle(icon: .pencil, mode: .tinted, size: .large))
        .padding(.bottom, 24)
    }

    var blocklistButtonView: some View {
        ZStack {
            if !defaults.blocklistedUsers.isEmpty {
                NavigationLink(destination: BlockListScreen()) {
                    FormRowView(
                        title: "Черный список",
                        trailingContent: .textWithChevron(defaults.blocklistedUsersCountString)
                    )
                }
            }
        }
        .animation(.default, value: defaults.blocklistedUsers.isEmpty)
    }

    var logoutButtonView: some View {
        Button("Выйти") { showLogoutDialog = true }
            .foregroundStyle(Color.swSmallElements)
            .padding(.top, 36)
            .padding(.bottom, 20)
            .confirmationDialog(
                .init(Strings.Alert.logout),
                isPresented: $showLogoutDialog,
                titleVisibility: .visible
            ) {
                Button("Выйти", role: .destructive) {
                    analytics.log(.userAction(action: .logout))
                    defaults.triggerLogout()
                }
            }
    }

    func askForUserInfo(refresh: Bool = false) async {
        guard !SWAlert.shared.presentNoConnection(isNetworkConnected) else { return }
        do {
            try await viewModel.getUserProfile(refresh: refresh, defaults: defaults)
        } catch {
            SWAlert.shared.presentDefaultUIKit(error)
        }
    }
}

#if DEBUG
#Preview {
    MainUserProfileScreen()
        .environmentObject(MainUserProfileScreen.ViewModel())
        .environmentObject(DefaultsService(authHelper: MockAuthHelper()))
        .networkStatus(true)
}
#endif
