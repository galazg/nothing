import SwiftUI

@MainActor
class DepartureViewModel: ObservableObject {
    @Published var departures: [Departure] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastUpdated: Date?

    private var refreshTask: Task<Void, Never>?

    func load(stopCode: String, filterLines: String) {
        refreshTask?.cancel()
        refreshTask = Task {
            await fetch(stopCode: stopCode, filterLines: filterLines)
        }
    }

    func startAutoRefresh(stopCode: String, filterLines: String) {
        refreshTask?.cancel()
        refreshTask = Task {
            while !Task.isCancelled {
                await fetch(stopCode: stopCode, filterLines: filterLines)
                try? await Task.sleep(for: .seconds(30))
            }
        }
    }

    func stopAutoRefresh() {
        refreshTask?.cancel()
    }

    private func fetch(stopCode: String, filterLines: String) async {
        guard !stopCode.isEmpty else { return }
        isLoading = departures.isEmpty
        errorMessage = nil

        do {
            var results = try await TransitService.shared.fetchDepartures(stopCode: stopCode)

            let lines = filterLines
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }

            if !lines.isEmpty {
                results = results.filter { lines.contains($0.lineNumber) }
            }

            departures = Array(results.prefix(10))
            lastUpdated = Date()
        } catch {
            if departures.isEmpty {
                errorMessage = error.localizedDescription
            }
        }

        isLoading = false
    }
}

struct DepartureListView: View {
    @AppStorage("stopCode") var stopCode = "54430880"
    @AppStorage("stopLabel") var stopLabel = "Utrecht, Kanaleneiland"
    @AppStorage("filterLines") var filterLines = ""
    @StateObject private var vm = DepartureViewModel()
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading {
                    ProgressView("Loading departures…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = vm.errorMessage {
                    ContentUnavailableView(
                        "No departures",
                        systemImage: "bus",
                        description: Text(error)
                    )
                } else if vm.departures.isEmpty {
                    ContentUnavailableView(
                        "No upcoming buses",
                        systemImage: "bus",
                        description: Text("No buses in the next 60 minutes")
                    )
                } else {
                    List(vm.departures) { departure in
                        DepartureRowView(departure: departure)
                    }
                    .listStyle(.plain)
                    .refreshable {
                        vm.load(stopCode: stopCode, filterLines: filterLines)
                    }
                }
            }
            .navigationTitle(stopLabel)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if let updated = vm.lastUpdated {
                        Text(updated, style: .time)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showSettings, onDismiss: {
                vm.load(stopCode: stopCode, filterLines: filterLines)
            }) {
                SettingsView()
            }
        }
        .onAppear {
            vm.startAutoRefresh(stopCode: stopCode, filterLines: filterLines)
        }
        .onDisappear {
            vm.stopAutoRefresh()
        }
    }
}
