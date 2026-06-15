//
//  BasketDetailView.swift
//  ShoppingList
//
//  Created by Hipolit Roszkowski on 15/06/2026.
//

import SwiftUI
import Combine

struct BasketDetailView: View {
    @ObservedObject var viewModel: ShoppingViewModel
    let basketId: UUID
    
    @State private var newItemName: String = ""
    @State private var showOnlyRemaining: Bool = false
    
        
    var body: some View {
        ZStack {
            ThemeManager.backgroundLight.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // INPUT HEADER
                HStack {
                    TextField("Nazwa pozycji...", text: $newItemName)
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)

                    Button(action: {
                        withAnimation(.spring()) {
                            viewModel.addItem(to: basketId, name: newItemName)
                            newItemName = ""
                        }
                    }) {
                        let gradientColors = ThemeManager.gradients[viewModel.getBasketTheme(id: basketId)]
                        Image(systemName: "plus")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(
                                LinearGradient(gradient: Gradient(colors: gradientColors), startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .clipShape(Circle())
                            .shadow(color: gradientColors[0].opacity(0.3), radius: 5, x: 0, y: 3)
                    }
                    .disabled(newItemName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
                
                // TOOLBAR
                HStack {
                    Toggle("Ukryj kupione", isOn: $showOnlyRemaining.animation())
                        .toggleStyle(SwitchToggleStyle(tint: ThemeManager.gradients[viewModel.getBasketTheme(id: basketId)][0]))
                        .font(.subheadline.bold())
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    Spacer()
                    
                    Button(action: {
                        withAnimation {
                            viewModel.clearAllItems(in: basketId)
                        }
                    }) {
                        Text("Wyczyść")
                            .font(.subheadline.bold())
                            .foregroundColor(.red)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
                
                // ITEM LIST
                List {
                    
                    let items = viewModel.getFilteredItems(basketId: basketId, showOnlyRemaining: showOnlyRemaining)
                    
                    if items.isEmpty {
                        Text(showOnlyRemaining ? "Nie masz już nic do kupienia!" : "Koszyk jest pusty.")
                            .font(.headline)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 40)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    
                    ForEach(items) { item in
                        HStack {
                            ZStack {
                                Circle()
                                    .strokeBorder(item.isBought ? Color.clear : Color.gray.opacity(0.4), lineWidth: 2)
                                    .background(
                                        Circle().fill(item.isBought ? ThemeManager.gradients[viewModel.getBasketTheme(id: basketId)][0] : Color.clear)
                                    )
                                    .frame(width: 24, height: 24)
                                
                                if item.isBought {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    viewModel.toggleItem(basketId: basketId, itemId: item.id)
                                }
                            }
                            
                            Text(item.name)
                                .font(.system(size: 16, weight: .medium))
                                .strikethrough(item.isBought, color: .gray)
                                .foregroundColor(item.isBought ? .gray : .primary)
                                .padding(.leading, 8)
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 2)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .padding(.vertical, 4)
                    }
                    .onDelete { offsets in
                        withAnimation {
                            let itemsToDelete = offsets.map { items[$0] }
                            for item in itemsToDelete {
                                viewModel.deleteItem(basketId: basketId, itemId: item.id)
                            }
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
        .navigationTitle(viewModel.getBasketName(id: basketId))
        .navigationBarTitleDisplayMode(.inline)
    }
}
