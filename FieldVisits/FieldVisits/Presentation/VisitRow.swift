import SwiftUI

struct VisitRow: View {
    let visit: Visit
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(visit.shopName)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer(minLength: 8)
                Text(visit.visitedAt, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(visit.outcome.title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            if !visit.note.isEmpty {
                Text(visit.note)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let photoData = visit.photoData {
                VisitPhotoThumbnail(data: photoData, height: 140)
            }
            HStack(spacing: 8) {
                syncIndicator
                Spacer()
                if visit.syncStatus == .failed {
                    Button(action: onRetry) {
                        Label("Retry", systemImage: "arrow.clockwise")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .accessibilityLabel("Retry sync for \(visit.shopName)")
                }
            }
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var syncIndicator: some View {
        switch visit.syncStatus {
        case .pending:
            Label("Waiting to sync", systemImage: "clock")
                .foregroundStyle(.secondary)
        case .syncing:
            ProgressView()
                .controlSize(.mini)
                .accessibilityLabel("Syncing")
            Text("Syncing")
                .foregroundStyle(.secondary)
        case .synced:
            Label("Synced", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .failed:
            Label("Sync failed", systemImage: "exclamationmark.circle.fill")
                .foregroundStyle(.orange)
                .accessibilityIdentifier("syncFailedStatus")
        }
    }
}
