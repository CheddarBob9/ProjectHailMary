//
//  MealPlanListViewViewModel.swift
//  HailMary
//
//  Created by Emily Flowers on 11/27/26.
//

import Foundation
import Combine
internal import SwiftUI

final class MealPlanListViewViewModel: ObservableObject {
    @Published var mealPlans: [MealPlan] = []
    @Published var isShowingNewMealPlanSheet = false

    func addMealPlan(_ plan: MealPlan) {
        mealPlans.insert(plan, at: 0)
    }

    func deleteMealPlan(at offsets: IndexSet) {
        mealPlans.remove(atOffsets: offsets)
    }
}
