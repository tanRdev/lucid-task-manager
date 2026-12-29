import XCTest
@testable import Lucid

final class LucidTests: XCTestCase {
    // MARK: - DarwinProcess Tests

    func testDarwinProcessCalculateCPUPercentageActivityMonitorStyle() throws {
        // One fully busy core for 1 second == 100% (not divided by core count)
        let result = DarwinProcess.calculateCPUPercentage(
            currentNanos: 1_000_000_000,
            previousNanos: 0,
            elapsedSeconds: 1.0
        )
        XCTAssertEqual(result, 100.0, accuracy: 0.01)

        // Two fully busy cores worth of work == 200%
        let resultMulti = DarwinProcess.calculateCPUPercentage(
            currentNanos: 2_000_000_000,
            previousNanos: 0,
            elapsedSeconds: 1.0
        )
        XCTAssertEqual(resultMulti, 200.0, accuracy: 0.01)

        // Zero elapsed
        XCTAssertEqual(
            DarwinProcess.calculateCPUPercentage(
                currentNanos: 1_000_000_000,
                previousNanos: 0,
                elapsedSeconds: 0
            ),
            0
        )

        // Negative delta
        XCTAssertEqual(
            DarwinProcess.calculateCPUPercentage(
                currentNanos: 0,
                previousNanos: 1_000_000_000,
                elapsedSeconds: 1.0
            ),
            0
        )
    }

    func testSystemCPUDividesOnceByCoreCount() throws {
        // Ten processes each at 100% on a 10-core machine => 100% system
        let system = DarwinProcess.calculateSystemCPUPercentage(
            processCPUPercentages: Array(repeating: 100.0, count: 10),
            coreCount: 10
        )
        XCTAssertEqual(system, 100.0, accuracy: 0.01)

        // Already-normalized mistake would divide again; ensure we do not.
        let half = DarwinProcess.calculateSystemCPUPercentage(
            processCPUPercentages: [100.0, 100.0, 100.0, 100.0, 100.0],
            coreCount: 10
        )
        XCTAssertEqual(half, 50.0, accuracy: 0.01)
    }

    func testDarwinErrorDescription() throws {
        let error = DarwinError.failedToKill(pid: 1234, description: "Operation not permitted")
        XCTAssertEqual(error.errorDescription, "Failed to kill process 1234: Operation not permitted")

        let protected = DarwinError.protected(pid: 1, name: "kernel_task")
        XCTAssertTrue(protected.errorDescription?.contains("protected") == true)
    }

    // MARK: - LucidProcess Tests

    private func makeProcess(
        pid: pid_t = 1234,
        startTime: UInt64 = 100,
        name: String = "Test",
        description: String = "Test Process",
        cpuUsage: Double? = 0.5,
        memoryBytes: UInt64? = 100 * 1024 * 1024,
        origin: ProcessOrigin = .user,
        exePath: String = "/usr/bin/test",
        ports: [UInt16] = [],
        userID: uid_t? = 501
    ) -> LucidProcess {
        LucidProcess(
            identity: ProcessIdentity(pid: pid, startTime: startTime),
            name: name,
            description: description,
            cpuUsage: cpuUsage,
            memoryBytes: memoryBytes,
            origin: origin,
            exePath: exePath,
            ports: ports,
            userID: userID
        )
    }

    func testLucidProcessMemoryFormattedMB() throws {
        let process = makeProcess(memoryBytes: 512 * 1024 * 1024)
        XCTAssertTrue(process.memoryFormatted.contains("MB"))
        XCTAssertTrue(process.memoryFormatted.contains("512"))
    }

    func testLucidProcessMemoryFormattedGB() throws {
        let process = makeProcess(memoryBytes: 2 * 1024 * 1024 * 1024)
        XCTAssertTrue(process.memoryFormatted.contains("GB"))
        XCTAssertTrue(process.memoryFormatted.contains("2"))
    }

    func testLucidProcessPortsFormatted() throws {
        XCTAssertEqual(makeProcess(ports: []).portsFormatted, "—")
        XCTAssertEqual(makeProcess(ports: [80, 443, 8080]).portsFormatted, "80, 443, 8080")
        XCTAssertEqual(LucidFormat.port(8265), "8265")
        XCTAssertNotEqual(LucidFormat.port(8265), "8,265")
    }

    func testLucidProcessIdentityIncludesStartTime() throws {
        let a = makeProcess(pid: 1234, startTime: 100)
        let b = makeProcess(pid: 1234, startTime: 200, name: "Other")
        XCTAssertNotEqual(a, b)
        XCTAssertNotEqual(a.id, b.id)

        let sameIdentity = makeProcess(pid: 1234, startTime: 100, name: "Different")
        XCTAssertEqual(a.id, sameIdentity.id)
        XCTAssertNotEqual(a, sameIdentity)

        let sameValues = makeProcess(pid: 1234, startTime: 100)
        XCTAssertEqual(a, sameValues)
    }

