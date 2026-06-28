import Foundation

class TransitService {
    static let shared = TransitService()
    private let baseURL = "http://v0.ovapi.nl"

    func fetchDepartures(stopCode: String) async throws -> [Departure] {
        let urlString = "\(baseURL)/stopareacode/\(stopCode)/departures"
        guard let url = URL(string: urlString) else {
            throw TransitError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw TransitError.serverError
        }

        let decoded = try JSONDecoder().decode(OVAPIStopResponse.self, from: data)

        let departures = decoded.values
            .flatMap { $0.passes.values }
            .compactMap { $0.toDeparture() }
            .filter { $0.minutesUntilDeparture <= 60 }
            .sorted { $0.expectedTime < $1.expectedTime }

        return departures
    }
}

enum TransitError: LocalizedError {
    case invalidURL
    case serverError

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid stop code"
        case .serverError: return "Could not reach transit server"
        }
    }
}
