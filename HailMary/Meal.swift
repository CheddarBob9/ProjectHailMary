import Foundation

enum DayOfWeek: Int, CaseIterable, Identifiable, Codable, Hashable {
    case sunday = 1
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    var id: Int { rawValue }

    var fullName: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }

    var shortName: String {
        String(fullName.prefix(3))
    }

    var singleLetter: String {
        String(fullName.prefix(1))
    }
}

enum MealType: String, CaseIterable, Identifiable, Codable, Hashable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"

    var id: String { rawValue }

    var sortOrder: Int {
        switch self {
        case .breakfast: return 0
        case .lunch: return 1
        case .dinner: return 2
        }
    }
}

struct Meal: Identifiable, Codable, Hashable {
    let id: UUID
    var type: MealType
    var recipeName: String

    init(
        id: UUID = UUID(),
        type: MealType,
        recipeName: String = ""
    ) {
        self.id = id
        self.type = type
        self.recipeName = recipeName
    }
}