    func testProcessListQueryClearsSearchWithoutDroppingRows() throws {
        let processes = [
            makeProcess(pid: 1, name: "Cursor", description: "Grok Build", cpuUsage: 1),
            makeProcess(pid: 2, name: "Finder", description: "macOS Finder", cpuUsage: 4, origin: .system)
        ]
        let filtered = ProcessListQuery.apply(
            processes: processes,
            filter: .all,
            searchText: "cursor",
            sortOrder: [KeyPathComparator(\LucidProcess.cpuSortKey, order: .reverse)]
        )
        XCTAssertEqual(filtered.map(\.pid), [1])

        let cleared = ProcessListQuery.apply(
            processes: processes,
            filter: .all,
            searchText: "",
            sortOrder: [KeyPathComparator(\LucidProcess.cpuSortKey, order: .reverse)]
        )
        XCTAssertEqual(cleared.map(\.pid), [2, 1])
        XCTAssertTrue(ProcessListQuery.runSelfCheck())
    }

    func testProtectedOriginBlocksTermination() throws {
        XCTAssertTrue(ProcessOrigin.system.isProtected)
        XCTAssertFalse(ProcessOrigin.system.allowsTermination)
        XCTAssertTrue(ProcessOrigin.user.allowsTermination)
        XCTAssertTrue(ProcessOrigin.unknown.allowsTermination)
    }

    func testOriginLabels() throws {
        XCTAssertEqual(ProcessOrigin.system.label, "System")
        XCTAssertEqual(ProcessOrigin.user.label, "User")
        XCTAssertEqual(ProcessOrigin.unknown.label, "Unknown")
    }

    func testWeakDaemonHeuristicIsUnknown() throws {
        let result = ProcessDictionary.smartLookup(
            name: "somedaemonthingd",
            path: "/tmp/somedaemonthingd",
            nsAppName: nil
        )
        XCTAssertEqual(result.1, .unknown)
    }

    func testApplePathIsSystem() throws {
        let result = ProcessDictionary.smartLookup(
            name: "customd",
            path: "/usr/libexec/customd",
            nsAppName: nil
        )
        XCTAssertEqual(result.1, .system)
    }

    // MARK: - Kill Path Tests

    func testClassifyKillTargetsBlocksProtectedSystem() throws {
        let protected = makeProcess(origin: .system)
        let result = ProcessMonitor.classifyKillTargets([protected], confirmedRisky: true)

        XCTAssertTrue(result.allowed.isEmpty)
        XCTAssertTrue(result.risky.isEmpty)
        XCTAssertEqual(result.errors.count, 1)
        XCTAssertTrue(result.errors[0].contains("protected system process"))
    }

    func testClassifyKillTargetsUnknownOriginRequiresConfirmation() throws {
        let unknown = makeProcess(origin: .unknown, userID: geteuid())

        let unconfirmed = ProcessMonitor.classifyKillTargets([unknown], confirmedRisky: false)
        XCTAssertTrue(unconfirmed.allowed.isEmpty)
        XCTAssertEqual(unconfirmed.risky.count, 1)
        XCTAssertTrue(unconfirmed.errors[0].contains("confirmation required"))

        let confirmed = ProcessMonitor.classifyKillTargets([unknown], confirmedRisky: true)
        XCTAssertEqual(confirmed.allowed.count, 1)
        XCTAssertTrue(confirmed.errors.isEmpty)
    }

    func testClassifyKillTargetsForeignUserRequiresConfirmation() throws {
        let foreign = makeProcess(origin: .user, userID: geteuid() + 1)

        let unconfirmed = ProcessMonitor.classifyKillTargets([foreign], confirmedRisky: false)
        XCTAssertTrue(unconfirmed.allowed.isEmpty)
        XCTAssertEqual(unconfirmed.risky.count, 1)

        let confirmed = ProcessMonitor.classifyKillTargets([foreign], confirmedRisky: true)
        XCTAssertEqual(confirmed.allowed.count, 1)
    }

    @MainActor
    func testKillProcessesRefusesProtectedWithoutSignaling() async throws {
        let monitor = ProcessMonitor()
        let protected = makeProcess(origin: .system)

        let result = await monitor.killProcesses([protected])

        guard case .failure(let error) = result else {
            return XCTFail("Expected protected kill to fail")
        }
        XCTAssertEqual(error.errors.count, 1)
        XCTAssertTrue(error.errors[0].contains("protected system process"))
        XCTAssertTrue(error.riskyTargets.isEmpty)
        XCTAssertTrue(error.survivors.isEmpty)
    }

