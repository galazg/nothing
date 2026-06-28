import Foundation

struct Departure: Identifiable {
    let id = UUID()
    let lineNumber: String
    let destination: String
    let plannedTime: Date
    let expectedTime: Date
    let operator_: String

    var delay: Int {
        Int(expectedTime.timeIntervalSince(plannedTime) / 60)
    }

    var minutesUntilDeparture: Int {
        max(0, Int(expectedTime.timeIntervalSinceNow / 60))
    }

    var isDelayed: Bool { delay > 1 }
}
