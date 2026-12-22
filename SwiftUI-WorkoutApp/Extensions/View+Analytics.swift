import SwiftUI

extension View {
    func trackScreen(_ screen: AnalyticsEvent.AppScreen, source: AnalyticsEvent.AppScreen? = nil) -> some View {
        modifier(ScreenAnalyticsModifier(screen: screen, source: source))
    }
}
