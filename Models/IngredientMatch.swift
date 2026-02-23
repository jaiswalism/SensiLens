import Foundation

struct IngredientMatch: Codable, Equatable, Hashable {
    let originalText: String
    let allergenMatched: String // e.g. "Milk"
    let confidence: Double // mostly 1.0 for dictionary matches
}
