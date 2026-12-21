import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: VisitsViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.visits.isEmpty {
                    emptyState
                } else {
                    List {
                        Section {
                            ForEach(viewModel.visits) { visit in
                                VisitRow(visit: visit) {
                                    viewModel.retrySync(for: visit)
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                            }
                        } header: {
                            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                                .textCase(nil)
                                .font(.subheadline.weight(.medium))
                        }
                    }
                    .listStyle(.plain)
                    .accessibilityIdentifier("todayVisitsList")
                }
            }
            .background(.background)
            .navigationTitle("Today’s visits")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        NewVisitView()
                    } label: {
                        Label("Log visit", systemImage: "plus")
                    }
                    .accessibilityIdentifier("addVisitButton")
                }
            }
            .onAppear(perform: viewModel.refresh)
            .alert("Something went wrong", isPresented: errorIsPresented) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "Please try again.")
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No visits yet", systemImage: "storefront")
        } description: {
            Text("Log your first shop visit. It will be saved on this phone, even without signal.")
        } actions: {
            NavigationLink {
                NewVisitView()
            } label: {
                Label("Log a visit", systemImage: "plus")
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("emptyStateAddVisitButton")
        }
    }

    private var errorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

