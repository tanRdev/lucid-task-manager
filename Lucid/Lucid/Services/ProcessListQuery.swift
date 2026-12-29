import Foundation

enum ProcessListQuery {
    static func apply(
        processes: [LucidProcess],
        filter: FilterCategory,
        searchText: String,
        sortOrder: [KeyPathComparator<LucidProcess>]
    ) -> [LucidProcess] {
        var result = processes

        switch filter {
        case .all:
            break
        case .system:
            result = result.filter { $0.origin == .system }
        case .user:
            result = result.filter { $0.origin == .user }
        case .unknown:
            result = result.filter { $0.origin == .unknown }
        case .port(let port):
            result = result.filter { $0.ports.contains(port) }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            result = result.filter { process in
                process.name.localizedCaseInsensitiveContains(query) ||
                process.description.localizedCaseInsensitiveContains(query) ||
                LucidFormat.pid(process.pid).contains(query)
            }
        }

        if sortOrder.isEmpty {
            result.sort { lhs, rhs in
                if lhs.cpuSortKey != rhs.cpuSortKey {
                    return lhs.cpuSortKey > rhs.cpuSortKey
                }
                return lhs.pid < rhs.pid
            }
        } else {
            result.sort { lhs, rhs in
                for comparator in sortOrder {
                    switch comparator.compare(lhs, rhs) {
                    case .orderedAscending:
                        return true
                    case .orderedDescending:
                        return false
                    case .orderedSame:
                        continue
                    }
                }
                return lhs.pid < rhs.pid
            }
        }

        return result
    }

    /// Returns true when every assertion holds. Used by the app's local self-check
    /// because Command Line Tools cannot import XCTest.
    static func runSelfCheck() -> Bool {
        let alpha = LucidProcess(
            identity: ProcessIdentity(pid: 10, startTime: 1),
            name: "alpha",
            description: "Alpha Application",
            cpuUsage: 1.0,
            memoryBytes: 10,
            origin: .user,
            exePath: "/tmp/alpha",
            ports: [],
            userID: 501
        )
        let beta = LucidProcess(
            identity: ProcessIdentity(pid: 20, startTime: 1),
            name: "beta",
            description: "Spotlight Worker",
            cpuUsage: 5.0,
            memoryBytes: 20,
            origin: .system,
            exePath: "/usr/libexec/beta",
            ports: [8080],
            userID: 0
        )

        let searched = apply(
            processes: [alpha, beta],
            filter: .all,
            searchText: "spot",
            sortOrder: []
        )
        guard searched.map(\.pid) == [20] else { return false }

        let cleared = apply(
            processes: [alpha, beta],
            filter: .all,
            searchText: "",
            sortOrder: []
        )
        guard cleared.map(\.pid) == [20, 10] else { return false }

        let renamed = LucidProcess(
            identity: alpha.identity,
            name: "alpha",
            description: "Alpha Application",
            cpuUsage: 9.0,
            memoryBytes: 10,
            origin: .user,
            exePath: "/tmp/alpha",
            ports: [],
            userID: 501
        )
        guard alpha != renamed else { return false }
        guard alpha.id == renamed.id else { return false }

        return true
    }
}
