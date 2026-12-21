import CoreData
import XCTest
@testable import FieldVisits

final class FieldVisitsTests: XCTestCase {
    @MainActor
    func testRepositoryStoresVisitAndReturnsOnlyToday() throws {
        let container = try makeInMemoryContainer()
        let repository = CoreDataVisitRepository(context: container.viewContext)
        let today = Visit(
            shopName: "Corner Shop",
            outcome: .completed,
            note: "Owner asked for a follow-up",
            photoData: Data([0x01, 0x02, 0x03])
        )
        let yesterday = Visit(
            shopName: "Yesterday’s Shop",
            outcome: .noContact,
            note: "",
            visitedAt: Calendar.current.date(byAdding: .day, value: -1, to: .now)!
        )

        try repository.insert(today)
        try repository.insert(yesterday)

        let results = try repository.visitsForToday(referenceDate: .now)
        XCTAssertEqual(results, [today])
        XCTAssertEqual(results.first?.photoData, Data([0x01, 0x02, 0x03]))
    }

    @MainActor
    func testSyncStubCanBeRetriedAfterATransientFailure() async throws {
        let service = LocalSyncStub()
        let visit = Visit(shopName: "Corner Shop", outcome: .completed, note: "")

        do {
            try await service.sync(visit)
            XCTFail("The first simulated request should fail to demonstrate retry.")
        } catch let error as VisitSyncError {
            XCTAssertEqual(error, .simulatedOffline)
        }

        try await service.sync(visit)
    }

    @MainActor
    private func makeInMemoryContainer() throws -> NSPersistentContainer {
        let container = NSPersistentContainer(name: "FieldVisits")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]

        let loaded = expectation(description: "in-memory Core Data store loads")
        var loadError: Error?
        container.loadPersistentStores { _, error in
            loadError = error
            loaded.fulfill()
        }
        wait(for: [loaded], timeout: 5)
        if let loadError { throw loadError }
        return container
    }
}
