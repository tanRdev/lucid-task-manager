import Foundation

/// A failed refresh retains display data, never authorization to act.
struct PortObservation: Sendable {
    var ports: [ProcessIdentity: [UInt16]] = [:]
    var observedAt: Date?
    var error: String?

    func confirms(_ identity: ProcessIdentity, port: UInt16) -> Bool {
        error == nil && observedAt != nil && identity.startTime != 0 &&
            ports[identity]?.contains(port) == true
    }
}

actor PortScanner {
    private var cached = PortObservation()
    private let cacheTTL: TimeInterval = 15

    /// Blocking lsof runs on a dedicated GCD queue — never on the cooperative
    /// pool, where a 100ms–1s+ read would stall unrelated tasks.
    private let ioQueue = DispatchQueue(label: "com.tan.lucid.portscanner", qos: .utility)

    /// Separate queue for the watchdog — `ioQueue` is serial and blocked on
    /// the pipe read, so the timeout cannot fire from it.
    private static let timeoutQueue = DispatchQueue(label: "com.tan.lucid.portscanner.timeout")

    /// A wedged lsof would block `readDataToEndOfFile` forever; the sample
    /// task would never finish and the whole monitor would stop refreshing.
    private static let lsofTimeout: TimeInterval = 10

    /// Runs `lsof -iTCP -sTCP:LISTEN -n -P -F pn` and returns pid -> [port].
    /// Results are cached for 15 seconds since port bindings change infrequently.
    func getListeningPorts(forceRefresh: Bool = false) async -> PortObservation {
        if !forceRefresh, cached.error == nil, let timestamp = cached.observedAt,
           Date().timeIntervalSince(timestamp) < cacheTTL { return cached }

        // Serialization on the I/O queue also orders overlapping scans.
        let (started, result) = await withCheckedContinuation { continuation in
            ioQueue.async {
                let started = Date()
                continuation.resume(returning: (started, Self.runLsof()))
            }
        }
        switch result {
        case .failure(let error):
            cached.error = error.message
        case .success(let output):
            let scanStart = UInt64(started.timeIntervalSince1970 * 1_000_000)
            var verified: [ProcessIdentity: [UInt16]] = [:]
            for (pid, ports) in Self.parseLsofOutput(output) {
                // A process born during/after enumeration may have reused the PID.
                guard let birth = DarwinProcess.getProcessInfo(pid: pid)?.startTime,
                      birth > 0, birth < scanStart else { continue }
                verified[ProcessIdentity(pid: pid, startTime: birth)] = ports
            }
            cached = PortObservation(ports: verified, observedAt: started, error: nil)
        }
        return cached
    }

    enum LsofError: Error {
        case launchFailed(String)
        case nonZeroExit(Int32)
        case timedOut(TimeInterval)

        var message: String {
            switch self {
            case .launchFailed(let description):
                return "Failed to run lsof: \(description)"
            case .nonZeroExit(let status):
                return "Port scan failed (exit \(status))"
            case .timedOut(let timeout):
                return "Port scan timed out after \(Int(timeout))s"
            }
        }
    }

    private static func runLsof() -> Result<String, LsofError> {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/lsof")
        // -F pn: machine-readable field output (p = pid, n = name) instead of
        // whitespace-aligned columns, so parsing does not depend on field position.
        process.arguments = ["-iTCP", "-sTCP:LISTEN", "-n", "-P", "-F", "pn"]

        let pipe = Pipe()
        process.standardOutput = pipe
        // Drain both streams through one pipe: on exit 1, an entirely empty
        // result means no matching listeners, not an error with diagnostics.
        process.standardError = pipe

        do {
            try process.run()
        } catch {
            return .failure(.launchFailed(error.localizedDescription))
        }

        // Watchdog: kill lsof if the pipe read outlives the deadline.
        let watchdog = DispatchWorkItem { [process] in
            if process.isRunning { process.terminate() }
        }
        timeoutQueue.asyncAfter(deadline: .now() + lsofTimeout, execute: watchdog)

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        watchdog.cancel()

        if process.terminationReason == .uncaughtSignal {
            return .failure(.timedOut(lsofTimeout))
        }

        guard let output = String(data: data, encoding: .utf8) else {
            return .failure(.nonZeroExit(process.terminationStatus))
        }
        return classifyLsofExit(process.terminationStatus, output: output)
    }

    static func classifyLsofExit(_ status: Int32, output: String) -> Result<String, LsofError> {
        if status == 0 { return .success(output) }
        if status == 1 && output.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .success("")
        }
        return .failure(.nonZeroExit(status))
    }

    /// Parse `lsof -F pn` output. Each process record is a `p<pid>` line followed
    /// by one `n<name>` line per file descriptor, e.g.:
    /// ```
    /// p12345
    /// n*:3000
    /// n127.0.0.1:8080
    /// ```
    static func parseLsofOutput(_ output: String) -> [pid_t: [UInt16]] {
        var result: [pid_t: [UInt16]] = [:]
        var currentPID: pid_t?

        for line in output.split(separator: "\n") {
            guard let field = line.first else { continue }
            let value = line.dropFirst()

            switch field {
            case "p":
                currentPID = pid_t(value)
            case "n":
                guard let pid = currentPID else { continue }
                // Defend against a trailing annotation such as " (LISTEN)".
                let address = value.split(whereSeparator: { $0.isWhitespace }).first ?? value
                guard let colonIndex = address.lastIndex(of: ":") else { continue }
                let portString = address[address.index(after: colonIndex)...]
                if let port = UInt16(portString) {
                    result[pid, default: []].append(port)
                }
            default:
                continue
            }
        }

        for (pid, ports) in result {
            result[pid] = Array(Set(ports)).sorted()
        }

        return result
    }
}
