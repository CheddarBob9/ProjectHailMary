//
//  MealPlan.swift
//  HailMary
//
//  Created by Emily Flowers on 11/10/26.
//


import Foundation

struct DayMealSchedule: Identifiable, Codable, Hashable {
    var id: DayOfWeek { day }
    let day: DayOfWeek
    var meals: [Meal]

    var mealCount: Int {
        meals.count
    }

    var mealSummary: String {
        meals
            .sorted { $0.type.sortOrder < $1.type.sortOrder }
            .map { $0.type.rawValue }
            .joined(separator: ", ")
    }
}

struct MealPlan: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var createdAt: Date
    var schedules: [DayMealSchedule]

    init(
        id: UUID = UUID(),
        name: String,
        createdAt: Date = Date(),
        schedules: [DayMealSchedule]
    ) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.schedules = schedules.sorted { $0.day.rawValue < $1.day.rawValue }
    }

    var totalDays: Int {
        schedules.count
    }

    var totalMeals: Int {
        schedules.reduce(0) { $0 + $1.mealCount }
    }

    var daysSummary: String {
        schedules.map { $0.day.shortName }.joined(separator: ", ")
    }
}
