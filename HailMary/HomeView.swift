//
//  HomeView.swift
//  HailMary
//
//  Created by Emily Flowers on 10/4/26.
//

internal import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \Recipe.title) private var recipes: [Recipe]

    private var recipeOfTheDay: Recipe? {
        guard !recipes.isEmpty else { return nil }
        let startOfToday = Calendar.current.startOfDay(for: Date())
        let dayIndex = abs(Int(startOfToday.timeIntervalSinceReferenceDate / 86_400))
        return recipes[dayIndex % recipes.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let recipe = recipeOfTheDay {
                        NavigationLink {
                            RecipeDetailView(recipe: recipe)
                        } label: {
                            RecipeOfTheDayCard(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                    } else {
                        EmptyRecipeOfTheDayCard()
                    }
                }
                .padding()
            }
            .background(Color("Background"))
            .navigationTitle("Home")
        }
    }
}

private struct RecipeOfTheDayCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .foregroundStyle(Color("SageGreen"))
                Text("Recipe of the Day")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("SageGreen"))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }

            Text(recipe.title)
                .font(.title2.bold())
                .foregroundStyle(Color("Text"))
                .multilineTextAlignment(.leading)

            if !recipe.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(recipe.notes)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }

            HStack(spacing: 12) {
                Label("\(recipe.ingredients.count) ingredients", systemImage: "list.bullet")
                Label("\(recipe.instructions.count) steps", systemImage: "fork.knife")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
    }
}

private struct EmptyRecipeOfTheDayCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Recipe of the Day", systemImage: "sparkles")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("SageGreen"))

            Text("No Saved Recipes Yet")
                .font(.headline)
                .foregroundStyle(Color("Text"))

            Text("Add a recipe in the Recipes tab and it will be featured here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
        
    }
}

#Preview {
    HomeView()
}
