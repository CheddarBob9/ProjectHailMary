//
//  MealPlanListView.swift
//  HailMary
//
//  Created by Emily Flowers on 10/4/26.
//

internal import SwiftUI


struct MealPlanListView: View {
    @StateObject private var viewModel = MealPlanListViewViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.mealPlans.isEmpty {
                    ContentUnavailableView(
                        "No Meal Plans Yet",
                        systemImage: "calendar.badge.plus",
                        description: Text("Tap + to select days of the week and choose Breakfast, Lunch, and Dinner.")
                    )
                } else {
                    List {
                        ForEach($viewModel.mealPlans) { $plan in
                            NavigationLink {
                                MealPlanDetailView(plan: $plan)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(plan.name)
                                        .font(.headline)
                                        .foregroundStyle(Color("Text"))

                                    Text(plan.daysSummary)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)

                                    Text("\(plan.totalDays) \(plan.totalDays == 1 ? "day" : "days") • \(plan.totalMeals) \(plan.totalMeals == 1 ? "meal" : "meals")")
                                        .font(.caption)
                                        .foregroundStyle(Color("SageGreen"))
                                }
                                .padding(.vertical, 4)
                            }
                            .listRowBackground(Color.white)
                        }
                        .onDelete(perform: viewModel.deleteMealPlan)
                    }
                    .scrollContentBackground(.hidden)
                    .contentMargins(.top, 14, for: .scrollContent)
                }
            }
            .background(Color("Background").ignoresSafeArea())
            .navigationTitle("Meal Plans")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.isShowingNewMealPlanSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(Color.white)
                            .frame(width: 42, height: 42)
                            .background(Color("SageGreen"))
                            .clipShape(Circle())
                    }
                }
            }
            .sheet(isPresented: $viewModel.isShowingNewMealPlanSheet) {
                NewMealPlanView { newPlan in
                    viewModel.addMealPlan(newPlan)
                }
            }
        }
    }
}

private struct MealPlanDetailView: View {
    @Binding var plan: MealPlan

    var body: some View {
        List {
            ForEach($plan.schedules) { $schedule in
                Section {
                    ForEach($schedule.meals) { $meal in
                        HStack(spacing: 12) {
                            Text(meal.type.rawValue)
                                .fontWeight(.medium)
                                .foregroundStyle(Color("Text"))
                                .frame(width: 85, alignment: .leading)

                            TextField("Enter recipe name", text: $meal.recipeName)
                                .foregroundStyle(Color("Text"))
                        }
                    }
                } header: {
                    HStack {
                        Text(schedule.day.fullName)
                        Spacer()
                        Text("\(schedule.mealCount) \(schedule.mealCount == 1 ? "meal" : "meals")")
                            .foregroundStyle(Color("SageGreen"))
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color("Background"))
        .navigationTitle(plan.name)
    }
}
