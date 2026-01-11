import SwiftUI

struct PetListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(fetchRequest: Pet.allPetsFetchRequest)
    private var pets: FetchedResults<Pet>
    
    @State private var showingAddPet = false
    @State private var searchText = ""
    
    var filteredPets: [Pet] {
        if searchText.isEmpty {
            return Array(pets)
        }
        return pets.filter { pet in
            pet.displayName.localizedCaseInsensitiveContains(searchText) ||
            pet.speciesDisplay.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if pets.isEmpty {
                    emptyStateView
                } else {
                    petListContent
                }
            }
            .navigationTitle("My Pets")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddPet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddPet) {
                AddPetView()
            }
        }
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Pets Yet", systemImage: "pawprint")
        } description: {
            Text("Add your first exotic pet to start tracking their care.")
        } actions: {
            Button("Add Pet") {
                showingAddPet = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
        }
    }
    
    private var petListContent: some View {
        List {
            ForEach(filteredPets) { pet in
                NavigationLink(destination: PetDetailView(pet: pet)) {
                    PetRowView(pet: pet)
                }
            }
            .onDelete(perform: deletePets)
        }
        .searchable(text: $searchText, prompt: "Search pets")
        .listStyle(.insetGrouped)
    }
    
    private func deletePets(at offsets: IndexSet) {
        for index in offsets {
            let pet = filteredPets[index]
            DataController.shared.delete(pet)
        }
    }
}

// MARK: - Pet Row View
struct PetRowView: View {
    let pet: Pet
    
    var body: some View {
        HStack(spacing: 12) {
            // Pet Photo or Placeholder
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                if let photoData = pet.photoData,
                   let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                } else {
                    Text(pet.categoryEnum?.icon ?? "🦎")
                        .font(.title2)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(pet.displayName)
                    .font(.headline)
                
                Text(pet.speciesDisplay)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                if let morph = pet.morph, !morph.isEmpty {
                    Text(morph)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(pet.ageDisplay)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    PetListView()
        .environment(\.managedObjectContext, DataController.preview.container.viewContext)
}
