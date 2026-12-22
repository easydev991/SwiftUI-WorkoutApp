import SwiftUI

extension View {
    func networkStatus(_ isOnline: Bool) -> some View {
        environment(\.isNetworkConnected, isOnline)
    }
}
