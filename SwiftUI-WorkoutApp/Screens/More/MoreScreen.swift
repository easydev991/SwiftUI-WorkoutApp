import SWDesignSystem
import SwiftUI
import SWModels
import SWUtils

/// Экран с настройками и общей информацией о приложении
struct MoreScreen: View {
    @Environment(\.analyticsService) private var analytics
    @Environment(\.locale) private var locale
    @State private var showLanguageAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    settingsSectionView
                    SectionView(header: "О приложении", mode: .regular) {
                        VStack(spacing: 4) {
                            feedbackButtonView
                            rateAppButtonView
                            officialSiteButtonView
                            developerProfileButtonView
                            shareAppButtonView
                            appVersionView
                        }
                    }
                    dividerView
                    SectionView(header: "Другие приложения", mode: .regular) {
                        VStack(spacing: 4) {
                            sotkaButtonView
                            daysCounterButtonView
                        }
                    }
                    dividerView
                    SectionView(header: "Поддержать проект", mode: .regular) {
                        VStack(spacing: 4) {
                            githubButtonView
                        }
                    }
                    #if DEBUG
                    dividerView
                    NavigationLink(destination: LoggerScreen()) {
                        ListRowView(
                            leadingContent: .text("Логи"),
                            trailingContent: .chevron
                        )
                    }
                    #endif
                }
                .padding()
            }
            .background(Color.swBackground)
            .navigationTitle("Ещё")
            .navigationBarTitleDisplayMode(.inline)
        }
        .trackScreen(.more)
    }
}

private extension MoreScreen {
    enum Links {
        static let appReview = URL(string: "https://apps.apple.com/app/id6749501617?action=write-review")!
        static let developerBlog = URL(string: "https://t.me/easy_dev991")!
        static let githubLink = URL(string: "https://github.com/easydev991/SwiftUI-WorkoutApp")!
        static let officialSite = URL(string: "https://workout.su")!
        static let appStoreLink = URL(string: "https://apps.apple.com/app/id6749501617")
        static let sotkaStoreLink = URL(string: "https://apps.apple.com/app/id6753644091")!
        static let daysCounterStoreLink = URL(string: "https://apps.apple.com/app/id6744068216")!
    }
}

private extension MoreScreen {
    @ViewBuilder
    var settingsSectionView: some View {
        if !ProcessInfo.processInfo.isiOSAppOnMac {
            SectionView(header: "Настройки", mode: .regular) {
                VStack(spacing: 0) {
                    appThemeIconButtonView
                    languagePickerView
                }
            }
            dividerView
        }
    }

    var dividerView: some View {
        SWDivider()
            .padding(.top, 4)
            .padding(.bottom, 24)
            .padding(.horizontal, -16)
    }

    var appThemeIconButtonView: some View {
        NavigationLink(destination: ThemeIconScreen()) {
            ListRowView(
                leadingContent: .text("Тема и иконка"),
                trailingContent: .chevron
            )
        }
        .accessibilityIdentifier("appThemeAndIconButton")
    }

    var languagePickerView: some View {
        Button {
            analytics.log(.userAction(action: .selectLanguage))
            showLanguageAlert.toggle()
        } label: {
            let trailingText = AppLanguage.makeCurrentValue(locale.identifier).title
            ListRowView(
                leadingContent: .text("Язык приложения"),
                trailingContent: .textWithChevron(trailingText)
            )
        }
        .alert("Язык можно поменять в настройках телефона", isPresented: $showLanguageAlert) {
            Button(.cancel, role: .cancel) {}
            Button("Перейти") {
                analytics.log(.userAction(action: .openLanguageSettings))
                URLOpener.open(URL(string: UIApplication.openSettingsURLString))
            }
        }
    }

    var feedbackButtonView: some View {
        Button {
            analytics.log(.userAction(action: .sendFeedback(source: .more)))
            FeedbackSender.sendFeedback(
                subject: CommonFeedback.subject,
                messageBody: CommonFeedback.body,
                recipients: Constants.feedbackRecipient
            )
        } label: {
            ListRowView(
                leadingContent: .text("Отправить обратную связь"),
                trailingContent: .chevron
            )
        }
    }

    var rateAppButtonView: some View {
        Link(destination: Links.appReview) {
            ListRowView(
                leadingContent: .text("Оценить приложение"),
                trailingContent: .chevron
            )
        }
    }

    var officialSiteButtonView: some View {
        Link(destination: Links.officialSite) {
            ListRowView(
                leadingContent: .text("Официальный сайт"),
                trailingContent: .chevron
            )
        }
    }

    var appVersionView: some View {
        ListRowView(
            leadingContent: .text("Версия"),
            trailingContent: .text(.init(Constants.appVersion))
        )
    }

    var sotkaButtonView: some View {
        Link(destination: Links.sotkaStoreLink) {
            ListRowView(
                leadingContent: .text("SOTKA"),
                trailingContent: .chevron
            )
        }
    }

    var daysCounterButtonView: some View {
        Link(destination: Links.daysCounterStoreLink) {
            ListRowView(
                leadingContent: .text("Счётчик дней"),
                trailingContent: .chevron
            )
        }
    }

    var developerProfileButtonView: some View {
        Link(destination: Links.developerBlog) {
            ListRowView(
                leadingContent: .text("Разработчик приложения"),
                trailingContent: .chevron
            )
        }
    }

    var githubButtonView: some View {
        Link(destination: Links.githubLink) {
            ListRowView(
                leadingContent: .text("GitHub"),
                trailingContent: .chevron
            )
        }
    }

    @ViewBuilder
    var shareAppButtonView: some View {
        if let url = Links.appStoreLink {
            ShareLink(item: url) {
                ListRowView(
                    leadingContent: .text("Поделиться приложением"),
                    trailingContent: .chevron
                )
            }
        }
    }
}

#if DEBUG
#Preview {
    MoreScreen()
        .environmentObject(DefaultsService(authHelper: MockAuthHelper()))
}
#endif
