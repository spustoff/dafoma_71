//
//  SettingsView.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var settingsViewModel = SettingsViewModel()
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white,
                        Color(hex: "#F8F9FA")
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Section
                        ProfileSection()
                        
                        // Notifications Section
                        NotificationsSection(settingsViewModel: settingsViewModel)
                        
                        // Goals Section
                        GoalsSection(settingsViewModel: settingsViewModel)
                        
                        // Preferences Section
                        PreferencesSection(settingsViewModel: settingsViewModel)
                        
                        // Data Section
                        DataSection(settingsViewModel: settingsViewModel)
                        
                        // About Section
                        AboutSection(settingsViewModel: settingsViewModel)
                        
                        // Danger Zone
                        DangerZoneSection(showingDeleteConfirmation: $showingDeleteConfirmation)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Delete Account", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete All Data", role: .destructive) {
                settingsViewModel.deleteAccount()
            }
        } message: {
            Text("This will permanently delete all your habits and data. This action cannot be undone.")
        }
        .alert("Notification Permission", isPresented: $settingsViewModel.showingNotificationPermissionAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Settings") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
        } message: {
            Text("Please enable notifications in Settings to receive habit reminders.")
        }
    }
}

struct ProfileSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Profile")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#2DCC72").opacity(0.2))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 28, weight: .medium))
                            .foregroundColor(Color(hex: "#2DCC72"))
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("HabitBloom User")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text("Building better habits every day")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                }
                .padding(20)
            }
        }
    }
}

struct NotificationsSection: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Notifications")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 16) {
                    SettingsRow(
                        icon: "bell.fill",
                        title: "Daily Reminders",
                        subtitle: "Get notified to complete your habits",
                        color: Color(hex: "#2DCC72")
                    ) {
                        Toggle("", isOn: $settingsViewModel.userPreferences.notificationsEnabled)
                            .tint(Color(hex: "#2DCC72"))
                            .onChange(of: settingsViewModel.userPreferences.notificationsEnabled) { _ in
                                settingsViewModel.toggleNotifications()
                            }
                    }
                    
                    if settingsViewModel.userPreferences.notificationsEnabled {
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Reminder Time")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            DatePicker(
                                "",
                                selection: $settingsViewModel.userPreferences.reminderTime,
                                displayedComponents: .hourAndMinute
                            )
                            .datePickerStyle(WheelDatePickerStyle())
                            .labelsHidden()
                            .onChange(of: settingsViewModel.userPreferences.reminderTime) { newTime in
                                settingsViewModel.updateReminderTime(newTime)
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}

struct GoalsSection: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Goals")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 16) {
                    // Daily Goal
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "target")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#007AFF"))
                            
                            Text("Daily Goal")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            Spacer()
                            
                            Text("\(settingsViewModel.userPreferences.dailyGoal) habits")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        
                        HStack {
                            Stepper("", value: $settingsViewModel.userPreferences.dailyGoal, in: 1...20)
                                .labelsHidden()
                                .onChange(of: settingsViewModel.userPreferences.dailyGoal) { newGoal in
                                    settingsViewModel.updateDailyGoal(newGoal)
                                }
                        }
                    }
                    
                    Divider()
                    
                    // Weekly Goal
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "calendar.badge.plus")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#2DCC72"))
                            
                            Text("Weekly Goal")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            Spacer()
                            
                            Text("\(settingsViewModel.userPreferences.weeklyGoal) completions")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        
                        HStack {
                            Stepper("", value: $settingsViewModel.userPreferences.weeklyGoal, in: 1...140)
                                .labelsHidden()
                                .onChange(of: settingsViewModel.userPreferences.weeklyGoal) { newGoal in
                                    settingsViewModel.updateWeeklyGoal(newGoal)
                                }
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}

