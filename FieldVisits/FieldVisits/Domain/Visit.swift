import Foundation

enum VisitOutcome: String, CaseIterable, Identifiable, Codable {
    case completed
    case noContact
    case followUp

    var id: String { rawValue }

    var title: String {
        switch self {
        case .completed: "Visited"
        case .noContact: "No contact"
        case .followUp: "Follow up"
        }
    }
}

enum SyncStatus: String, Codable {
    case pending
    case syncing
    case synced
    case failed
}

struct Visit: Identifiable, Equatable, Codable {
    let id: UUID
    var shopName: String
    var outcome: VisitOutcome
    var note: String
    var photoData: Data?
    var visitedAt: Date
    var syncStatus: SyncStatus

    init(
        id: UUID = UUID(),
        shopName: String,
        outcome: VisitOutcome,
        note: String,
        photoData: Data? = nil,
        visitedAt: Date = .now,
        syncStatus: SyncStatus = .pending
    ) {
        self.id = id
        self.shopName = shopName
        self.outcome = outcome
        self.note = note
        self.photoData = photoData
        self.visitedAt = visitedAt
        self.syncStatus = syncStatus
    }
}
