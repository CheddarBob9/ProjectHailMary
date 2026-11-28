internal import SwiftUI
public import Combine

final class NewMealPlanViewViewModel: ObservableObject {
    @Published var planName: String = ""
    @Published var selectedDays: Set<DayOfWeek> = []
    @Published var selectedMealsByDay: [DayOfWeek: Set<MealType>] = [:]
    @Published var recipeNamesByDay: [DayOfWeek: [MealType: String]] = [:]

    var sortedSelectedDays: [DayOfWeek] {
        selectedDays.sorted { $0.rawValue < $1.rawValue }
    }

    var canSave: Bool {
        !selectedDays.isEmpty && selectedDays.allSatisfy { day in
            !(selectedMealsByDay[day]?.isEmpty ?? true)
        }
    }

    var totalSelectedMeals: Int {
        selectedDays.reduce(0) { total, day in
            total + (selectedMealsByDay[day]?.count ?? 0)
        }
    }

    func isDaySelected(_ day: DayOfWeek) -> Bool {
        selectedDays.contains(day)
    }

    func toggleDay(_ day: DayOfWeek) {
        if selectedDays.contains(day) {
            selectedDays.remove(day)
            selectedMealsByDay.removeValue(forKey: day)
            recipeNamesByDay.removeValue(forKey: day)
        } else {
            selectedDays.insert(day)
            selectedMealsByDay[day] = Set(MealType.allCases)
        }
    }

    func isMealSelected(_ type: MealType, for day: DayOfWeek) -> Bool {
        selectedMealsByDay[day]?.contains(type) ?? false
    }

    func toggleMeal(_ type: MealType, for day: DayOfWeek) {
        var current = selectedMealsByDay[day] ?? []
        if current.contains(type) {
            current.remove(type)
            recipeNamesByDay[day]?.removeValue(forKey: type)
        } else {
            current.insert(type)
        }
        selectedMealsByDay[day] = current
    }

    func enabledMeals(for day: DayOfWeek) -> [MealType] {
        (selectedMealsByDay[day] ?? []).sorted { $0.sortOrder < $1.sortOrder }
    }

    func mealCount(for day: DayOfWeek) -> Int {
        selectedMealsByDay[day]?.count ?? 0
    }

    func recipeNameBinding(for type: MealType, on day: DayOfWeek) -> Binding<String> {
        Binding(
            get: { self.recipeNamesByDay[day]?[type] ?? "" },
            set: { newValue in
                var dayRecipes = self.recipeNamesByDay[day] ?? [:]
                dayRecipes[type] = newValue
                self.recipeNamesByDay[day] = dayRecipes
            }
        )
    }

    func buildMealPlan() -> MealPlan {
        let schedules: [DayMealSchedule] = sortedSelectedDays.map { day in
            let meals = enabledMeals(for: day).map { mealType in
                let rawName = recipeNamesByDay[day]?[mealType] ?? ""
                let trimmedRecipeName = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
                return Meal(type: mealType, recipeName: trimmedRecipeName)
            }
            return DayMealSchedule(day: day, meals: meals)
        }

        let trimmedName = planName.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedName = trimmedName.isEmpty ? "Weekly Meal Plan" : trimmedName

        return MealPlan(name: resolvedName, schedules: schedules)
    }
}
