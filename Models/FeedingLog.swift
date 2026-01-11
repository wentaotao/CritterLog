import Foundation
import CoreData

/// Feeding log entry for a pet
@objc(FeedingLog)
public class FeedingLog: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID?
    @NSManaged public var date: Date?
    @NSManaged public var foodType: String?
    @NSManaged public var quantity: String?
    @NSManaged public var accepted: Bool
    @NSManaged public var notes: String?
    @NSManaged public var pet: Pet?
}

extension FeedingLog {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<FeedingLog> {
        return NSFetchRequest<FeedingLog>(entityName: "FeedingLog")
    }
    
    /// Common food types for exotic pets
    static let commonFoodTypes = [
        "Mouse (Pinky)",
        "Mouse (Fuzzy)", 
        "Mouse (Hopper)",
        "Mouse (Adult)",
        "Rat (Pinky)",
        "Rat (Fuzzy)",
        "Rat (Small)",
        "Rat (Medium)",
        "Rat (Large)",
        "Crickets",
        "Dubia Roaches",
        "Mealworms",
        "Superworms",
        "Hornworms",
        "Waxworms",
        "Fruit Flies",
        "Vegetables",
        "Fruits",
        "Commercial Diet"
    ]
    
    var dateDisplay: String {
        guard let date = date else { return "Unknown" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    var statusIcon: String {
        accepted ? "✅" : "❌"
    }
}
