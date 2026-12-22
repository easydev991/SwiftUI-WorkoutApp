import CoreLocation
import SwiftUI

extension EnvironmentValues {
    /// Замыкание для обновления кэша геогодирования
    var updateGeocodingCache: (
        _ address: String,
        _ cityId: Int,
        _ coordinate: CLLocationCoordinate2D
    ) -> Void {
        get { self[GeocodingCacheUpdateKey.self] }
        set { self[GeocodingCacheUpdateKey.self] = newValue }
    }
}
