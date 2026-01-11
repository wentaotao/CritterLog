import Foundation
import CoreData

/// Pet category enum
enum PetCategory: String, CaseIterable, Codable {
    case reptile = "Reptile"
    case amphibian = "Amphibian"
    case invertebrate = "Invertebrate"
    
    var icon: String {
        switch self {
        case .reptile: return "🦎"
        case .amphibian: return "🐸"
        case .invertebrate: return "🦂"
        }
    }
}

/// Common species by category
let commonSpecies: [PetCategory: [String]] = [
    .reptile: [
        "Ball Python",
        "Leopard Gecko",
        "Bearded Dragon",
        "Corn Snake",
        "Crested Gecko",
        "Blue Tongue Skink",
        "Boa Constrictor",
        "King Snake",
        "Hognose Snake",
        "Chameleon"
    ],
    .amphibian: [
        "Pacman Frog",
        "Axolotl",
        "Fire Belly Newt",
        "Dart Frog",
        "White's Tree Frog",
        "Tiger Salamander"
    ],
    .invertebrate: [
        "Tarantula",
        "Emperor Scorpion",
        "Giant Millipede",
        "Praying Mantis",
        "Hermit Crab"
    ]
]

// MARK: - Core Data Entity
@objc(Pet)
public class Pet: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var species: String?
    @NSManaged public var morph: String?
    @NSManaged public var category: String?
    @NSManaged public var acquisitionDate: Date?
    @NSManaged public var birthDate: Date?
    @NSManaged public var breeder: String?
    @NSManaged public var notes: String?
    @NSManaged public var photoData: Data?
    @NSManaged public var createdAt: Date?
    @NSManaged public var feedingLogs: NSSet?
}

// MARK: - Convenience Properties
extension Pet {
    var categoryEnum: PetCategory? {
        guard let cat = category else { return nil }
        return PetCategory(rawValue: cat)
    }
    
    var displayName: String {
        name ?? "Unnamed Pet"
    }
    
    var speciesDisplay: String {
        species ?? "Unknown Species"
    }
    
    var ageDisplay: String {
        guard let date = acquisitionDate else { return "Unknown" }
        let components = Calendar.current.dateComponents([.year, .month], from: date, to: Date())
        if let years = components.year, years > 0 {
            return "\(years) year\(years > 1 ? "s" : "")"
        } else if let months = components.month, months > 0 {
            return "\(months) month\(months > 1 ? "s" : "")"
        }
        return "< 1 month"
    }
}

// MARK: - Fetch Request
extension Pet {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Pet> {
        return NSFetchRequest<Pet>(entityName: "Pet")
    }
    
    static var allPetsFetchRequest: NSFetchRequest<Pet> {
        let request = fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Pet.name, ascending: true)]
        return request
    }
}
