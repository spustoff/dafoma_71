//
//  Habit.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation

struct Habit: Identifiable, Codable {
    let id = UUID()
    var name: String
    var description: String
    var category: HabitCategory
    var targetFrequency: Int // times per week
    var currentStreak: Int
    var longestStreak: Int
    var completedDates: [Date]
    var createdDate: Date
    var isActive: Bool
    var reminderTime: Date?
    var motivationalQuote: String?
    
    init(name: String, description: String, category: HabitCategory, targetFrequency: Int = 7) {
        self.name = name
        self.description = description
        self.category = category
        self.targetFrequency = targetFrequency
        self.currentStreak = 0
        self.longestStreak = 0
        self.completedDates = []
        self.createdDate = Date()
        self.isActive = true
        self.reminderTime = nil
        self.motivationalQuote = nil
    }
    
    var completionRate: Double {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        
        let recentCompletions = completedDates.filter { date in
            date >= weekAgo && date <= now
        }
        
        return Double(recentCompletions.count) / Double(targetFrequency)
    }
    
    var isCompletedToday: Bool {
        let calendar = Calendar.current
        let today = Date()
        return completedDates.contains { date in
            calendar.isDate(date, inSameDayAs: today)
        }
    }
    
    mutating func markCompleted() {
        let today = Date()
        if !isCompletedToday {
            completedDates.append(today)
            updateStreak()
        }
    }
    
    mutating func markUncompleted() {
        let calendar = Calendar.current
        let today = Date()
        completedDates.removeAll { date in
            calendar.isDate(date, inSameDayAs: today)
        }
        updateStreak()
    }
    
    private mutating func updateStreak() {
        let calendar = Calendar.current
        let sortedDates = completedDates.sorted(by: >)
        
        var streak = 0
        var currentDate = Date()
        
        for completedDate in sortedDates {
            if calendar.isDate(completedDate, inSameDayAs: currentDate) ||
               calendar.isDate(completedDate, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else {
                break
            }
        }
        
        currentStreak = streak
        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }
    }
}

enum HabitCategory: String, CaseIterable, Codable {
    case health = "Health"
    case fitness = "Fitness"
    case mindfulness = "Mindfulness"
    case productivity = "Productivity"
    case learning = "Learning"
    case social = "Social"
    case creativity = "Creativity"
    case lifestyle = "Lifestyle"
    
    var icon: String {
        switch self {
        case .health: return "heart.fill"
        case .fitness: return "figure.run"
        case .mindfulness: return "brain.head.profile"
        case .productivity: return "checkmark.circle.fill"
        case .learning: return "book.fill"
        case .social: return "person.2.fill"
        case .creativity: return "paintbrush.fill"
        case .lifestyle: return "house.fill"
        }
    }
    
    var color: String {
        switch self {
        case .health: return "#FF6B6B"
        case .fitness: return "#4ECDC4"
        case .mindfulness: return "#45B7D1"
        case .productivity: return "#96CEB4"
        case .learning: return "#FFEAA7"
        case .social: return "#DDA0DD"
        case .creativity: return "#FFB347"
        case .lifestyle: return "#98D8C8"
        }
    }
}
