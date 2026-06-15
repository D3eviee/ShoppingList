//
//  ShoppingBasket.swift
//  ShoppingList
//
//  Created by Hipolit Roszkowski on 15/06/2026.
//

import Foundation

struct ShoppingBasket: Identifiable, Codable {
    var id = UUID()
    var name: String
    var items: [ShoppingItem] = []
    var themeIndex: Int = Int.random(in: 0...4)
}
