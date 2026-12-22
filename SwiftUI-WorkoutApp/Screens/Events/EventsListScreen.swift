import SWDesignSystem
import SwiftUI
import SWModels
import SWNetworkClient
import SWUtils

/// Экран со списком мероприятий
struct EventsListScreen: View {
    @Environment(\.analyticsService) private var analytics
    @Environment(\.isNetworkConnected) private var isNetworkConnected
    @EnvironmentObject private var tabViewModel: TabViewModel
    @EnvironmentObject private var defaults: DefaultsService
    @State private var futureEvents = [EventResponse]()
    @State private var pastEvents = [EventResponse]()
    @State private var isLoading = false
    /// Выбранная вкладка с типом мероприятий
    @State private var selectedEventType = EventType.future
    /// Мероприятие для открытия детального экрана
    @State private var selectedEvent: EventResponse?
    @State private var showEventCreationSheet = false
    @State private var showEventCreationRule = false
    private let pastEventStorage = PastEventStorage()
    private var currentEventList: [EventResponse] {
        switch selectedEventType {
        case .future:
            futureEvents
        case .past:
            pastEvents
        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                segmentedControlView
                eventsListView
                    .overlay { emptyView }
            }
            .loadingOverlay(if: isLoading)
            .background(Color.swBackground)
            .alert("Необходимо выбрать площадку", isPresented: $showEventCreationRule) {
                Button("Перейти на карту") { goToMap() }
                Button(role: .cancel, action: {}, label: { Text("Понятно") })
            } message: {
                Text(Strings.Alert.eventCreationRule)
            }
            .onChange(of: defaults.isAuthorized) { isAuth in
                if !isAuth {
                    selectedEvent = nil
                }
            }
            .refreshable { await askForEvents(refresh: true) }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    rightBarButtonView
                }
            }
            .sheet(item: $selectedEvent) { event in
                NavigationStack {
                    EventDetailsScreen(event: event) { removeEvent(id: $0) }
                }
            }
            .navigationTitle("Мероприятия")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task(id: selectedEventType) { await askForEvents() }
        .trackScreen(.eventsList)
    }
}

private extension EventsListScreen {
    var segmentedControlView: some View {
        Picker("Тип мероприятия", selection: $selectedEventType) {
            ForEach(EventType.allCases, id: \.self) {
                Text($0.description)
                    .accessibilityIdentifier($0.description)
            }
        }
        .onChange(of: selectedEventType) { newValue in
            analytics.log(.userAction(action: .selectEventType(type: newValue.rawValue)))
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    @ViewBuilder
    var emptyView: some View {
        switch selectedEventType {
        case .future:
            EmptyContentView(
                mode: .events,
                action: {
                    if canAddEvent {
                        analytics.log(.userAction(action: .createEvent))
                        showEventCreationSheet.toggle()
                    } else {
                        goToMap()
                    }
                }
            )
            .opacity(futureEvents.isEmpty && !isLoading ? 1 : 0)
        case .past:
            let showView = pastEvents.isEmpty
                && pastEventStorage.savedPastEvents.isEmpty
                && !isLoading
                && !isNetworkConnected
            NoConnectionView()
                .opacity(showView ? 1 : 0)
        }
    }

    func goToMap() {
        tabViewModel.selectTab(.map)
    }

    var eventsListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(currentEventList) { event in
                    Button {
                        selectedEvent = event
                    } label: {
                        EventRowView(
                            imageURL: event.previewImageURL,
                            title: event.formattedTitle,
                            dateTimeText: event.eventDateString,
                            locationText: SWAddress(event.countryId, event.cityId)?.cityName
                        )
                    }
                    .accessibilityIdentifier("EventViewCell")
                }
            }
            .padding()
        }
        .opacity(isLoading ? 0 : 1)
    }

    @ViewBuilder
    var rightBarButtonView: some View {
        if defaults.isAuthorized {
            Button {
                analytics.log(.userAction(action: .createEvent))
                if defaults.hasParks {
                    showEventCreationSheet.toggle()
                } else {
                    showEventCreationRule.toggle()
                }
            } label: {
                Icons.Regular.plus.imageView
                    .symbolVariant(.circle)
            }
            .tint(.accent)
            .sheet(isPresented: $showEventCreationSheet) {
                NavigationStack {
                    EventFormScreen(
                        mode: .regularCreate,
                        refreshClbk: {
                            Task { await askForEvents(refresh: true) }
                        }
                    )
                }
            }
        }
    }

    /// Необходимо быть авторизованным и иметь сохраненные площадки, чтобы была возможность создавать мероприятия
    var canAddEvent: Bool {
        defaults.hasParks && defaults.isAuthorized
    }

    func askForEvents(refresh: Bool = false) async {
        guard !SWAlert.shared.presentNoConnection(isNetworkConnected) else {
            fillPastEventsWithPreviouslySaved()
            return
        }
        let hasFutureEvents = selectedEventType == .future && !futureEvents.isEmpty
        let hasPastEvents = selectedEventType == .past && !pastEvents.isEmpty
        if isLoading && !refresh
            || (hasFutureEvents && !refresh)
            || (hasPastEvents && !refresh) {
            return
        }
        if !refresh {
            isLoading = true
        }
        do {
            #if DEBUG
            let client: EventsClient = Constants.isUITest
                ? MockSWClient(instantResponse: true)
                : SWClient(with: defaults.authHelper)
            #else
            let client: EventsClient = SWClient(with: defaults.authHelper)
            #endif
            let list = try await client.getEvents(of: selectedEventType)
            switch selectedEventType {
            case .future: futureEvents = list
            case .past:
                pastEventStorage.saveIfNeeded(list)
                pastEvents = list
            }
        } catch {
            analytics.log(.appError(kind: .eventLoadFailed, error: error))
            fillPastEventsWithPreviouslySaved()
            SWAlert.shared.presentDefaultUIKit(error)
        }
        isLoading = false
    }

    func fillPastEventsWithPreviouslySaved() {
        if selectedEventType == .past {
            pastEventStorage.loadIfNeeded(&pastEvents)
        }
    }

    func removeEvent(id: Int) {
        selectedEvent = nil
        futureEvents.removeAll(where: { $0.id == id })
        pastEvents.removeAll(where: { $0.id == id })
    }
}

#if DEBUG
#Preview {
    EventsListScreen()
        .environmentObject(TabViewModel())
        .environmentObject(DefaultsService(authHelper: MockAuthHelper()))
        .networkStatus(true)
}
#endif
