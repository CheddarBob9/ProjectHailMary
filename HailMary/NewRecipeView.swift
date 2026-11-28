//
//  NewRecipeView.swift
//  HailMary
//
//  Created by Emily Flowers on 10/4/26.
//

internal import SwiftUI
import SwiftData

struct NewRecipeView: View {
    @StateObject private var viewModel = NewRecipeViewViewModel()
    @Binding var newRecipePresented: Bool
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
	
	enum Field: Hashable {
		case ingredient(Int)
		case step(Int)
	}
	
	@FocusState private var focusedField: Field?
    init(recipe: Recipe? = nil, newRecipePresented: Binding<Bool>) {
        _viewModel = StateObject(wrappedValue: NewRecipeViewViewModel(recipe: recipe))
        _newRecipePresented = newRecipePresented
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Title field
                Section {
                    TextField("Enter recipe name", text: $viewModel.title)
                        .foregroundStyle(Color("Text"))
                        .listRowBackground(Color.white)
                } header: {
                    Text("Recipe Title")
                        .padding(.top, 10)
                }
                                
                // Ingredients fields
                Section("Ingredients") {
                    ForEach(viewModel.ingredients.indices, id: \.self) { index in
                        TextField("Ingredient", text: $viewModel.ingredients[index])
                            .focused($focusedField, equals: .ingredient(index))
                            .foregroundStyle(Color("Text"))
                            .listRowBackground(Color.white)
                    }
                    .onDelete { offsets in viewModel.ingredients.remove(atOffsets: offsets)
                    }
                    
                    Button {
                        viewModel.ingredients.append("")
                        let newIndex = viewModel.ingredients.count - 1
                        DispatchQueue.main.async {
                            focusedField = .ingredient(newIndex)
                        }
                    } label: {
                        Label("Add Ingredient", systemImage: "plus.circle")
                            .foregroundStyle(Color("Text"))
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .listRowBackground(Color("Buttons"))
                }
                
                // Instructions fields
                Section("Instructions") {
                    ForEach(viewModel.instructions.indices, id: \.self) { index in
                        TextField("Step", text: $viewModel.instructions[index])
                            .focused($focusedField, equals: .step(index))
                            .foregroundStyle(Color("Text"))
                            .listRowBackground(Color.white)
                    }
                    .onDelete { offsets in
                        viewModel.instructions.remove(atOffsets: offsets)
                    }
                    
                    Button {
                        viewModel.instructions.append("")
                        let newIndex = viewModel.instructions.count - 1
                        DispatchQueue.main.async {
                            focusedField = .step(newIndex)
                        }
                    } label: {
                        Label("Add Step", systemImage: "plus.circle")
                            .foregroundStyle(Color("Text"))
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .listRowBackground(Color("Buttons"))
                }
                
                // Notes
                Section("Notes") {
                    TextField("Add notes...", text: $viewModel.notes)
                        .foregroundStyle(Color("Text"))
                        .listRowBackground(Color.white)
                }
            }
            // Title for screen editing or adding new
            .scrollContentBackground(.hidden)
            .background(Color("Background"))
            .navigationTitle(viewModel.isEditing ? "Edit Recipe" : "Add New Recipe")
            .tint(Color("SageGreen"))
            // Buttons at top for cancel or save
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        // Discard changes and dismiss
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        // Call save method and dismiss Add Recipe popup
                        viewModel.save(modelContext: modelContext)
                        dismiss()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color("SageGreen"))
                    .foregroundStyle(Color.white)
                    .disabled(!viewModel.canSave) // Save button disabled if title is blank
                }
            }
        }
    }
}

#Preview {
    NewRecipeView(newRecipePresented: Binding(get: {
        return true
    }, set: { _ in
    }))
}
