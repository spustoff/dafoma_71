//
//  SettingsViewModel.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation
import SwiftUI
import UserNotifications

class SettingsViewModel: ObservableObject {
    @Published var userPreferences: UserPreferences
    @Published var showingDeleteConfirmation = false
    @Published var showingNotificationPermissionAlert = false
    @Published var notificationPermissionStatus: UNAuthorizationStatus = .notDetermined
    
    private let dataService = DataStorageService.shared
    
    init() {
        self.userPreferences = dataService.userPreferences
        checkNotificationPermission()
    }
    
    func savePreferences() {
        dataService.updateUserPreferences(userPreferences)
    }
    
    func toggleNotifications() {
        if userPreferences.notificationsEnabled {
            requestNotificationPermission()
        } else {
            userPreferences.notificationsEnabled = false
            savePreferences()
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.userPreferences.notificationsEnabled = granted
                self.savePreferences()
                if !granted {
                    self.showingNotificationPermissionAlert = true
                }
            }
        }
    }
    
    private func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.notificationPermissionStatus = settings.authorizationStatus
                self.userPreferences.notificationsEnabled = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func updateReminderTime(_ time: Date) {
        userPreferences.reminderTime = time
        savePreferences()
        if userPreferences.notificationsEnabled {
            scheduleNotifications()
        }
    }
    
    func updateDailyGoal(_ goal: Int) {
        userPreferences.dailyGoal = max(1, min(20, goal))
        savePreferences()
    }
    
    func updateWeeklyGoal(_ goal: Int) {
        userPreferences.weeklyGoal = max(1, min(140, goal))
        savePreferences()
    }
    
    func updateTheme(_ theme: UserPreferences.AppTheme) {
        userPreferences.theme = theme
        savePreferences()
    }
    
    func addPreferredCategory(_ category: HabitCategory) {
        if !userPreferences.preferredCategories.contains(category) {
            userPreferences.preferredCategories.append(category)
            savePreferences()
        }
    }
    
    func removePreferredCategory(_ category: HabitCategory) {
        userPreferences.preferredCategories.removeAll { $0 == category }
        savePreferences()
    }
    
    func deleteAccount() {
        dataService.resetAllData()
        // Cancel all notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
    
    private func scheduleNotifications() {
        // Cancel existing notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        guard userPreferences.notificationsEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "HabitBloom Reminder"
        content.body = "Time to work on your habits! 🌱"
        content.sound = .default
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: userPreferences.reminderTime)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily-reminder", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    func exportData() -> String {
        let habits = dataService.habits
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        do {
            let data = try encoder.encode(habits)
            return String(data: data, encoding: .utf8) ?? "Error encoding data"
        } catch {
            return "Error exporting data: \(error.localizedDescription)"
        }
    }
    
    func importData(from jsonString: String) -> Bool {
        guard let data = jsonString.data(using: .utf8) else { return false }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            let importedHabits = try decoder.decode([Habit].self, from: data)
            // Add imported habits to existing ones
            for habit in importedHabits {
                dataService.addHabit(habit)
            }
            return true
        } catch {
            print("Error importing data: \(error)")
            return false
        }
    }
}
