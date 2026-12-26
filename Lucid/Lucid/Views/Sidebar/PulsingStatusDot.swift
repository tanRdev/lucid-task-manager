import SwiftUI

/// Static live/paused indicator. A continuous TimelineView pulse kept the
/// sidebar redrawing for the whole session without adding useful information.
struct PulsingStatusDot: View {
    @Environment(ProcessMonitor.self) var monitor

    var body: some View {
        Circle()
            .fill(monitor.isRunning ? LucidTheme.statusSuccess : Color.secondary)
            .frame(width: 6, height: 6)
            .accessibilityHidden(true)
    }
}
