import SwiftUI
import AppKit

struct ContentView: View {
    @Environment(ProcessMonitor.self) var monitor
    @AppStorage("appTheme") private var appTheme: String = "system"
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    @State private var inspectorPresented = false

    private var colorScheme: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 200, ideal: 240, max: 320)
        } detail: {
            DetailView(inspectorPresented: $inspectorPresented)
        }
        .navigationSplitViewStyle(.balanced)
        .preferredColorScheme(colorScheme)
    }
}

struct DetailView: View {
    @Environment(ProcessMonitor.self) var monitor
    @Binding var inspectorPresented: Bool
    @State private var searchText = ""
    @State private var sortOrder = [KeyPathComparator(\LucidProcess.cpuSortKey, order: .reverse)]
    @State private var killTarget: LucidProcess?
    @State private var multiKillTargets: [LucidProcess] = []
    @State private var riskyKillTargets: [LucidProcess] = []
    @State private var forceQuitTargets: [LucidProcess] = []
    @State private var selection = Set<ProcessIdentity>()
    @State private var killError: String?
    @State private var inspectedProcess: LucidProcess?
    /// Cached filter/sort output — avoids re-sorting hundreds of rows on every body pass.
    @State private var displayedProcesses: [LucidProcess] = []
    @State private var rebuildGeneration = 0

    private var killErrorBinding: Binding<Bool> {
        Binding(
            get: { killError != nil },
            set: { if !$0 { killError = nil } }
        )
    }

    private var killConfirmationBinding: Binding<Bool> {
        Binding(
            get: { killTarget != nil || !multiKillTargets.isEmpty },
            set: { if !$0 {
                killTarget = nil
                multiKillTargets = []
            }}
        )
    }

    private var riskyKillBinding: Binding<Bool> {
        Binding(
            get: { !riskyKillTargets.isEmpty },
            set: { if !$0 { riskyKillTargets = [] } }
        )
    }

    private var forceQuitBinding: Binding<Bool> {
        Binding(
            get: { !forceQuitTargets.isEmpty },
            set: { if !$0 { forceQuitTargets = [] } }
        )
    }

    private var selectedProcess: LucidProcess? {
        if let inspected = inspectedProcess,
           let match = displayedProcesses.first(where: { $0.identity == inspected.identity }) {
            return match
        }
        if let id = selection.first {
            return displayedProcesses.first(where: { $0.identity == id })
        }
        return nil
    }

    var body: some View {
        withKillDialogs(mainColumn)
            .overlay(alignment: .bottom) {
                errorBanner
            }
    }

    private var mainColumn: some View {
        ZStack {
            StyledTable(
                processes: displayedProcesses,
                selection: $selection,
                sortOrder: $sortOrder
            )
            .contextMenu {
                contextMenuContent(for: selection)
            }
            .onTapGesture(count: 2) {
                if let id = selection.first,
                   let process = displayedProcesses.first(where: { $0.identity == id }) {
                    inspectedProcess = process
                    inspectorPresented = true
                }
            }
            .opacity(displayedProcesses.isEmpty ? 0 : 1)
            .allowsHitTesting(!displayedProcesses.isEmpty)

            if monitor.isLoading && monitor.processes.isEmpty {
                ContentUnavailableView("Loading processes…", systemImage: "arrow.triangle.2.circlepath")
            } else if displayedProcesses.isEmpty {
                emptyState
            }
        }
        .background(LucidTheme.backgroundBase)
        .navigationTitle("Processes")
        .navigationSubtitle(subtitle)
        .searchable(text: $searchText, placement: .toolbar, prompt: "Search processes")
        .onAppear {
            rebuildDisplayedProcesses()
        }
        .onChange(of: monitor.lastUpdated) { _, _ in scheduleRebuild() }
        .onChange(of: monitor.selectedFilter) { _, _ in scheduleRebuild() }
        .onChange(of: searchText) { _, _ in scheduleRebuild() }
        .onChange(of: sortOrder) { _, _ in rebuildDisplayedProcesses() }
        .toolbar {
            toolbarContent
        }
        .inspector(isPresented: $inspectorPresented) {
            ProcessInspectorView(
                process: selectedProcess,
                onKill: { process in
                    if process.origin.allowsTermination {
                        killTarget = process
                    }
                }
            )
            .inspectorColumnWidth(min: 260, ideal: 300, max: 400)
        }
        .onChange(of: selection) { _, newValue in
            if let id = newValue.first,
               let process = displayedProcesses.first(where: { $0.identity == id }) {
                inspectedProcess = process
            }
        }
    }

