import SwiftUI

struct SettingsView: View {
    @AppStorage("stopCode") var stopCode = "54430880"
    @AppStorage("stopLabel") var stopLabel = "Utrecht, Kanaleneiland"
    @AppStorage("filterLines") var filterLines = ""
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Stop label") {
                        TextField("My stop", text: $stopLabel)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Stop area code") {
                        TextField("e.g. 54430880", text: $stopCode)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numbersAndPunctuation)
                    }
                } header: {
                    Text("Your stop")
                } footer: {
                    Text("Find your stop code at v0.ovapi.nl/stopareacode/ or via the 9292 website. For Kanaleneiland the default should work.")
                }

                Section {
                    LabeledContent("Line filter") {
                        TextField("e.g. 102, 107 (blank = all)", text: $filterLines)
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text("Filter")
                } footer: {
                    Text("Only show these line numbers. Leave blank to show all lines from the stop.")
                }

                Section {
                    Link("Open OVapi stop browser",
                         destination: URL(string: "http://v0.ovapi.nl/stopareacode/")!)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
