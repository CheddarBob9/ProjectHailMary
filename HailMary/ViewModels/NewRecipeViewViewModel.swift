//
//  NewRecipeViewViewModel.swift
//  HailMary
//
//  Created by Emily Flowers on 10/4/26.
//

import Foundation
import SwiftData
public import Combine

class NewRecipeViewViewModel: ObservableObject {
    @Published var title = ""
    @Published var ingredients = [""]
    @Published var instructions = [""]
    @Published var notes = ""
    
    private var recipeToEdit: Recipe?
    
    var isEditing: Bool { recipeToEdit != nil }
    
    private var normalizedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // Allow for editing a recipe using existing data
    init(recipe: Recipe? = nil) {
        recipeToEdit = recipe
        if let recipe {
            title = recipe.title
            ingredients = recipe.ingredients.isEmpty ? [""] : recipe.ingredients
            instructions = recipe.instructions.isEmpty ? [""] : recipe.instructions
            notes = recipe.notes
        }
    }
    
    func save(modelContext: ModelContext) {
        guard canSave else { return }
        
        // Convert multiline strings to arrays
        let cleanedIngredients = ingredients
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let cleanedInstructions = instructions
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let cleanedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Either edit existing recipe or add new one
        if let recipe = recipeToEdit {
            // Edit existing
            recipe.title = normalizedTitle
            recipe.ingredients = cleanedIngredients
            recipe.instructions = cleanedInstructions
            recipe.notes = cleanedNotes
        } else {
            // Create new Recipe object
            let newRecipe = Recipe(
                title: normalizedTitle,
                ingredients: cleanedIngredients,
                instructions: cleanedInstructions,
                notes: cleanedNotes,
                image: ""
            )
            modelContext.insert(newRecipe)
        }
    }
    
    // Check if title is not empty
    var canSave: Bool {
        !normalizedTitle.isEmpty
    }
}
