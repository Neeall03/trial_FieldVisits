import Combine
import Foundation

@MainActor
final class VisitsViewModel: ObservableObject {
    @Published private(set) var visits: [Visit] = []
    @Published var errorMessage: String?

    private let repository: VisitRepository
    private let syncService: VisitSyncing

    init(repository: VisitRepository, syncService: VisitSyncing) {
        self.repository = repository
        self.syncService = syncService
    }

    func refresh() {
        do {
            visits = try repository.visitsForToday(referenceDate: .now)
        } catch {
            errorMessage = "Your visits couldn’t be loaded. Please try again."
        }
    }

    @discardableResult
    func addVisit(shopName: String, outcome: VisitOutcome, note: String, photoData: Data? = nil) -> Bool {
        let cleanedName = shopName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedName.isEmpty else { return false }

        let visit = Visit(
            shopName: cleanedName,
            outcome: outcome,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            photoData: photoData
        )

        do {
            try repository.insert(visit)
            refresh()
            Task { await syncVisit(visit) }
            return true
        } catch {
            errorMessage = "This visit couldn’t be saved on your phone. Please try again."
            return false
        }
    }

    func retrySync(for visit: Visit) {
        guard visit.syncStatus == .failed || visit.syncStatus == .pending else { return }
        Task { await syncVisit(visit) }
    }

    private func syncVisit(_ visit: Visit) async {
        setStatus(.syncing, for: visit.id)
        do {
            try await syncService.sync(visit)
            try repository.updateSyncStatus(.synced, for: visit.id)
            refresh()
        } catch {
            do {
                try repository.updateSyncStatus(.failed, for: visit.id)
                refresh()
            } catch {
                errorMessage = "The visit is saved, but its sync status couldn’t be updated."
            }
        }
    }

    private func setStatus(_ status: SyncStatus, for visitID: UUID) {
        do {
            try repository.updateSyncStatus(status, for: visitID)
            refresh()
        } catch {
            errorMessage = "The visit is saved, but its sync status couldn’t be updated."
        }
    }
}
