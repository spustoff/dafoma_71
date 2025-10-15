//
//  HabitViewModel.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation
import SwiftUI

class HabitViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    @Published var selectedHabit: Habit?
    @Published var isShowingAddHabit = false
    @Published var isShowingHabitDetail = false
    @Published var searchText = ""
    @Published var selectedCategory: HabitCategory?
    @Published var sortOption: SortOption = .dateCreated
    
    private let dataService = DataStorageService.shared
    
    enum SortOption: String, CaseIterable {
        case dateCreated = "Date Created"
        case name = "Name"
        case streak = "Current Streak"
        case completionRate = "Completion Rate"
        case category = "Category"
    }
    
    init() {
        loadHabits()
    }
    
    func loadHabits() {
        habits = dataService.habits
    }
    
    func addHabit(_ habit: Habit) {
        dataService.addHabit(habit)
        loadHabits()
    }
    
    func updateHabit(_ habit: Habit) {
        dataService.updateHabit(habit)
        loadHabits()
    }
    
    func deleteHabit(_ habit: Habit) {
        dataService.deleteHabit(habit)
        loadHabits()
    }
    
    func toggleHabitCompletion(_ habit: Habit) {
        dataService.toggleHabitCompletion(habit)
        loadHabits()
    }
    
    var filteredAndSortedHabits: [Habit] {
        var filtered = habits
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { habit in
                habit.name.localizedCaseInsensitiveContains(searchText) ||
                habit.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Apply category filter
        if let selectedCategory = selectedCategory {
            filtered = filtered.filter { $0.category == selectedCategory }
        }
        
        // Apply sorting
        switch sortOption {
        case .dateCreated:
            filtered.sort { $0.createdDate > $1.createdDate }
        case .name:
            filtered.sort { $0.name < $1.name }
        case .streak:
            filtered.sort { $0.currentStreak > $1.currentStreak }
        case .completionRate:
            filtered.sort { $0.completionRate > $1.completionRate }
        case .category:
            filtered.sort { $0.category.rawValue < $1.category.rawValue }
        }
        
        return filtered
    }
    
    var todayStats: TodayStats {
        let completedToday = habits.filter { $0.isCompletedToday }.count
        let totalActive = habits.filter { $0.isActive }.count
        let completionPercentage = totalActive > 0 ? Double(completedToday) / Double(totalActive) : 0.0
        
        return TodayStats(
            completed: completedToday,
            total: totalActive,
            percentage: completionPercentage
        )
    }
    
    var weeklyStats: WeeklyStats {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        
        var dailyCompletions: [Int] = []
        
        for i in 0..<7 {
            let date = calendar.date(byAdding: .day, value: -i, to: now) ?? now
            let completions = habits.reduce(0) { count, habit in
                let dayCompletions = habit.completedDates.filter { completedDate in
                    calendar.isDate(completedDate, inSameDayAs: date)
                }.count
                return count + dayCompletions
            }
            dailyCompletions.append(completions)
        }
        
        let totalCompletions = dailyCompletions.reduce(0, +)
        let averageDaily = Double(totalCompletions) / 7.0
        
        return WeeklyStats(
            dailyCompletions: dailyCompletions.reversed(),
            totalCompletions: totalCompletions,
            averageDaily: averageDaily
        )
    }
    
    func getMotivationalQuote() -> String {
        let quotes = [
            "The secret of getting ahead is getting started.",
            "Success is the sum of small efforts repeated day in and day out.",
            "We are what we repeatedly do. Excellence, then, is not an act, but a habit.",
            "The groundwork for all happiness is good health.",
            "Take care of your body. It's the only place you have to live.",
            "Your future is created by what you do today, not tomorrow.",
            "Small daily improvements over time lead to stunning results.",
            "The best time to plant a tree was 20 years ago. The second best time is now.",
            "Progress, not perfection.",
            "Every expert was once a beginner."
        ]
        return quotes.randomElement() ?? quotes[0]
    }
    
    func getHabitRecommendations() -> [HabitRecommendation] {
        let recommendations = [
            HabitRecommendation(
                name: "Morning Meditation",
                description: "Start your day with 10 minutes of mindfulness",
                category: .mindfulness,
                difficulty: .easy
            ),
            HabitRecommendation(
                name: "Daily Walk",
                description: "Take a 30-minute walk to boost your energy",
                category: .fitness,
                difficulty: .easy
            ),
            HabitRecommendation(
                name: "Read for 20 Minutes",
                description: "Expand your knowledge with daily reading",
                category: .learning,
                difficulty: .easy
            ),
            HabitRecommendation(
                name: "Drink 8 Glasses of Water",
                description: "Stay hydrated throughout the day",
                category: .health,
                difficulty: .easy
            ),
            HabitRecommendation(
                name: "Write in Journal",
                description: "Reflect on your day and thoughts",
                category: .mindfulness,
                difficulty: .medium
            ),
            HabitRecommendation(
                name: "Exercise for 30 Minutes",
                description: "Maintain your physical fitness",
                category: .fitness,
                difficulty: .medium
            )
        ]
        
        // Filter out habits that user already has
        let existingHabitNames = Set(habits.map { $0.name.lowercased() })
        return recommendations.filter { !existingHabitNames.contains($0.name.lowercased()) }
    }
}

struct TodayStats {
    let completed: Int
    let total: Int
    let percentage: Double
}

struct WeeklyStats {
    let dailyCompletions: [Int]
    let totalCompletions: Int
    let averageDaily: Double
}

struct HabitRecommendation {
    let name: String
    let description: String
    let category: HabitCategory
    let difficulty: Difficulty
    
    enum Difficulty: String, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        
        var color: Color {
            switch self {
            case .easy: return .green
            case .medium: return .orange
            case .hard: return .red
            }
        }
    }
}
