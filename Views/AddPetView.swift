import SwiftUI

struct AddPetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var name = ""
    @State private var category: PetCategory = .reptile
    @State private var species = ""
    @State private var morph = ""
    @State private var acquisitionDate = Date()
    @State private var breeder = ""
    @State private var notes = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Pet Name", text: $name)
                    
                    Picker("Category", selection: $category) {
                        ForEach(PetCategory.allCases, id: \.self) { cat in
                            Text("\(cat.icon) \(cat.rawValue)").tag(cat)
                        }
                    }
                    
                    Picker("Species", selection: $species) {
                        Text("Select...").tag("")
                        if let speciesList = commonSpecies[category] {
                            ForEach(speciesList, id: \.self) { sp in
                                Text(sp).tag(sp)
                            }
                        }
                    }
                    
                    TextField("Morph / Color (optional)", text: $morph)
                }
                
                Section("Acquisition") {
                    DatePicker("Date Acquired", selection: $acquisitionDate, displayedComponents: .date)
                    
                    TextField("Breeder (optional)", text: $breeder)
                }
                
                Section("Notes") {
                    TextField("Additional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Pet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { savePet() }
                        .disabled(name.isEmpty || species.isEmpty)
                }
            }
        }
    }
    
    private func savePet() {
        let pet = Pet(context: viewContext)
        pet.id = UUID()
        pet.name = name
        pet.category = category.rawValue
        pet.species = species
        pet.morph = morph.isEmpty ? nil : morph
        pet.acquisitionDate = acquisitionDate
        pet.breeder = breeder.isEmpty ? nil : breeder
        pet.notes = notes.isEmpty ? nil : notes
        pet.createdAt = Date()
        
        DataController.shared.save()
        dismiss()
    }
}

#Preview {
    AddPetView()
        .environment(\.managedObjectContext, DataController.preview.container.viewContext)
}
