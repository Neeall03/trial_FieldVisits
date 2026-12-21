//
//  FieldVisitsApp.swift
//  FieldVisits
//
//  Created by Nilaykumar Sevak on 12/21/26.
//

import SwiftUI
import CoreData

@main
struct FieldVisitsApp: App {
    @StateObject private var viewModel: VisitsViewModel

    init() {
        let persistenceController = PersistenceController.shared
        let repository = CoreDataVisitRepository(context: persistenceController.container.viewContext)
        _viewModel = StateObject(
            wrappedValue: VisitsViewModel(repository: repository, syncService: LocalSyncStub())
        )
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
