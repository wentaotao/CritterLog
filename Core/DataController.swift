import Foundation
import CoreData

/// Core Data controller for managing persistent storage
class DataController: ObservableObject {
    static let shared = DataController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "CritterLog")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Failed to load Core Data: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    // MARK: - Preview Helper
    static var preview: DataController = {
        let controller = DataController(inMemory: true)
        let context = controller.container.viewContext
        
        // Create sample pets for preview
        let pet1 = Pet(context: context)
        pet1.id = UUID()
        pet1.name = "Monty"
        pet1.species = "Ball Python"
        pet1.morph = "Pastel"
        pet1.category = "Reptile"
        pet1.acquisitionDate = Calendar.current.date(byAdding: .month, value: -6, to: Date())
        pet1.createdAt = Date()
        
        let pet2 = Pet(context: context)
        pet2.id = UUID()
        pet2.name = "Spike"
        pet2.species = "Leopard Gecko"
        pet2.category = "Reptile"
        pet2.acquisitionDate = Calendar.current.date(byAdding: .year, value: -1, to: Date())
        pet2.createdAt = Date()
        
        try? context.save()
        return controller
    }()
    
    // MARK: - CRUD Operations
    
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Failed to save context: \(error)")
            }
        }
    }
    
    func delete(_ object: NSManagedObject) {
        container.viewContext.delete(object)
        save()
    }
}
