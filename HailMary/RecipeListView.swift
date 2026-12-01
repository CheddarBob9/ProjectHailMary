//
//  RecipeListView.swift
//  HailMary
//
//  Created by Emily Flowers on 10/4/26.
//

internal import SwiftUI
import SwiftData

struct RecipeListView: View {
    @StateObject var viewModel = RecipeListViewViewModel()
    @State private var searchText = ""
    @State private var isSearching = false
    @Query(sort: \Recipe.title) private var recipes: [Recipe]
    @Environment(\.modelContext) private var modelContext
    
    private var filterRecipes: [Recipe] {
        if searchText.isEmpty {
            return recipes
        } else {
            return recipes.filter {
                $0.title.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(filterRecipes) { recipe in
                    NavigationLink {
                        RecipeDetailView(recipe: recipe)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                            Text(recipe.title).font(.headline).foregroundStyle(Color("Text"))
                            
                            if !recipe.notes.isEmpty {
                                Text(recipe.notes)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .lineLimit(1)
                            }
                        }
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.gray.opacity(0.5))
                    }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
                    }
                    .navigationLinkIndicatorVisibility(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .onDelete(perform: deleteRecipe) // Trigger delete operation
            }
            .scrollContentBackground(.hidden)
            .background(Color("Background"))
            .navigationTitle("Recipes")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, isPresented:$isSearching, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search recipes")
            .onChange(of: searchText) { oldValue, newValue in
                if newValue.isEmpty {
                    isSearching = false
                }
            }
            .toolbar {
                Button {
                    viewModel.showingNewRecipeView = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Color.white)
                        .frame(width: 42, height: 42)
                        .background(Color("SageGreen"))
                        .clipShape(Circle())
                }
            }
            .sheet(isPresented: $viewModel.showingNewRecipeView) {
                NewRecipeView(newRecipePresented: $viewModel.showingNewRecipeView)
            }
        }
    }
    
    private func deleteRecipe(offsets: IndexSet) {
        for index in offsets {
            let recipeToDelete = filterRecipes[index]
            modelContext.delete(recipeToDelete)
        }
    }
}

#Preview {
    RecipeListView()
}
