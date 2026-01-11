import SwiftUI

struct AddFeedingView: View {
    let pet: Pet
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var foodType = ""
    @State private var quantity = ""
    @State private var accepted = true
    @State private var date = Date()
    @State private var notes = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Food Details") {
                    Picker("Food Type", selection: $foodType) {
                        Text("Select...").tag("")
                        ForEach(FeedingLog.commonFoodTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    
                    TextField("Quantity (e.g., 2 medium)", text: $quantity)
                    
                    Toggle("Accepted", isOn: $accepted)
                }
                
                Section("When") {
                    DatePicker("Date", selection: $date)
                }
                
                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Log Feeding")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveFeeding() }
                        .disabled(foodType.isEmpty)
                }
            }
        }
    }
    
    private func saveFeeding() {
        let feeding = FeedingLog(context: viewContext)
        feeding.id = UUID()
        feeding.foodType = foodType
        feeding.quantity = quantity.isEmpty ? nil : quantity
        feeding.accepted = accepted
        feeding.date = date
        feeding.notes = notes.isEmpty ? nil : notes
        feeding.pet = pet
        
        DataController.shared.save()
        dismiss()
    }
}

#Preview {
    AddFeedingView(pet: {
        let pet = Pet(context: DataController.preview.container.viewContext)
        pet.name = "Test Pet"
        return pet
    }())
    .environment(\.managedObjectContext, DataController.preview.container.viewContext)
}
