import Foundation

struct ProcessIdentity: Hashable, Codable, Sendable {
    let pid: pid_t
    /// Kernel-reported process start time (microseconds since epoch).
    let startTime: UInt64

    init(pid: pid_t, startTime: UInt64) {
        self.pid = pid
        self.startTime = startTime
    }
}

struct LucidProcess: Identifiable, Hashable, Comparable, Sendable {
    var id: ProcessIdentity { identity }

    let identity: ProcessIdentity
    let name: String
    let description: String
    let cpuUsage: Double?
    let memoryBytes: UInt64?
    let origin: ProcessOrigin
    let exePath: String
    let ports: [UInt16]
    let userID: uid_t?

    var pid: pid_t { identity.pid }
    var startTime: UInt64 { identity.startTime }

    var isProtected: Bool { origin.isProtected }

    /// First listening port, or `UInt16.max` when none so empty rows sort last.
    var primaryPort: UInt16 { ports.min() ?? .max }

    var originSortKey: String { origin.rawValue }

    static func < (lhs: LucidProcess, rhs: LucidProcess) -> Bool {
        lhs.name < rhs.name
    }

    // Negative sort keys distinguish a missing observation from a real zero.
    var cpuSortKey: Double { cpuUsage ?? -1 }
    var memorySortKey: Double { memoryBytes.map { Double($0) } ?? -1 }
    var ownerFormatted: String { userID.map(LucidFormat.userID) ?? "Unavailable" }

    var memoryFormatted: String {
        guard let memoryBytes else { return "—" }
        let memoryMB = Double(memoryBytes) / (1024 * 1024)
        if memoryMB < 1024 {
            return String(format: "%.1f MB", memoryMB)
        } else {
            let gb = memoryMB / 1024
            return String(format: "%.1f GB", gb)
        }
    }

    var cpuFormatted: String {
        cpuUsage.map { String(format: "%.1f%%", $0) } ?? "—"
    }

    var portsFormatted: String {
        LucidFormat.ports(ports)
    }
}
