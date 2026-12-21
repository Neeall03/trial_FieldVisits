import Foundation

enum VisitSyncError: Error, Equatable {
    case simulatedOffline
}

@MainActor
protocol VisitSyncing {
    func sync(_ visit: Visit) async throws
}

/// A local stand-in for a server. The first request for each visit fails to
/// represent an intermittent connection; retrying the same visit succeeds.
@MainActor
final class LocalSyncStub: VisitSyncing {
    private var attemptsByVisitID: [UUID: Int] = [:]

    func sync(_ visit: Visit) async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        let attempt = (attemptsByVisitID[visit.id] ?? 0) + 1
        attemptsByVisitID[visit.id] = attempt
        if attempt == 1 {
            throw VisitSyncError.simulatedOffline
        }
    }
}
