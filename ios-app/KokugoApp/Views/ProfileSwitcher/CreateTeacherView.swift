import SwiftUI

struct CreateTeacherView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var pin = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Teacher name") {
                    TextField("Name", text: $name)
                }
                Section("6-digit PIN") {
                    TextField("PIN", text: $pin)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("Set up teacher")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let repository = SwiftDataProfileRepository(context: modelContext)
                        _ = try? repository.createTeacher(name: name, pin: pin)
                        dismiss()
                    }
                    .disabled(name.isEmpty || pin.count != 6)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