struct PreferencesSection: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Preferences")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 16) {
                    // Theme Selection
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "paintbrush.fill")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#FFB347"))
                            
                            Text("App Theme")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            Spacer()
                        }
                        
                        HStack(spacing: 8) {
                            ForEach(UserPreferences.AppTheme.allCases, id: \.self) { theme in
                                ThemeButton(
                                    theme: theme,
                                    isSelected: settingsViewModel.userPreferences.theme == theme
                                ) {
                                    settingsViewModel.updateTheme(theme)
                                }
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Preferred Categories
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.red)
                            
                            Text("Preferred Categories")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            Spacer()
                        }
                        
                        Text("Get personalized habit suggestions")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.gray)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                            ForEach(HabitCategory.allCases, id: \.self) { category in
                                PreferredCategoryButton(
                                    category: category,
                                    isSelected: settingsViewModel.userPreferences.preferredCategories.contains(category)
                                ) {
                                    if settingsViewModel.userPreferences.preferredCategories.contains(category) {
                                        settingsViewModel.removePreferredCategory(category)
                                    } else {
                                        settingsViewModel.addPreferredCategory(category)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}

struct ThemeButton: View {
    let theme: UserPreferences.AppTheme
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(theme.rawValue)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .black)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color.black : Color.gray.opacity(0.2))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PreferredCategoryButton: View {
    let category: HabitCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? .white : Color(hex: category.color))
                
                Text(category.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? .white : .black)
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color(hex: category.color) : Color.gray.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DataSection: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    @State private var showingExportSheet = false
    @State private var showingImportSheet = false
    @State private var exportedData = ""
    @State private var importText = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Data")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 12) {
                    SettingsButton(
                        icon: "square.and.arrow.up",
                        title: "Export Data",
                        subtitle: "Save your habits as JSON",
                        color: Color(hex: "#007AFF")
                    ) {
                        exportedData = settingsViewModel.exportData()
                        showingExportSheet = true
                    }
                    
                    Divider()
                    
                    SettingsButton(
                        icon: "square.and.arrow.down",
                        title: "Import Data",
                        subtitle: "Restore habits from JSON",
                        color: Color(hex: "#2DCC72")
                    ) {
                        showingImportSheet = true
                    }
                }
                .padding(20)
            }
        }
        .sheet(isPresented: $showingExportSheet) {
            ExportDataSheet(exportedData: exportedData)
        }
        .sheet(isPresented: $showingImportSheet) {
            ImportDataSheet(settingsViewModel: settingsViewModel)
        }
    }
}

struct AboutSection: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("About")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 12) {
                    SettingsRow(
                        icon: "info.circle.fill",
                        title: "Version",
                        subtitle: "App version information",
                        color: Color(hex: "#007AFF")
                    ) {
                        Text("\(settingsViewModel.appVersion) (\(settingsViewModel.buildNumber))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                    Divider()
                    
                    SettingsButton(
                        icon: "heart.fill",
                        title: "Made with ❤️",
                        subtitle: "HabitBloomDom - Your habit companion",
                        color: .red
                    ) {
                        // Could open about page or credits
                    }
                }
                .padding(20)
            }
        }
    }
}

struct DangerZoneSection: View {
    @Binding var showingDeleteConfirmation: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Danger Zone")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.red)
            
            GlassmorphismCard {
                SettingsButton(
                    icon: "trash.fill",
                    title: "Delete Account",
                    subtitle: "Permanently delete all data",
                    color: .red
                ) {
                    showingDeleteConfirmation = true
                }
                .padding(20)
            }
        }
    }
}

struct SettingsRow<Content: View>: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let content: Content
    
    init(
        icon: String,
        title: String,
        subtitle: String,
        color: Color,
        @ViewBuilder content: () -> Content
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.content = content()
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(color)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            content
        }
    }
}

struct SettingsButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(color)
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ExportDataSheet: View {
    let exportedData: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Your habit data has been exported as JSON. You can copy this data and save it somewhere safe.")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                ScrollView {
                    Text(exportedData)
                        .font(.system(size: 12, weight: .regular, design: .monospaced))
                        .foregroundColor(.black)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.1))
                        )
                        .textSelection(.enabled)
                }
                .padding(.horizontal, 20)
                
                Button("Copy to Clipboard") {
                    UIPasteboard.general.string = exportedData
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: "#2DCC72"))
                )
                .padding(.horizontal, 20)
            }
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ImportDataSheet: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var importText = ""
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Paste your exported habit data (JSON format) below to import your habits.")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                TextEditor(text: $importText)
                    .font(.system(size: 12, weight: .regular, design: .monospaced))
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.1))
                    )
                    .padding(.horizontal, 20)
                
                Button("Import Data") {
                    if settingsViewModel.importData(from: importText) {
                        showingSuccessAlert = true
                    } else {
                        showingErrorAlert = true
                    }
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(importText.isEmpty ? Color.gray : Color(hex: "#2DCC72"))
                )
                .disabled(importText.isEmpty)
                .padding(.horizontal, 20)
            }
            .navigationTitle("Import Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .alert("Import Successful", isPresented: $showingSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Your habits have been imported successfully!")
        }
        .alert("Import Failed", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text("The data format is invalid. Please check your JSON and try again.")
        }
    }
}

#Preview {
    SettingsView()
}
