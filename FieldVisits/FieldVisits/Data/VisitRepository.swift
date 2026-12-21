import CoreData
import Foundation

@MainActor
protocol VisitRepository {
    func visitsForToday(referenceDate: Date) throws -> [Visit]
    func insert(_ visit: Visit) throws
    func updateSyncStatus(_ status: SyncStatus, for visitID: UUID) throws
}

@MainActor
final class CoreDataVisitRepository: VisitRepository {
    private let context: NSManagedObjectContext
    private let entityName = "VisitRecord"

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func visitsForToday(referenceDate: Date = .now) throws -> [Visit] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .day, for: referenceDate) else {
            return []
        }

        let request = NSFetchRequest<NSManagedObject>(entityName: entityName)
        request.predicate = NSPredicate(
            format: "visitedAt >= %@ AND visitedAt < %@",
            interval.start as NSDate,
            interval.end as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(key: "visitedAt", ascending: false)]

        return try context.fetch(request).compactMap(Self.makeVisit(from:))
    }

    func insert(_ visit: Visit) throws {
        let record = NSEntityDescription.insertNewObject(forEntityName: entityName, into: context)
        record.setValue(visit.id, forKey: "id")
        record.setValue(visit.shopName, forKey: "shopName")
        record.setValue(visit.outcome.rawValue, forKey: "outcome")
        record.setValue(visit.note, forKey: "note")
        record.setValue(visit.photoData, forKey: "photoData")
        record.setValue(visit.visitedAt, forKey: "visitedAt")
        record.setValue(visit.syncStatus.rawValue, forKey: "syncStatus")
        try context.save()
    }

    func updateSyncStatus(_ status: SyncStatus, for visitID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: entityName)
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", visitID as CVarArg)
        guard let record = try context.fetch(request).first else { return }
        record.setValue(status.rawValue, forKey: "syncStatus")
        try context.save()
    }

    private static func makeVisit(from record: NSManagedObject) -> Visit? {
        guard
            let id = record.value(forKey: "id") as? UUID,
            let shopName = record.value(forKey: "shopName") as? String,
            let outcomeRawValue = record.value(forKey: "outcome") as? String,
            let outcome = VisitOutcome(rawValue: outcomeRawValue),
            let visitedAt = record.value(forKey: "visitedAt") as? Date
        else {
            return nil
        }

        let statusRawValue = record.value(forKey: "syncStatus") as? String ?? SyncStatus.pending.rawValue
        let status = SyncStatus(rawValue: statusRawValue) ?? .pending
        let note = record.value(forKey: "note") as? String ?? ""
        let photoData = record.value(forKey: "photoData") as? Data
        return Visit(
            id: id,
            shopName: shopName,
            outcome: outcome,
            note: note,
            photoData: photoData,
            visitedAt: visitedAt,
            syncStatus: status
        )
    }
}
