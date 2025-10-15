//
//  AddHabitView.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct AddHabitView: View {
    @ObservedObject var habitViewModel: HabitViewModel
    @Environment(\.dismiss) private var dismiss
    
    let editingHabit: Habit?
    
    @State private var name = ""
    @State private var description = ""
    @State private var selectedCategory: HabitCategory = .health
    @State private var targetFrequency = 7
    @State private var reminderEnabled = false
    @State private var reminderTime = Date()
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""
    
    init(habitViewModel: HabitViewModel, editingHabit: Habit? = nil) {
        self.habitViewModel = habitViewModel
        self.editingHabit = editingHabit
        
        if let habit = editingHabit {
            _name = State(initialValue: habit.name)
            _description = State(initialValue: habit.description)
            _selectedCategory = State(initialValue: habit.category)
            _targetFrequency = State(initialValue: habit.targetFrequency)
            _reminderEnabled = State(initialValue: habit.reminderTime != nil)
            _reminderTime = State(initialValue: habit.reminderTime ?? Date())
        }
    }
    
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
                        // Basic Information Section
                        BasicInfoSection(
                            name: $name,
                            description: $description
                        )
                        
                        // Category Selection
                        CategorySelectionSection(selectedCategory: $selectedCategory)
                        
                        // Target Frequency
                        TargetFrequencySection(targetFrequency: $targetFrequency)
                        
                        // Reminder Settings
                        ReminderSection(
                            reminderEnabled: $reminderEnabled,
                            reminderTime: $reminderTime
                        )
                        
                        // Habit Suggestions (only for new habits)
                        if editingHabit == nil {
                            HabitSuggestionsSection(
                                selectedCategory: selectedCategory,
                                onSuggestionTap: { suggestion in
                                    name = suggestion.name
                                    description = suggestion.description
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle(editingHabit == nil ? "New Habit" : "Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(editingHabit == nil ? "Create" : "Save") {
                        saveHabit()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isValidInput ? .black : .gray)
                    .disabled(!isValidInput)
                }
            }
        }
        .alert("Validation Error", isPresented: $showingValidationAlert) {
            Button("OK") { }
        } message: {
            Text(validationMessage)
        }
    }
    
    private var isValidInput: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func saveHabit() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            validationMessage = "Please enter a habit name."
            showingValidationAlert = true
            return
        }
        
        if let editingHabit = editingHabit {
            // Update existing habit
            var updatedHabit = editingHabit
            updatedHabit.name = trimmedName
            updatedHabit.description = description.trimmingCharacters(in: .whitespacesAndNewlines)
            updatedHabit.category = selectedCategory
            updatedHabit.targetFrequency = targetFrequency
            updatedHabit.reminderTime = reminderEnabled ? reminderTime : nil
            
            habitViewModel.updateHabit(updatedHabit)
        } else {
            // Create new habit
            var newHabit = Habit(
                name: trimmedName,
                description: description.trimmingCharacters(in: .whitespacesAndNewlines),
                category: selectedCategory,
                targetFrequency: targetFrequency
            )
            
            if reminderEnabled {
                newHabit.reminderTime = reminderTime
            }
            
            habitViewModel.addHabit(newHabit)
        }
        
        dismiss()
    }
}

struct BasicInfoSection: View {
    @Binding var name: String
    @Binding var description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Basic Information")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 16) {
                    // Name field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Habit Name")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                        
                        TextField("e.g., Morning Meditation", text: $name)
                            .font(.system(size: 16, weight: .regular))
                            .textFieldStyle(PlainTextFieldStyle())
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.1))
                            )
                    }
                    
                    // Description field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description (Optional)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                        
                        TextEditor(text: $description)
                            .font(.system(size: 16, weight: .regular))
                            .frame(minHeight: 60, maxHeight: 120)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.1))
                            )
                    }
                }
                .padding(20)
            }
        }
    }
}

struct CategorySelectionSection: View {
    @Binding var selectedCategory: HabitCategory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Category")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                    ForEach(HabitCategory.allCases, id: \.self) { category in
                        CategoryButton(
                            category: category,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}

struct CategoryButton: View {
    let category: HabitCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color(hex: category.color) : Color(hex: category.color).opacity(0.2))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: category.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isSelected ? .white : Color(hex: category.color))
                }
                
                Text(category.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? Color(hex: category.color) : .gray)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: category.color).opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TargetFrequencySection: View {
    @Binding var targetFrequency: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Target Frequency")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 16) {
                    HStack {
                        Text("How many times per week?")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Text("\(targetFrequency) times")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#2DCC72"))
                    }
                    
                    HStack(spacing: 12) {
                        ForEach(1...7, id: \.self) { frequency in
                            FrequencyButton(
                                frequency: frequency,
                                isSelected: targetFrequency == frequency
                            ) {
                                targetFrequency = frequency
                            }
                        }
                    }
                    
                    // Frequency description
                    Text(frequencyDescription)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(20)
            }
        }
    }
    
    private var frequencyDescription: String {
        switch targetFrequency {
        case 1:
            return "Once a week - Perfect for starting a new habit"
        case 2...3:
            return "A few times a week - Great for building consistency"
        case 4...5:
            return "Most days - Excellent for forming strong habits"
        case 6:
            return "Almost daily - Very ambitious goal"
        case 7:
            return "Every day - The ultimate commitment"
        default:
            return ""
        }
    }
}

