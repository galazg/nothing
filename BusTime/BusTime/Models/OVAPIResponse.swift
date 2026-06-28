import Foundation

// OVapi response shape: { "<TimingPointCode>": { "Passes": { "<journeyKey>": <Pass> } } }
typealias OVAPIStopResponse = [String: StopData]

struct StopData: Decodable {
    let passes: [String: Pass]

    enum CodingKeys: String, CodingKey {
        case passes = "Passes"
    }
}

struct Pass: Decodable {
    let linePublicNumber: String
    let destinationName50: String
    let expectedArrivalTime: String?
    let targetArrivalTime: String?
    let expectedDepartureTime: String?
    let targetDepartureTime: String?
    let operatorCode: String

    enum CodingKeys: String, CodingKey {
        case linePublicNumber = "LinePublicNumber"
        case destinationName50 = "DestinationName50"
        case expectedArrivalTime = "ExpectedArrivalTime"
        case targetArrivalTime = "TargetArrivalTime"
        case expectedDepartureTime = "ExpectedDepartureTime"
        case targetDepartureTime = "TargetDepartureTime"
        case operatorCode = "OperatorCode"
    }

    func toDeparture() -> Departure? {
        let formatter = ISO8601DateFormatter()

        let rawExpected = expectedDepartureTime ?? expectedArrivalTime ?? ""
        let rawPlanned = targetDepartureTime ?? targetArrivalTime ?? ""

        guard
            let expected = formatter.date(from: rawExpected),
            let planned = formatter.date(from: rawPlanned)
        else { return nil }

        guard expected > Date() else { return nil }

        return Departure(
            lineNumber: linePublicNumber,
            destination: destinationName50,
            plannedTime: planned,
            expectedTime: expected,
            operator_: operatorCode
        )
    }
}
