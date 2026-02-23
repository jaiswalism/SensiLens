import Foundation

struct ScannedProduct: Identifiable, Codable, Equatable {
    var id = UUID()
    let name: String
    let rawIngredientList: String
    let matches: [IngredientMatch]
    let timestamp: Date
    
    // Derived properties
    var hasAlerts: Bool {
        !matches.isEmpty
    }
}