struct FrequencyButton: View {
    let frequency: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("\(frequency)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isSelected ? .white : .black)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(isSelected ? Color(hex: "#2DCC72") : Color.gray.opacity(0.2))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ReminderSection: View {
    @Binding var reminderEnabled: Bool
    @Binding var reminderTime: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Reminder")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Daily Reminder")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                            
                            Text("Get notified to complete your habit")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $reminderEnabled)
                            .tint(Color(hex: "#2DCC72"))
                    }
                    
                    if reminderEnabled {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Reminder Time")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.black)
                            
                            DatePicker(
                                "",
                                selection: $reminderTime,
                                displayedComponents: .hourAndMinute
                            )
                            .datePickerStyle(WheelDatePickerStyle())
                            .labelsHidden()
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}

struct HabitSuggestionsSection: View {
    let selectedCategory: HabitCategory
    let onSuggestionTap: (HabitSuggestion) -> Void
    
    private var suggestions: [HabitSuggestion] {
        switch selectedCategory {
        case .health:
            return [
                HabitSuggestion(name: "Drink 8 glasses of water", description: "Stay hydrated throughout the day"),
                HabitSuggestion(name: "Take vitamins", description: "Daily vitamin supplement"),
                HabitSuggestion(name: "Get 8 hours of sleep", description: "Maintain a healthy sleep schedule")
            ]
        case .fitness:
            return [
                HabitSuggestion(name: "30-minute walk", description: "Daily walk for cardiovascular health"),
                HabitSuggestion(name: "Morning stretches", description: "10 minutes of stretching"),
                HabitSuggestion(name: "Workout session", description: "Exercise for 45 minutes")
            ]
        case .mindfulness:
            return [
                HabitSuggestion(name: "Morning meditation", description: "10 minutes of mindfulness"),
                HabitSuggestion(name: "Gratitude journal", description: "Write 3 things you're grateful for"),
                HabitSuggestion(name: "Deep breathing", description: "5 minutes of breathing exercises")
            ]
        case .productivity:
            return [
                HabitSuggestion(name: "Plan tomorrow", description: "Spend 10 minutes planning the next day"),
                HabitSuggestion(name: "Clean workspace", description: "Organize your work area"),
                HabitSuggestion(name: "Review goals", description: "Check progress on your goals")
            ]
        case .learning:
            return [
                HabitSuggestion(name: "Read for 30 minutes", description: "Daily reading habit"),
                HabitSuggestion(name: "Learn new words", description: "Study 5 new vocabulary words"),
                HabitSuggestion(name: "Practice a skill", description: "Dedicate time to skill development")
            ]
        case .social:
            return [
                HabitSuggestion(name: "Call a friend", description: "Stay connected with loved ones"),
                HabitSuggestion(name: "Write a message", description: "Send a thoughtful message to someone"),
                HabitSuggestion(name: "Family time", description: "Spend quality time with family")
            ]
        case .creativity:
            return [
                HabitSuggestion(name: "Write in journal", description: "Express your thoughts and ideas"),
                HabitSuggestion(name: "Draw or sketch", description: "Practice your artistic skills"),
                HabitSuggestion(name: "Play music", description: "Practice an instrument or sing")
            ]
        case .lifestyle:
            return [
                HabitSuggestion(name: "Make bed", description: "Start the day with a small win"),
                HabitSuggestion(name: "Prepare healthy meal", description: "Cook a nutritious meal"),
                HabitSuggestion(name: "Tidy up", description: "Spend 15 minutes organizing")
            ]
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Suggestions for \(selectedCategory.rawValue)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            VStack(spacing: 8) {
                ForEach(suggestions, id: \.name) { suggestion in
                    SuggestionCard(suggestion: suggestion) {
                        onSuggestionTap(suggestion)
                    }
                }
            }
        }
    }
}

struct SuggestionCard: View {
    let suggestion: HabitSuggestion
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            GlassmorphismCard {
                HStack(spacing: 12) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: "#FFD700"))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(suggestion.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text(suggestion.description)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.left")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                .padding(12)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct HabitSuggestion {
    let name: String
    let description: String
}

#Preview {
    AddHabitView(habitViewModel: HabitViewModel())
}
