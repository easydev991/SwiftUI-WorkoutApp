import SWDesignSystem
import SwiftUI
import SWModels

/// Заглушка для неавторизованного пользователя
struct IncognitoProfileView: View {
    @State private var showAuthScreen = false

    var body: some View {
        VStack(spacing: 16) {
            authInvitationView
            goToLoginButtonView
            registrationInfoView
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .background(Color.swBackground)
        .sheet(isPresented: $showAuthScreen) {
            ContentInSheet(title: "Авторизация") {
                LoginScreen()
            }
        }
        .transition(
            .asymmetric(
                insertion: .opacity,
                removal: .move(edge: .bottom).combined(with: .opacity)
            )
        )
    }
}

private extension IncognitoProfileView {
    var authInvitationView: some View {
        Text(Strings.authInvitationText)
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.swMainText)
            .padding(.bottom, 6)
    }

    var goToLoginButtonView: some View {
        Button("Авторизация") {
            showAuthScreen = true
        }
        .buttonStyle(SWButtonStyle(mode: .filled, size: .large))
        .accessibilityIdentifier("authorizeButton")
    }

    var registrationInfoView: some View {
        Text(Strings.registrationInfoText)
            .font(.footnote.weight(.medium))
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.swMainText)
    }
}

#if DEBUG
#Preview {
    IncognitoProfileView()
}
#endif
