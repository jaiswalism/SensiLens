import Foundation

struct CustomSensitivity: Codable, Equatable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var keywords: [String]
}

struct SensitivityProfile: Codable, Equatable {
    var sensitivities: [String] // Curated categories (e.g. "Milk", "Peanut")
    var customSensitivities: [CustomSensitivity]
    
    init(sensitivities: [String] = [], customSensitivities: [CustomSensitivity] = []) {
        self.sensitivities = sensitivities
        self.customSensitivities = customSensitivities
    }
}
