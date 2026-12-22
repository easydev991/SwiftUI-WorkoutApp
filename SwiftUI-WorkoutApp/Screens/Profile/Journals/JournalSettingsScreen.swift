import SWDesignSystem
import SwiftUI
import SWModels
import SWNetworkClient
import SWUtils

/// Экран с настройками дневника
struct JournalSettingsScreen: View {
    @Environment(\.analyticsService) private var analytics
    @EnvironmentObject private var defaults: DefaultsService
    @Environment(\.isNetworkConnected) private var isNetworkConnected
    @State private var journal: JournalResponse
    @State private var isLoading = false
    @FocusState private var isTextFieldFocused: Bool
    private let options = JournalAccess.allCases
    private let updateOnSuccess: (JournalResponse) -> Void
    private let initialJournal: JournalResponse

    init(
        with journalToEdit: JournalResponse,
        updatedClbk: @escaping (JournalResponse) -> Void
    ) {
        self.initialJournal = journalToEdit
        _journal = .init(initialValue: journalToEdit)
        self.updateOnSuccess = updatedClbk
    }

    var body: some View {
        ContentInSheet(title: "Настройки дневника", spacing: 0) {
            VStack(spacing: 22) {
                journalTitleTextFieldView
                visibilitySettingsView
                commentsSettingsView
                saveButtonView
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding([.top, .horizontal])
        }
        .loadingOverlay(if: isLoading)
        .interactiveDismissDisabled(isLoading)
        .trackScreen(.journalSettings)
    }
}

private extension JournalSettingsScreen {
    var journalTitleTextFieldView: some View {
        SWTextField(
            placeholder: "Название дневника",
            text: $journal.title,
            isFocused: isTextFieldFocused
        )
        .focused($isTextFieldFocused)
    }

    var visibilitySettingsView: some View {
        SectionView(headerWithPadding: "Кто видит записи", mode: .regular) {
            Picker(
                "Доступ на просмотр",
                selection: $journal.viewAccessType
            ) {
                ForEach(options, id: \.self) {
                    Text($0.description)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    var commentsSettingsView: some View {
        SectionView(headerWithPadding: "Кто может оставлять комментарии", mode: .regular) {
            Picker("Доступ на комментирование", selection: $journal.commentAccessType) {
                ForEach(options, id: \.self) {
                    Text($0.description)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(.bottom, 20)
    }

    var saveButtonView: some View {
        Button("Сохранить", action: saveChanges)
            .buttonStyle(SWButtonStyle(mode: .filled, size: .large))
            .disabled(isSaveButtonDisabled)
    }

    func saveChanges() {
        analytics.log(.userAction(action: .editJournal))
        guard !SWAlert.shared.presentNoConnection(isNetworkConnected) else { return }
        isLoading = true
        Task {
            do {
                #if DEBUG
                let client: JournalsClient = Constants.isUITest
                    ? MockSWClient(instantResponse: true)
                    : SWClient(with: defaults.authHelper)
                #else
                let client: JournalsClient = SWClient(with: defaults.authHelper)
                #endif
                try await client.editJournalSettings(
                    with: journal.id,
                    title: journal.title,
                    for: defaults.mainUserInfo?.id,
                    viewAccess: journal.viewAccessType,
                    commentAccess: journal.commentAccessType
                )
                updateOnSuccess(journal)
            } catch {
                analytics.log(.appError(kind: .journalSaveFailed, error: error))
                isLoading = false
                SWAlert.shared.presentDefaultUIKit(error)
            }
        }
    }

    var isSaveButtonDisabled: Bool {
        journal.title.isEmpty || initialJournal == journal
    }
}

#if DEBUG
#Preview {
    JournalSettingsScreen(with: .preview, updatedClbk: { _ in })
        .environmentObject(DefaultsService(authHelper: MockAuthHelper()))
}
#endif
