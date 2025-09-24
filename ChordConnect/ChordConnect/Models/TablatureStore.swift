import Foundation
import Combine

class TablatureStore: ObservableObject {
    @Published var savedTablatures: [Tablature] = []
    
    private let userDefaults = UserDefaults.standard
    private let tablaturesKey = "savedTablatures"
    
    init() {
        loadTablatures()
    }
    
    func saveTablature(_ tablature: Tablature) {
        if let index = savedTablatures.firstIndex(where: { $0.id == tablature.id }) {
            var updatedTablature = tablature
            updatedTablature.lastModified = Date()
            savedTablatures[index] = updatedTablature
        } else {
            savedTablatures.append(tablature)
        }
        persistTablatures()
    }
    
    func deleteTablature(_ tablature: Tablature) {
        savedTablatures.removeAll { $0.id == tablature.id }
        persistTablatures()
    }
    
    func updateTablature(_ tablature: Tablature) {
        if let index = savedTablatures.firstIndex(where: { $0.id == tablature.id }) {
            var updatedTablature = tablature
            updatedTablature.lastModified = Date()
            savedTablatures[index] = updatedTablature
            persistTablatures()
        }
    }
    
    private func loadTablatures() {
        guard let data = userDefaults.data(forKey: tablaturesKey) else { return }
        
        do {
            let decoder = JSONDecoder()
            savedTablatures = try decoder.decode([Tablature].self, from: data)
        } catch {
            print("Error loading tablatures: \(error)")
        }
    }
    
    private func persistTablatures() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(savedTablatures)
            userDefaults.set(data, forKey: tablaturesKey)
        } catch {
            print("Error saving tablatures: \(error)")
        }
    }
} 