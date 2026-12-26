import SwiftUI

struct OriginTag: View {
    let origin: ProcessOrigin

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(origin.label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Origin \(origin.label)")
    }

    private var color: Color {
        switch origin {
        case .system:
            return LucidTheme.originSystem
        case .user:
            return LucidTheme.originUser
        case .unknown:
            return LucidTheme.originUnknown
        }
    }
}
