import CoreLocation
import SwiftUI

@MainActor
struct GeocodingCacheUpdateKey: @preconcurrency EnvironmentKey {
    static let defaultValue: (
        _ address: String,
        _ cityId: Int,
        _ coordinate: CLLocationCoordinate2D
    ) -> Void = { _, _, _ in }
}
