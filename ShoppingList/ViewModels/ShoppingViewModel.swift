//
//  ShoppingViewModel.swift
//  ShoppingList
//
//  Created by Hipolit Roszkowski on 15/06/2026.
//

import SwiftUI
import Combine

class ShoppingViewModel: ObservableObject {
    @Published var baskets: [ShoppingBasket] = [] {
        didSet {
            saveToUserDefaults()
        }
    }
    
    private let userDefaultsKey = "SavedShoppingBaskets"
    
    init() {
        loadFromUserDefaults()
    }
    
    // LOCAL STORAGE
    private func saveToUserDefaults() {
        if let encodedData = try? JSONEncoder().encode(baskets) {
            UserDefaults.standard.set(encodedData, forKey: userDefaultsKey)
        }
    }
    
    private func loadFromUserDefaults() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let decodedBaskets = try? JSONDecoder().decode([ShoppingBasket].self, from: data) else {
            self.baskets = [] // Jeśli brak zapisów, startujemy z pustą tablicą
            return
        }
        self.baskets = decodedBaskets
    }
    
    // BASKET MANAGEMENT
    
    func addBasket(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        baskets.append(ShoppingBasket(name: trimmed))
    }
    
    func deleteBasket(at offsets: IndexSet) {
        baskets.remove(atOffsets: offsets)
    }
    
    // BASKET ITEMS MANAGEMENT
    
    func addItem(to basketId: UUID, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        if let index = getBasketIndex(id: basketId) {
            baskets[index].items.append(ShoppingItem(name: trimmed))
        }
    }
    
    func toggleItem(basketId: UUID, itemId: UUID) {
        if let bIndex = getBasketIndex(id: basketId),
           let iIndex = baskets[bIndex].items.firstIndex(where: { $0.id == itemId }) {
            baskets[bIndex].items[iIndex].isBought.toggle()
        }
    }
    
    func deleteItem(basketId: UUID, itemId: UUID) {
        if let bIndex = getBasketIndex(id: basketId) {
            baskets[bIndex].items.removeAll(where: { $0.id == itemId })
        }
    }
    
    func clearAllItems(in basketId: UUID) {
        if let index = getBasketIndex(id: basketId) {
            baskets[index].items.removeAll()
        }
    }
    
    // HELPER FUNCTIONS
    
    private func getBasketIndex(id: UUID) -> Int? {
        return baskets.firstIndex(where: { $0.id == id })
    }
    
    func getFilteredItems(basketId: UUID, showOnlyRemaining: Bool) -> [ShoppingItem] {
        guard let index = getBasketIndex(id: basketId) else { return [] }
        let items = baskets[index].items
        return showOnlyRemaining ? items.filter { !$0.isBought } : items
    }
    
    func getBasketTheme(id: UUID) -> Int {
        guard let index = getBasketIndex(id: id) else { return 0 }
        return baskets[index].themeIndex
    }
    
    func getBasketName(id: UUID) -> String {
        guard let index = getBasketIndex(id: id) else { return "Koszyk" }
        return baskets[index].name
    }
}
