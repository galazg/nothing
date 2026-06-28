import SwiftUI

struct DepartureRowView: View {
    let departure: Departure
    @State private var now = Date()

    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 14) {
            // Line badge
            Text(departure.lineNumber)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 50, height: 36)
                .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 10))

            // Destination
            VStack(alignment: .leading, spacing: 2) {
                Text(departure.destination)
                    .font(.body)
                    .fontWeight(.medium)
                    .lineLimit(1)

                if departure.isDelayed {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.caption2)
                        Text("+\(departure.delay) min")
                            .font(.caption)
                    }
                    .foregroundStyle(.orange)
                }
            }

            Spacer()

            // Countdown
            VStack(alignment: .trailing, spacing: 2) {
                let mins = departure.minutesUntilDeparture
                if mins == 0 {
                    Text("Now")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.green)
                } else {
                    Text("\(mins)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(mins <= 2 ? .orange : .primary)
                    + Text(" min")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(.secondary)
                }

                Text(departure.plannedTime, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
        .onReceive(timer) { _ in now = Date() }
    }
}
