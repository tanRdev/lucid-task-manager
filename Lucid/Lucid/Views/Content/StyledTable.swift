import SwiftUI

/// List-backed process table. SwiftUI `Table` maps to `NSTableView`, which can
/// hang when a filtered subset is cleared back to the full process list.
struct StyledTable: View {
    let processes: [LucidProcess]
    @Binding var selection: Set<ProcessIdentity>
    @Binding var sortOrder: [KeyPathComparator<LucidProcess>]

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            List(processes, selection: $selection) { process in
                ProcessRow(process: process)
                    .tag(process.identity)
                    .listRowInsets(EdgeInsets(top: 3, leading: 8, bottom: 3, trailing: 8))
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var header: some View {
        HStack(spacing: 8) {
            sortHeader("Name", keyPath: \.name, alignment: .leading)
                .frame(minWidth: 110, idealWidth: 150, maxWidth: 180, alignment: .leading)
            sortHeader("Origin", keyPath: \.originSortKey, alignment: .leading)
                .frame(width: 78, alignment: .leading)
            sortHeader("Description", keyPath: \.description, alignment: .leading)
                .frame(minWidth: 120, maxWidth: .infinity, alignment: .leading)
            sortHeader("CPU", keyPath: \.cpuSortKey, alignment: .trailing)
                .frame(width: 58, alignment: .trailing)
            sortHeader("Memory", keyPath: \.memorySortKey, alignment: .trailing)
                .frame(width: 78, alignment: .trailing)
            sortHeader("PID", keyPath: \.pid, alignment: .trailing)
                .frame(width: 56, alignment: .trailing)
            sortHeader("Ports", keyPath: \.primaryPort, alignment: .leading)
                .frame(width: 70, alignment: .leading)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.bar)
    }

    private func sortHeader<Value: Comparable>(
        _ title: String,
        keyPath: KeyPath<LucidProcess, Value>,
        alignment: Alignment
    ) -> some View {
        Button {
            toggleSort(keyPath)
        } label: {
            HStack(spacing: 4) {
                if alignment == .trailing { Spacer(minLength: 0) }
                Text(title)
                if let order = currentOrder(for: keyPath) {
                    Image(systemName: order == .forward ? "chevron.up" : "chevron.down")
                        .font(.caption2)
                }
                if alignment == .leading { Spacer(minLength: 0) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func currentOrder<Value>(for keyPath: KeyPath<LucidProcess, Value>) -> SortOrder? {
        sortOrder.first { $0.keyPath == keyPath }?.order
    }

    private func toggleSort<Value: Comparable>(_ keyPath: KeyPath<LucidProcess, Value>) {
        if let current = sortOrder.first, current.keyPath == keyPath {
            let next: SortOrder = current.order == .forward ? .reverse : .forward
            sortOrder = [KeyPathComparator(keyPath, order: next)]
        } else {
            let defaultOrder: SortOrder = (keyPath == \.cpuSortKey || keyPath == \.memorySortKey) ? .reverse : .forward
            sortOrder = [KeyPathComparator(keyPath, order: defaultOrder)]
        }
    }
}

private struct ProcessRow: View {
    let process: LucidProcess

    var body: some View {
        HStack(spacing: 8) {
            Text(process.name)
                .lineLimit(1)
                .frame(minWidth: 110, idealWidth: 150, maxWidth: 180, alignment: .leading)
                .help(process.description)

            OriginTag(origin: process.origin)
                .frame(width: 78, alignment: .leading)

            Text(process.description)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(minWidth: 120, maxWidth: .infinity, alignment: .leading)
                .help(process.description)

            Text(verbatim: process.cpuFormatted)
                .font(.body.monospacedDigit())
                .foregroundStyle(process.cpuSortKey >= 80 ? LucidTheme.statusCritical : .primary)
                .frame(width: 58, alignment: .trailing)

            Text(verbatim: process.memoryFormatted)
                .font(.body.monospacedDigit())
                .frame(width: 78, alignment: .trailing)

            Text(verbatim: LucidFormat.pid(process.pid))
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 56, alignment: .trailing)

            Text(verbatim: process.portsFormatted)
                .font(.body.monospacedDigit())
                .foregroundStyle(process.ports.isEmpty ? .tertiary : .secondary)
                .lineLimit(1)
                .frame(width: 70, alignment: .leading)
                .help(process.portsFormatted)
        }
        .padding(.vertical, 1)
    }
}
