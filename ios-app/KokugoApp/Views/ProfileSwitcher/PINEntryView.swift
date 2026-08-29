import SwiftUI

struct PINEntryView: View {
    var title: String
    var expectedLength: Int
    var verify: (String) throws -> Bool
    var onSuccess: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var digits: [String] = []
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 24) {
            Text(title)
                .font(.title2.bold())

            Text(String(repeating: "●", count: digits.count) + String(repeating: "○", count: max(0, expectedLength - digits.count)))
                .font(.system(size: 32))
                .tracking(8)

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.callout)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
                ForEach(1...9, id: \.self) { number in
                    numberButton(number)
                }
                Color.clear
                numberButton(0)
                Button {
                    if !digits.isEmpty { digits.removeLast() }
                } label: {
                    Image(systemName: "delete.left")
                        .font(.title)
                        .frame(width: 64, height: 64)
                }
            }
            .frame(maxWidth: 280)

            Button("Cancel", role: .cancel) { dismiss() }
        }
        .padding(32)
    }

    private func numberButton(_ number: Int) -> some View {
        Button {
            guard digits.count < expectedLength else { return }
            digits.append(String(number))
            errorMessage = nil
            if digits.count == expectedLength {
                submit()
            }
        } label: {
            Text("\(number)")
                .font(.title)
                .frame(width: 64, height: 64)
                .background(Color.gray.opacity(0.15))
                .clipShape(Circle())
        }
    }

    private func submit() {
        let pin = digits.joined()
        do {
            if try verify(pin) {
                onSuccess()
                dismiss()
            } else {
                errorMessage = "Incorrect PIN"
                digits.removeAll()
            }
        } catch {
            errorMessage = "Something went wrong"
            digits.removeAll()
        }
    }
}
