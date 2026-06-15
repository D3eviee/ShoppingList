//
//  ContentView.swift
//  ShoppingList
//
//  Created by Hipolit Roszkowski on 12/06/2026.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var viewModel = ShoppingViewModel()
    @State private var newBasketName: String = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                ThemeManager.backgroundLight.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // INPUT AND BUTTON
                    HStack {
                        TextField("Nazwa koszyka...", text: $newBasketName)
                            .padding(16)
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
                        
                        Button(action: {
                            withAnimation(.spring()) {
                                viewModel.addBasket(name: newBasketName)
                                newBasketName = ""
                            }
                        }) {
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                                .padding(12)
                                .background(Color.purple)
                                .clipShape(Circle())
                                .shadow(color: Color.blue.opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                        .disabled(newBasketName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding()
                    
                    // BASKET LIST
                    if viewModel.baskets.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "cart.badge.questionmark")
                                .font(.system(size: 50))
                                .foregroundColor(.gray.opacity(0.5))
                            Text("Brak koszyków")
                                .font(.headline)
                                .foregroundColor(.gray)
                            Text("Dodaj swoją pierwszą listę")
                                .font(.subheadline)
                                .foregroundColor(.gray.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        Spacer()
                    } else {
                        List {
                            ForEach(viewModel.baskets) { basket in
                                ZStack {
                                    NavigationLink(destination: BasketDetailView(viewModel: viewModel, basketId: basket.id)) {
                                        EmptyView()
                                    }
                                    .opacity(0)
                                    
                                    // LIST ITEM
                                    HStack {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(basket.name)
                                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                                .foregroundColor(.white)
                                            
                                            Text("\(basket.items.count) pozycji")
                                                .font(.subheadline)
                                                .foregroundColor(.white.opacity(0.8))
                                        }
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    .padding()
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: ThemeManager.gradients[basket.themeIndex]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .cornerRadius(22)
                                    .shadow(color: ThemeManager.gradients[basket.themeIndex][0].opacity(0.3), radius: 8, x: 0, y: 5)
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            }
                            .onDelete(perform: viewModel.deleteBasket)
                        }
                        .listStyle(PlainListStyle())
                    }
                }
            }
            .navigationTitle("Koszyki")
            .preferredColorScheme(.light)
        }
    }
}

#Preview {
    ContentView()
}