    @MainActor
    func testKillProcessesTerminatesSpawnedProcess() async throws {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/sleep")
        task.arguments = ["30"]
        try task.run()
        defer { if task.isRunning { task.terminate() } }

        let pid = task.processIdentifier
        let info = DarwinProcess.getProcessInfo(pid: pid)
        XCTAssertNotNil(info)

        let target = LucidProcess(
            identity: ProcessIdentity(pid: pid, startTime: info?.startTime ?? 0),
            name: "sleep",
            description: "Spawned test sleeper",
            cpuUsage: 0,
            memoryBytes: 0,
            origin: .user,
            exePath: "/bin/sleep",
            ports: [],
            userID: geteuid()
        )

        let monitor = ProcessMonitor()
        let result = await monitor.killProcesses([target])

        guard case .success = result else {
            return XCTFail("Expected kill to succeed, got \(result)")
        }
        XCTAssertFalse(DarwinProcess.isAlive(pid: pid))
    }

    @MainActor
    func testKillProcessesFailsForExitedProcess() async throws {
        let monitor = ProcessMonitor()
        // Unused pid: identity re-check must fail before any signal is sent.
        let stale = makeProcess(pid: 999_999, userID: geteuid())

        let result = await monitor.killProcesses([stale])

        guard case .failure(let error) = result else {
            return XCTFail("Expected kill of stale pid to fail")
        }
        XCTAssertTrue(error.errors[0].contains("no longer matches"))
    }

    func testUnavailableValuesAreNotPresentedAsZeroOrRoot() {
        let missing = makeProcess(cpuUsage: nil, memoryBytes: nil, userID: nil)
        let idle = makeProcess(cpuUsage: 0, memoryBytes: 0, userID: 0)
        XCTAssertEqual(missing.cpuFormatted, "—")
        XCTAssertEqual(missing.memoryFormatted, "—")
        XCTAssertEqual(missing.ownerFormatted, "Unavailable")
        XCTAssertNotEqual(missing.cpuFormatted, idle.cpuFormatted)
        XCTAssertNotEqual(missing.memoryFormatted, idle.memoryFormatted)
        XCTAssertEqual(idle.ownerFormatted, "0")
        XCTAssertTrue(ProcessMonitor.classifyKillTargets([missing], confirmedRisky: true).allowed.isEmpty)
    }

    func testFailedPortRefreshAndReusedPIDCannotAuthorize() {
        let original = ProcessIdentity(pid: 10, startTime: 900001)
        let replacement = ProcessIdentity(pid: 10, startTime: 900002)
        var observation = PortObservation(ports: [original: [8000]], observedAt: Date())
        XCTAssertTrue(observation.confirms(original, port: 8000))
        XCTAssertFalse(observation.confirms(replacement, port: 8000))
        XCTAssertFalse(observation.confirms(original, port: 8001))
        observation.error = "Scan failed"
        XCTAssertEqual(observation.ports[original], [8000])
        XCTAssertFalse(observation.confirms(original, port: 8000))
    }

    func testEmptyListenerScanIsCurrentButDiagnosticsStayFailures() throws {
        XCTAssertEqual(try PortScanner.classifyLsofExit(1, output: "").get(), "")
        XCTAssertThrowsError(try PortScanner.classifyLsofExit(1, output: "lsof: permission denied").get())
        XCTAssertThrowsError(try PortScanner.classifyLsofExit(1, output: "p123\\nn*:8080\\n").get())
        XCTAssertThrowsError(try PortScanner.classifyLsofExit(2, output: "").get())
    }

    func testMixedTerminationShowsEveryOutcome() {
        let risky = makeProcess(pid: 20)
        let survivor = makeProcess(pid: 30)
        let exited = makeProcess(pid: 40)
        let result = ProcessMonitor.KillErrors(errors: ["20: needs confirmation", "30: still running", "50: protected"],
                                               riskyTargets: [risky], survivors: [survivor], exited: [exited])
        XCTAssertTrue(result.needsSummary)
        for detail in ["20:", "30:", "50:", "40): exited"] {
            XCTAssertTrue(result.localizedDescription.contains(detail))
        }
    }

    func testIsAliveReportsExitedPidAsDead() throws {
        XCTAssertFalse(DarwinProcess.isAlive(pid: 999_999))
        XCTAssertTrue(DarwinProcess.isAlive(pid: getpid()))
    }
}
