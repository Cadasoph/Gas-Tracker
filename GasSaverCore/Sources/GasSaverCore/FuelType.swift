import Foundation

/// Supported fuel types (UC 3, extension 2b). Electric is excluded because
/// tank size in gallons does not apply. Confirm this list with the team.
public enum FuelType: String, Codable, CaseIterable, Identifiable, Sendable {
    case regular, midgrade, premium, diesel, e85

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .regular:  return "Regular (87)"
        case .midgrade: return "Midgrade (89)"
        case .premium:  return "Premium (91+)"
        case .diesel:   return "Diesel"
        case .e85:      return "E85"
        }
    }
}
