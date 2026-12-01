internal import SwiftUI

struct NewMealPlanView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = NewMealPlanViewViewModel()

    let onSave: (MealPlan) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Plan Name") {
                    TextField("e.g., Week 1 Meal Plan", text: $viewModel.planName)
                        .foregroundStyle(Color("Text"))
                }

                Section {
                    HStack(spacing: 8) {
                        ForEach(DayOfWeek.allCases) { day in
                            DayTogglePill(
                                day: day,
                                isSelected: viewModel.isDaySelected(day)
                            ) {
                                viewModel.toggleDay(day)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Select Days (Sun – Sat)")
                } footer: {
                    Text("Tap the days you want included in this meal plan.")
                }

                if viewModel.sortedSelectedDays.isEmpty {
                    Section {
                        Text("Select at least one day above to choose Breakfast, Lunch, and Dinner.")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    ForEach(viewModel.sortedSelectedDays) { day in
                        Section {
                            HStack(spacing: 10) {
                                ForEach(MealType.allCases) { mealType in
                                    MealTypeToggleButton(
                                        mealType: mealType,
                                        isSelected: viewModel.isMealSelected(mealType, for: day)
                                    ) {
                                        viewModel.toggleMeal(mealType, for: day)
                                    }
                                }
                            }
                            .padding(.vertical, 4)

                            ForEach(viewModel.enabledMeals(for: day)) { mealType in
                                HStack(spacing: 12) {
                                    Text(mealType.rawValue)
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color("Text"))
                                        .frame(width: 85, alignment: .leading)

                                    TextField(
                                        "Enter recipe name",
                                        text: viewModel.recipeNameBinding(for: mealType, on: day)
                                    )
                                    .foregroundStyle(Color("Text"))
                                }
                            }
                        } header: {
                            HStack {
                                Text(day.fullName)
                                Spacer()
                                let count = viewModel.mealCount(for: day)
                                Text("\(count) \(count == 1 ? "meal" : "meals")")
                                    .font(.caption)
                                    .foregroundStyle(count == 0 ? .red : .secondary)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("Background"))
            .navigationTitle("New Meal Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newPlan = viewModel.buildMealPlan()
                        onSave(newPlan)
                        dismiss()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color("SageGreen"))
                    .foregroundStyle(Color.white)
                    .disabled(!viewModel.canSave)
                }
            }
        }
    }
}

private struct DayTogglePill: View {
    let day: DayOfWeek
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(day.shortName)
                    .font(.caption.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemFill))
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.fullName)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct MealTypeToggleButton: View {
    let mealType: MealType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.caption)
                Text(mealType.rawValue)
                    .font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(.secondarySystemFill))
            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}