    private func withKillDialogs(_ content: some View) -> some View {
        content
            .confirmationDialog(
                killDialogTitle,
                isPresented: killConfirmationBinding,
                presenting: killTarget ?? multiKillTargets.first
            ) { _ in
                killButton
            } message: { process in
                killDialogMessage(for: process)
            }
            .confirmationDialog(
                "Confirm Risky Termination",
                isPresented: riskyKillBinding
            ) {
                Button("Kill Anyway", role: .destructive) {
                    let targets = riskyKillTargets
                    riskyKillTargets = []
                    runKill(targets, confirmedRisky: true)
                }
                Button("Cancel", role: .cancel) { riskyKillTargets = [] }
            } message: {
                Text(riskyKillMessage)
            }
            .confirmationDialog(
                "Process Still Running",
                isPresented: forceQuitBinding
            ) {
                Button("Force Quit (SIGKILL)", role: .destructive) {
                    let targets = forceQuitTargets
                    forceQuitTargets = []
                    runKill(targets, confirmedRisky: true, force: true)
                }
                Button("Cancel", role: .cancel) { forceQuitTargets = [] }
            } message: {
                Text(forceQuitMessage)
            }
            .alert("Termination Results", isPresented: killErrorBinding) {
                Button("OK") { killError = nil }
            } message: {
                Text(killError ?? "")
            }
    }

    @ViewBuilder
    private var errorBanner: some View {
        if let error = monitor.lastError {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(LucidTheme.statusWarning)
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Spacer(minLength: 8)
                Button {
                    monitor.lastError = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Dismiss")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(LucidTheme.borderSubtle, lineWidth: 0.5)
            )
            .padding()
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button {
                toggleCPUSort()
            } label: {
                Label("Sort by CPU", systemImage: "gauge.with.dots.needle.67percent")
            }
            .help("Sort by CPU")

            Button {
                if monitor.isRunning {
                    monitor.stop()
                } else {
                    monitor.start()
                }
            } label: {
                Label(
                    monitor.isRunning ? "Pause" : "Resume",
                    systemImage: monitor.isRunning ? "pause.fill" : "play.fill"
                )
            }
            .help(monitor.isRunning ? "Pause monitoring" : "Resume monitoring")

            Button {
                monitor.refresh()
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
            }
            .help("Refresh now")

            Button {
                inspectorPresented.toggle()
            } label: {
                Label("Inspector", systemImage: "sidebar.trailing")
            }
            .help("Toggle process inspector")
        }
    }

    private var subtitle: String {
        var parts = ["\(LucidFormat.count(displayedProcesses.count)) shown"]
        if let updated = monitor.lastUpdated {
            if Date().timeIntervalSince(updated) < 2 {
                parts.append("Updated just now")
            } else {
                let formatter = RelativeDateTimeFormatter()
                formatter.unitsStyle = .abbreviated
                parts.append("Updated \(formatter.localizedString(for: updated, relativeTo: Date()))")
            }
        }
        return parts.joined(separator: " · ")
    }

    /// Coalesce table updates onto the next turn so NSTableView is not mutated
    /// reentrantly while the search field is clearing.
    private func scheduleRebuild() {
        rebuildGeneration += 1
        let generation = rebuildGeneration
        DispatchQueue.main.async {
            guard generation == rebuildGeneration else { return }
            rebuildDisplayedProcesses()
        }
    }

