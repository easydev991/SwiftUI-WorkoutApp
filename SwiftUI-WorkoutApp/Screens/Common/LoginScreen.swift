import SWDesignSystem
import SwiftUI
import SWKeychain
import SWModels
import SWNetworkClient
import SWUtils

/// Экран для авторизации / восстановления пароля
struct LoginScreen: View {
    @Environment(\.analyticsService) private var analytics
    @EnvironmentObject private var defaults: DefaultsService
    @Environment(\.isNetworkConnected) private var isNetworkConnected
    @State private var isLoading = false
    @State private var credentials = LoginCredentials()
    @State private var resetErrorMessage = ""
    @State private var loginErrorMessage = ""
    @State private var loginTask: Task<Void, Never>?
    @State private var resetPasswordTask: Task<Void, Never>?
    @FocusState private var focus: FocusableField?

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                loginFieldView
                passwordFieldView
            }
            Spacer()
            VStack(spacing: 12) {
                loginButtonView
                forgotPasswordButtonView
            }
        }
        .padding(.top, 22)
        .padding([.horizontal, .bottom])
        .loadingOverlay(if: isLoading)
        .interactiveDismissDisabled(isLoading)
        .background(Color.swBackground)
        .onChange(of: credentials) { _ in clearErrorMessages() }
        .onDisappear(perform: cancelTasks)
        .trackScreen(.login)
    }
}

private extension LoginScreen {
    enum FocusableField: Hashable {
        case username, password
    }

    var isError: Bool {
        !loginErrorMessage.isEmpty || !resetErrorMessage.isEmpty
    }

    var canLogIn: Bool {
        credentials.canLogIn(isError: isError)
    }

    var loginFieldView: some View {
        SWTextField(
            placeholder: "Логин или email",
            text: $credentials.login,
            isFocused: focus == .username,
            errorState: isError ? .message(resetErrorMessage) : nil
        )
        .focused($focus, equals: .username)
        .task {
            guard focus == nil else { return }
            try? await Task.sleep(nanoseconds: 500_000_000)
            focus = .username
        }
        .accessibilityIdentifier("loginField")
    }

    var passwordFieldView: some View {
        SWTextField(
            placeholder: "Пароль",
            text: $credentials.password,
            isSecure: true,
            isFocused: focus == .password,
            errorState: !loginErrorMessage.isEmpty ? .message(loginErrorMessage) : nil
        )
        .focused($focus, equals: .password)
        .onSubmit(loginAction)
        .accessibilityIdentifier("passwordField")
    }

    var loginButtonView: some View {
        Button("Войти", action: loginAction)
            .buttonStyle(SWButtonStyle(mode: .filled, size: .large))
            .disabled(!canLogIn)
            .accessibilityIdentifier("loginButton")
    }

    var forgotPasswordButtonView: some View {
        Button("Восстановить пароль", action: forgotPasswordAction)
            .tint(.swMainText)
    }

    func loginAction() {
        analytics.log(.userAction(action: .login))
        guard !isLoading, !SWAlert.shared.presentNoConnection(isNetworkConnected) else { return }
        focus = nil
        isLoading = true
        loginTask = Task {
            do {
                #if DEBUG
                let client: AuthClient & ProfileClient = Constants.isUITest
                    ? MockSWClient(instantResponse: true)
                    : SWClient(with: defaults.authHelper)
                #else
                let client: AuthClient & ProfileClient = SWClient(with: defaults.authHelper)
                #endif
                let model = AuthData(login: credentials.login, password: credentials.password)
                let userId = try await client.logIn(with: model.token)
                defaults.saveAuthData(model)
                let result = try await client.getSocialUpdates(userId: userId)
                try defaults.saveFriendsIds(result.friends.map(\.id))
                try defaults.saveFriendRequests(result.friendRequests)
                try defaults.saveBlocklist(result.blacklist)
                try defaults.saveUserInfo(result.user)
            } catch ClientError.noConnection {
                analytics.log(.appError(kind: .loginFailed, error: ClientError.noConnection))
                SWAlert.shared.presentNoConnection(true)
            } catch {
                analytics.log(.appError(kind: .loginFailed, error: error))
                loginErrorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func forgotPasswordAction() {
        analytics.log(.userAction(action: .resetPassword))
        guard credentials.canRestorePassword else {
            SWAlert.shared.presentDefaultUIKit(
                message: Strings.Alert.forgotPassword,
                completion: { focus = .username }
            )
            return
        }
        guard !SWAlert.shared.presentNoConnection(isNetworkConnected) else { return }
        clearErrorMessages()
        focus = nil
        isLoading = true
        resetPasswordTask = Task {
            do {
                #if DEBUG
                let client: AuthClient = Constants.isUITest
                    ? MockSWClient(instantResponse: true)
                    : SWClient(with: defaults.authHelper)
                #else
                let client: AuthClient = SWClient(with: defaults.authHelper)
                #endif
                if try await client.resetPassword(for: credentials.login) {
                    SWAlert.shared.presentDefaultUIKit(
                        title: Strings.doneTitle,
                        message: Strings.Alert.resetSuccessful
                    )
                }
            } catch ClientError.noConnection {
                analytics.log(.appError(kind: .passwordResetFailed, error: ClientError.noConnection))
                SWAlert.shared.presentNoConnection(true)
            } catch {
                analytics.log(.appError(kind: .passwordResetFailed, error: error))
                resetErrorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func clearErrorMessages() {
        loginErrorMessage = ""
        resetErrorMessage = ""
    }

    func cancelTasks() {
        [loginTask, resetPasswordTask].forEach { $0?.cancel() }
    }
}

#if DEBUG
#Preview {
    LoginScreen()
        .environmentObject(DefaultsService(authHelper: MockAuthHelper()))
        .networkStatus(true)
}
#endif
