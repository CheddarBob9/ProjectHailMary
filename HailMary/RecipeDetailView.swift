//
//  RecipeDetailView.swift
//  HailMary
//
//  Created by Robert Montgomery on 10/27/26.
//

internal import SwiftUI
import SwiftData

struct RecipeDetailView: View {
	let recipe: Recipe          // the recipe that was tapped
    
    @State private var showEditing = false

	var body: some View {
		List {
			Section("Ingredients") {
				ForEach(recipe.ingredients, id: \.self) { ingredient in
					Text(ingredient)
                        .foregroundStyle(Color("Text"))
				}
			}

			Section("Instructions") {
				ForEach(Array(recipe.instructions.enumerated()), id: \.offset) { index, step in
					HStack(alignment: .top) {
						Text("\(index + 1) ")
                            .foregroundStyle(Color("Text"))
                            .frame(width: 28, height: 28)
                            .background(Color("Buttons"))
                            .clipShape(Circle())
                        
                        Text(step)
                            .foregroundStyle(Color("Text"))
					}
                    .listRowSeparator(.hidden)
				}
			}
            .listRowBackground(Color.white)

			if !recipe.notes.isEmpty {
				Section("Notes") {
					Text(recipe.notes)
                        .foregroundStyle(Color("Text"))
				}
                .listRowBackground(Color.white)
			}
		}
        .scrollContentBackground(.hidden)
        .background(Color("Background"))
		.navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            Button("Edit") { showEditing = true }
        }
        .sheet(isPresented: $showEditing) {
            NewRecipeView(recipe: recipe, newRecipePresented: $showEditing)
        }
	}
}