    private func toggleCPUSort() {
        sortOrder = [KeyPathComparator(\LucidProcess.cpuSortKey, order: .reverse)]
        scheduleRebuild()
    }

    private func rebuildDisplayedProcesses() {
        let result = ProcessListQuery.apply(
            processes: monitor.processes,
            filter: monitor.selectedFilter,
            searchText: searchText,
            sortOrder: sortOrder
        )

        if result != displayedProcesses {
            displayedProcesses = result
        }

        let visibleIDs = Set(result.map(\.identity))
        if !selection.isSubset(of: visibleIDs) {
            selection = selection.intersection(visibleIDs)
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if !searchText.isEmpty || monitor.selectedFilter != .all {
            ContentUnavailableView {
                Label("No Results", systemImage: "line.3.horizontal.decrease.circle")
            } description: {
                Text("No processes match the current search or filter.")
            } actions: {
                Button("Clear Filters") {
                    searchText = ""
                    monitor.selectedFilter = .all
                }
            }
        } else {
            ContentUnavailableView("No Processes", systemImage: "cpu", description: Text("Waiting for process data."))
        }
    }

    @ViewBuilder
    private func contextMenuContent(for selectedIDs: Set<ProcessIdentity>) -> some View {
        if selectedIDs.isEmpty {
            EmptyView()
        } else if selectedIDs.count == 1,
                  let id = selectedIDs.first,
                  let process = displayedProcesses.first(where: { $0.identity == id }) {
            singleSelectionMenu(for: process)
        } else if selectedIDs.count > 1 {
            multiSelectionMenu(ids: selectedIDs)
        }
    }

    private func singleSelectionMenu(for process: LucidProcess) -> some View {
        Group {
            if process.origin.allowsTermination {
                Button(role: .destructive) {
                    killTarget = process
                } label: {
                    Label("Kill Process", systemImage: "xmark.circle")
                }
            } else {
                Text("Protected system process")
            }

            Divider()

            Button {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(process.exePath, forType: .string)
            } label: {
                Label("Copy Path", systemImage: "doc.on.doc")
            }

            Button {
                NSWorkspace.shared.selectFile(process.exePath, inFileViewerRootedAtPath: "")
            } label: {
                Label("Show in Finder", systemImage: "folder")
            }

            Button {
                inspectedProcess = process
                inspectorPresented = true
            } label: {
                Label("Get Info", systemImage: "info.circle")
            }
        }
    }

    private func multiSelectionMenu(ids: Set<ProcessIdentity>) -> some View {
        let targets = displayedProcesses.filter { ids.contains($0.identity) && $0.origin.allowsTermination }
        return Group {
            if targets.isEmpty {
                Text("No killable processes in selection")
            } else {
                Button(role: .destructive) {
                    multiKillTargets = targets
                } label: {
                    Label("Kill \(LucidFormat.count(targets.count)) Processes", systemImage: "xmark.circle")
                }
            }
        }
    }

    private var killDialogTitle: String {
        killTarget != nil ? "Kill Process" : "Kill Processes"
    }

    private var killButton: some View {
        Button("Kill", role: .destructive) {
            performKill()
        }
    }

    private func performKill() {
        let processesToKill: [LucidProcess]
        if let single = killTarget {
            processesToKill = [single]
            killTarget = nil
        } else {
            processesToKill = multiKillTargets
            multiKillTargets = []
        }
        runKill(processesToKill)
    }

    private func runKill(
        _ targets: [LucidProcess],
        confirmedRisky: Bool = false,
        force: Bool = false
    ) {
        Task { @MainActor in
            let result = await monitor.killProcesses(
                targets,
                confirmedRisky: confirmedRisky,
                force: force
            )
            handleKillResult(result)
        }
    }

    private func handleKillResult(_ result: Result<Void, ProcessMonitor.KillErrors>) {
        switch result {
        case .success:
            selection.removeAll()
            monitor.refresh()
        case .failure(let error):
            if error.needsSummary {
                killError = error.localizedDescription
            } else if !error.riskyTargets.isEmpty {
                riskyKillTargets = error.riskyTargets
            } else if !error.survivors.isEmpty {
                forceQuitTargets = error.survivors
            } else {
                killError = error.localizedDescription
            }
        }
    }

    private var riskyKillMessage: String {
        let lines = riskyKillTargets.prefix(8).map { process -> String in
            let risk = ProcessMonitor.riskFactor(for: process) ?? "unverified"
            return "• \(process.name) (PID \(LucidFormat.pid(process.pid))) — \(risk)"
        }
        var message = "These processes could not be classified with confidence:\n"
            + lines.joined(separator: "\n")
        if riskyKillTargets.count > 8 {
            message += "\n• …and \(LucidFormat.count(riskyKillTargets.count - 8)) more"
        }
        message += "\n\nTerminating them may destabilize your system. Kill anyway?"
        return message
    }

    private var forceQuitMessage: String {
        let lines = forceQuitTargets.prefix(8).map {
            "• \($0.name) (PID \(LucidFormat.pid($0.pid)))"
        }
        var message = "Still running after the terminate request:\n" + lines.joined(separator: "\n")
        if forceQuitTargets.count > 8 {
            message += "\n• …and \(LucidFormat.count(forceQuitTargets.count - 8)) more"
        }
        message += "\n\nForce quitting skips graceful shutdown and may lose unsaved data."
        return message
    }

    private func killDialogMessage(for process: LucidProcess) -> some View {
        if killTarget != nil {
            Text("Terminate \(process.name) (PID \(LucidFormat.pid(process.pid)))? This cannot be undone.")
        } else {
            Text("Terminate \(LucidFormat.count(multiKillTargets.count)) processes? Protected system processes are excluded.")
        }
    }

}

struct ProcessInspectorView: View {
    let process: LucidProcess?
    let onKill: (LucidProcess) -> Void

