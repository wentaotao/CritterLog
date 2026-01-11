import SwiftUI

struct PetDetailView: View {
    @ObservedObject var pet: Pet
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingAddFeeding = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header with photo
                petHeader
                
                // Quick Stats
                quickStatsSection
                
                // Recent Feedings
                recentFeedingsSection
                
                // Care Actions
                careActionsSection
            }
            .padding()
        }
        .navigationTitle(pet.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Edit Pet", systemImage: "pencil") {
                        // TODO: Edit pet
                    }
                    Button("Add Photo", systemImage: "camera") {
                        // TODO: Add photo
                    }
                    Divider()
                    Button("Delete Pet", systemImage: "trash", role: .destructive) {
                        // TODO: Delete confirmation
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddFeeding) {
            AddFeedingView(pet: pet)
        }
    }
    
    private var petHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                if let photoData = pet.photoData,
                   let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                } else {
                    Text(pet.categoryEnum?.icon ?? "🦎")
                        .font(.system(size: 50))
                }
            }
            
            VStack(spacing: 4) {
                Text(pet.speciesDisplay)
                    .font(.title3)
                    .fontWeight(.medium)
                
                if let morph = pet.morph, !morph.isEmpty {
                    Text(morph)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 10)
    }
    
    private var quickStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Stats")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(title: "Age", value: pet.ageDisplay, icon: "calendar")
                StatCard(title: "Feedings", value: "\(pet.feedingLogs?.count ?? 0)", icon: "fork.knife")
                StatCard(title: "Last Fed", value: lastFedDisplay, icon: "clock")
                StatCard(title: "Category", value: pet.categoryEnum?.rawValue ?? "Unknown", icon: "tag")
            }
        }
    }
    
    private var lastFedDisplay: String {
        guard let logs = pet.feedingLogs as? Set<FeedingLog>,
              let lastLog = logs.sorted(by: { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }).first,
              let date = lastLog.date else {
            return "Never"
        }
        
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    private var recentFeedingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Feedings")
                    .font(.headline)
                
                Spacer()
                
                Button("Add") {
                    showingAddFeeding = true
                }
                .font(.subheadline)
            }
            
            if let logs = pet.feedingLogs as? Set<FeedingLog>, !logs.isEmpty {
                let sortedLogs = logs.sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
                
                ForEach(sortedLogs.prefix(5)) { log in
                    FeedingLogRow(log: log)
                }
            } else {
                ContentUnavailableView {
                    Label("No Feedings", systemImage: "fork.knife")
                } description: {
                    Text("Log your pet's first feeding")
                }
                .frame(height: 100)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 10)
    }
    
    private var careActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ActionButton(title: "Log Feeding", icon: "fork.knife", color: .green) {
                    showingAddFeeding = true
                }
                ActionButton(title: "Log Weight", icon: "scalemass", color: .blue) {
                    // TODO: Log weight
                }
                ActionButton(title: "Log Shed", icon: "arrow.triangle.2.circlepath", color: .orange) {
                    // TODO: Log shed
                }
                ActionButton(title: "Add Note", icon: "note.text", color: .purple) {
                    // TODO: Add note
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.green)
            
            Text(value)
                .font(.headline)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 5)
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                
                Text(title)
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(color.opacity(0.1))
            .foregroundStyle(color)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

struct FeedingLogRow: View {
    let log: FeedingLog
    
    var body: some View {
        HStack {
            Text(log.statusIcon)
            
            VStack(alignment: .leading) {
                Text(log.foodType ?? "Unknown")
                    .font(.subheadline)
                
                Text(log.dateDisplay)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if let quantity = log.quantity, !quantity.isEmpty {
                Text(quantity)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.1))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        PetDetailView(pet: {
            let pet = Pet(context: DataController.preview.container.viewContext)
            pet.id = UUID()
            pet.name = "Monty"
            pet.species = "Ball Python"
            pet.morph = "Pastel"
            pet.category = "Reptile"
            pet.acquisitionDate = Calendar.current.date(byAdding: .month, value: -6, to: Date())
            return pet
        }())
    }
    .environment(\.managedObjectContext, DataController.preview.container.viewContext)
}
