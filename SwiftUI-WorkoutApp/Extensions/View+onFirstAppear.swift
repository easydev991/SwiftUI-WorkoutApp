import SwiftUI

extension View {
    /// Выполняет действие только при первом появлении view
    func onFirstAppear(_ action: @escaping () -> Void) -> some View {
        modifier(OnFirstAppear(action: action))
    }
}
