import Foundation

struct SystemStats: Hashable {
    let cpuUsage: Double?
    let memoryUsage: Double?
    let memoryBytes: UInt64?
    let totalMemoryBytes: UInt64
    let timestamp: Date

    var memoryMB: Double? {
        memoryBytes.map { Double($0) / (1024 * 1024) }
    }

    var totalMemoryMB: Double {
        Double(totalMemoryBytes) / (1024 * 1024)
    }

    var totalMemoryGB: Double {
        totalMemoryMB / 1024
    }

    var memoryFormatted: String {
        guard let memoryMB else { return "—" }
        if memoryMB < 1024 {
            return String(format: "%.1f MB", memoryMB)
        } else {
            let gb = memoryMB / 1024
            return String(format: "%.1f GB", gb)
        }
    }

    var cpuFormatted: String {
        cpuUsage.map { String(format: "%.0f%%", $0) } ?? "—"
    }

    var memoryPercentFormatted: String {
        memoryUsage.map { String(format: "%.0f%%", $0) } ?? "—"
    }
}
