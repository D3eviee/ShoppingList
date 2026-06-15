//
//  ShoppingItem.swift
//  ShoppingList
//
//  Created by Hipolit Roszkowski on 15/06/2026.
//

import Foundation

struct ShoppingItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var isBought: Bool = false
}
