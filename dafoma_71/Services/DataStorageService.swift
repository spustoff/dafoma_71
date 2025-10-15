//
//  DataStorageService.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation
import SwiftUI

class DataStorageService: ObservableObject {
    static let shared = DataStorageService()
    
    @AppStorage("habits") private var habitsData: Data = Data()
    @AppStorage("userPreferences") private var userPreferencesData: Data = Data()
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    
    @Published var habits: [Habit] = []
    @Published var userPreferences: UserPreferences = UserPreferences()
    
    private init() {
        loadHabits()
        loadUserPreferences()
    }
    
    // MARK: - Habits Management
    
    func loadHabits() {
        if let decodedHabits = try? JSONDecoder().decode([Habit].self, from: habitsData) {
            habits = decodedHabits
        }
    }
    
    func saveHabits() {
        if let encodedHabits = try? JSONEncoder().encode(habits) {
            habitsData = encodedHabits
        }
    }
    
    func addHabit(_ habit: Habit) {
        habits.append(habit)
        saveHabits()
    }
    
    func updateHabit(_ habit: Habit) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
            saveHabits()
        }
    }
    
    func deleteHabit(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        saveHabits()
    }
    
    func toggleHabitCompletion(_ habit: Habit) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            if habits[index].isCompletedToday {
                habits[index].markUncompleted()
            } else {
                habits[index].markCompleted()
            }
            saveHabits()
        }
    }
    
    // MARK: - User Preferences Management
    
    func loadUserPreferences() {
        if let decodedPreferences = try? JSONDecoder().decode(UserPreferences.self, from: userPreferencesData) {
            userPreferences = decodedPreferences
        }
    }
    
    func saveUserPreferences() {
        if let encodedPreferences = try? JSONEncoder().encode(userPreferences) {
            userPreferencesData = encodedPreferences
        }
    }
    
    func updateUserPreferences(_ preferences: UserPreferences) {
        userPreferences = preferences
        saveUserPreferences()
    }
    
    // MARK: - Reset Data
    
    func resetAllData() {
        habits = []
        userPreferences = UserPreferences()
        hasCompletedOnboarding = false
        saveHabits()
        saveUserPreferences()
    }
    
    // MARK: - Statistics
    
    func getHabitsCompletedToday() -> Int {
        return habits.filter { $0.isCompletedToday }.count
    }
    
    func getTotalActiveHabits() -> Int {
        return habits.filter { $0.isActive }.count
    }
    
    func getAverageCompletionRate() -> Double {
        let activeHabits = habits.filter { $0.isActive }
        guard !activeHabits.isEmpty else { return 0.0 }
        
        let totalRate = activeHabits.reduce(0.0) { $0 + $1.completionRate }
        return totalRate / Double(activeHabits.count)
    }
    
    func getLongestStreak() -> Int {
        return habits.map { $0.longestStreak }.max() ?? 0
    }
}

struct UserPreferences: Codable {
    var notificationsEnabled: Bool = true
    var reminderTime: Date = Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
    var preferredCategories: [HabitCategory] = []
    var dailyGoal: Int = 3
    var weeklyGoal: Int = 21
    var theme: AppTheme = .light
    
    enum AppTheme: String, CaseIterable, Codable {
        case light = "Light"
        case dark = "Dark"
        case system = "System"
    }
}
