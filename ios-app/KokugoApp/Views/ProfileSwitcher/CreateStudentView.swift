import SwiftUI
import SwiftData

struct CreateStudentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Level.sequenceOrder) private var levels: [Level]

    @State private var name = ""
    @State private var pin = ""
    @State private var selectedAvatar = "tortoise.fill"
    @State private var startingLevelCode = "7A"

    private let avatarOptions = ["tortoise.fill", "hare.fill", "leaf.fill", "star.fill", "flame.fill", "drop.fill"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Student name") {
                    TextField("Name", text: $name)
                }
                Section("Avatar") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3)) {
                        ForEach(avatarOptions, id: \.self) { symbol in
                            Button {
                                selectedAvatar = symbol
                            } label: {
                                Image(systemName: symbol)
                                    .font(.title)
                                    .frame(width: 56, height: 56)
                                    .background(selectedAvatar == symbol ? Color.blue.opacity(0.3) : Color.gray.opacity(0.1))
                                    .clipShape(Circle())
                            }
                        }
                    }
                }
                Section("Starting level") {
                    Picker("Level", selection: $startingLevelCode) {
                        ForEach(levels) { level in
                            Text("\(level.code) — \(level.displayName)").tag(level.code)
                        }
                    }
                }
                Section("4-digit PIN (optional)") {
                    TextField("PIN", text: $pin)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("Add student")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let repository = SwiftDataProfileRepository(context: modelContext)
                        _ = try? repository.createStudent(
                            name: name,
                            avatarSystemImageName: selectedAvatar,
                            startingLevelCode: startingLevelCode,
                            pin: pin.isEmpty ? nil : pin
                        )
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