    var body: some View {
        Group {
            if let process {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(process.name)
                                .font(.title2.weight(.semibold))
                                .textSelection(.enabled)
                            Text(process.description)
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                            OriginTag(origin: process.origin)
                        }

                        HStack(spacing: 16) {
                            inspectorMetric(label: "CPU", value: process.cpuFormatted)
                            inspectorMetric(label: "Memory", value: process.memoryFormatted)
                            inspectorMetric(label: "PID", value: LucidFormat.pid(process.pid))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            labeledRow("Ports", process.portsFormatted)
                            labeledRow("User ID", process.ownerFormatted)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Executable")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Text(process.exePath)
                                    .font(.system(.caption, design: .monospaced))
                                    .textSelection(.enabled)
                            }
                        }

                        HStack(spacing: 8) {
                            Button("Copy Path") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(process.exePath, forType: .string)
                            }
                            Button("Show in Finder") {
                                NSWorkspace.shared.selectFile(process.exePath, inFileViewerRootedAtPath: "")
                            }
                        }

                        if process.origin.allowsTermination {
                            Button("Kill Process", role: .destructive) {
                                onKill(process)
                            }
                        } else {
                            Text("Protected system process. Lucid will not terminate it.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                ContentUnavailableView(
                    "No Selection",
                    systemImage: "sidebar.trailing",
                    description: Text("Select a process to inspect details.")
                )
            }
        }
        .navigationTitle("Inspector")
    }

    private func inspectorMetric(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(verbatim: value)
                .font(.title3.monospacedDigit().weight(.medium))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func labeledRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(verbatim: value)
                .font(.body.monospacedDigit())
                .textSelection(.enabled)
        }
        .font(.callout)
    }
}
