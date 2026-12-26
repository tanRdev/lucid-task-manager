import Foundation

/// Heuristic ownership/origin of a process — not a guarantee that termination is safe.
enum ProcessOrigin: String, Codable, Hashable, Sendable, Comparable {
    case system
    case user
    case unknown

    /// System-origin processes are protected from termination by default.
    var isProtected: Bool {
        self == .system
    }

    var allowsTermination: Bool {
        !isProtected
    }

    /// Origins whose termination is permitted but only after an explicit
    /// extra confirmation step — the classification evidence was too weak
    /// to trust a single-click kill.
    var requiresConfirmation: Bool {
        self == .unknown
    }

    var label: String {
        switch self {
        case .system:
            return "System"
        case .user:
            return "User"
        case .unknown:
            return "Unknown"
        }
    }

    var systemImage: String {
        switch self {
        case .system:
            return "gearshape.fill"
        case .user:
            return "person.fill"
        case .unknown:
            return "questionmark.circle.fill"
        }
    }

    static func < (lhs: ProcessOrigin, rhs: ProcessOrigin) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
