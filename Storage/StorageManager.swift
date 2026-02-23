import Foundation
import SwiftUI

/// Manages local persistence for SensiLens without requiring cloud sync or accounts.
@MainActor
final class StorageManager: ObservableObject {
    
    static let shared = StorageManager()
    
    // In-memory representations
    @Published var profile: SensitivityProfile = SensitivityProfile()
    @Published var scanHistory: [ScannedProduct] = []
    
    private let userDefaultsProfileKey = "SensiLens.Profile"
    
    init() {
        loadProfile()
        loadHistory()
    }
    
    // MARK: - Profile Management
    
    func saveProfile(_ newProfile: SensitivityProfile) {
        self.profile = newProfile
        if let encoded = try? JSONEncoder().encode(newProfile) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsProfileKey)
        }
    }
    
    private func loadProfile() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsProfileKey),
           let savedProfile = try? JSONDecoder().decode(SensitivityProfile.self, from: data) {
            self.profile = savedProfile
        }
    }
    
    // MARK: - History Management
    
    private var historyFileURL: URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("SensiLens_ProductMemory.json")
    }
    
    func saveScan(_ product: ScannedProduct) {
        // Find if product already exists to avoid exact duplicates
        if !scanHistory.contains(where: { $0.rawIngredientList == product.rawIngredientList }) {
            scanHistory.insert(product, at: 0) // Newest first
            persistHistory()
        }
    }
    
    func deleteScan(withId id: UUID) {
        scanHistory.removeAll(where: { $0.id == id })
        persistHistory()
    }
    
    private func persistHistory() {
        do {
            let data = try JSONEncoder().encode(scanHistory)
            try data.write(to: historyFileURL, options: .atomic)
        } catch {
            print("Failed to save product memory: \(error)")
        }
    }
    
    private func loadHistory() {
        guard FileManager.default.fileExists(atPath: historyFileURL.path) else { return }
        do {
            let data = try Data(contentsOf: historyFileURL)
            let loaded = try JSONDecoder().decode([ScannedProduct].self, from: data)
            self.scanHistory = loaded
        } catch {
            print("Failed to load product memory: \(error)")
        }
    }
}
