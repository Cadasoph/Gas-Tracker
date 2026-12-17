import Foundation

/// Supported fuel types (UC 3, extension 2b). These match the three prices every
/// station has in the app (regular, premium, diesel), so the active vehicle's fuel
/// type can always be matched to a station price (UC 7, step 2).
/// To support another type, add a case here and a matching price on Station.
public enum FuelType: String, Codable, CaseIterable, Identifiable, Sendable {
    case regular, premium, diesel

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .regular: return "Regular"
        case .premium: return "Premium"
        case .diesel:  return "Diesel"
        }
    }
}
