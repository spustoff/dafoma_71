//
//  HabitDetailView.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct HabitDetailView: View {
    @State var habit: Habit
    @ObservedObject var habitViewModel: HabitViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditView = false
    @State private var showingDeleteAlert = false
    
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
                        // Header card
                        HabitHeaderCard(habit: habit, habitViewModel: habitViewModel)
                        
                        // Stats cards
                        HabitStatsSection(habit: habit)
                        
                        // Calendar view
                        HabitCalendarSection(habit: habit)
                        
                        // Insights
                        HabitInsightsSection(habit: habit)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle(habit.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showingEditView = true
                        } label: {
                            Label("Edit Habit", systemImage: "pencil")
                        }
                        
                        Button {
                            habitViewModel.toggleHabitCompletion(habit)
                            // Update local habit state
                            if let updatedHabit = habitViewModel.habits.first(where: { $0.id == habit.id }) {
                                habit = updatedHabit
                            }
                        } label: {
                            Label(habit.isCompletedToday ? "Mark Incomplete" : "Mark Complete", 
                                  systemImage: habit.isCompletedToday ? "xmark.circle" : "checkmark.circle")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            Label("Delete Habit", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditView) {
            AddHabitView(habitViewModel: habitViewModel, editingHabit: habit)
        }
        .alert("Delete Habit", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                habitViewModel.deleteHabit(habit)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete '\(habit.name)'? This action cannot be undone.")
        }
    }
}

struct HabitHeaderCard: View {
    let habit: Habit
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        GlassmorphismCard {
            VStack(spacing: 20) {
                // Icon and basic info
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: habit.category.color).opacity(0.2))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: habit.category.icon)
                            .font(.system(size: 28, weight: .medium))
                            .foregroundColor(Color(hex: habit.category.color))
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(habit.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        if !habit.description.isEmpty {
                            Text(habit.description)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                                .lineLimit(nil)
                        }
                        
                        HStack(spacing: 8) {
                            Text(habit.category.rawValue)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: habit.category.color))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(hex: habit.category.color).opacity(0.1))
                                )
                            
                            Text("Target: \(habit.targetFrequency)x/week")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Spacer()
                }
                
                // Completion button
                Button {
                    withAnimation(.spring()) {
                        habitViewModel.toggleHabitCompletion(habit)
                    }
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(habit.isCompletedToday ? Color(hex: "#2DCC72") : Color.gray.opacity(0.2))
                                .frame(width: 40, height: 40)
                            
                            if habit.isCompletedToday {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "plus")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        Text(habit.isCompletedToday ? "Completed Today!" : "Mark as Complete")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(habit.isCompletedToday ? Color(hex: "#2DCC72") : .black)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(habit.isCompletedToday ? Color(hex: "#2DCC72").opacity(0.1) : Color.gray.opacity(0.1))
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(20)
        }
    }
}

struct HabitStatsSection: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                StatCard(
                    title: "Current Streak",
                    value: "\(habit.currentStreak)",
                    subtitle: "days",
                    icon: "flame.fill",
                    color: .orange
                )
                
                StatCard(
                    title: "Best Streak",
                    value: "\(habit.longestStreak)",
                    subtitle: "days",
                    icon: "trophy.fill",
                    color: Color(hex: "#FFD700")
                )
                
                StatCard(
                    title: "Completion Rate",
                    value: "\(Int(habit.completionRate * 100))",
                    subtitle: "% this week",
                    icon: "chart.bar.fill",
                    color: Color(hex: "#2DCC72")
                )
                
                StatCard(
                    title: "Total Completions",
                    value: "\(habit.completedDates.count)",
                    subtitle: "times",
                    icon: "checkmark.circle.fill",
                    color: Color(hex: "#007AFF")
                )
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        GlassmorphismCard {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(color)
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(value)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                        Spacer()
                    }
                    
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                }
            }
            .padding(16)
        }
    }
}

struct HabitCalendarSection: View {
    let habit: Habit
    @State private var selectedMonth = Date()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Calendar")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.black)
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button {
                        withAnimation {
                            selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                    Text(monthYearString(from: selectedMonth))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Button {
                        withAnimation {
                            selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                        }
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.gray)
                    }
                }
            }
            
            GlassmorphismCard {
                HabitCalendarView(habit: habit, selectedMonth: selectedMonth)
                    .padding(16)
            }
        }
    }
    
    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}

struct HabitCalendarView: View {
    let habit: Habit
    let selectedMonth: Date
    
    private let calendar = Calendar.current
    private let dateFormatter = DateFormatter()
    
    var body: some View {
        VStack(spacing: 12) {
            // Weekday headers
            HStack {
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { weekday in
                    Text(weekday)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(daysInMonth, id: \.self) { date in
                    if let date = date {
                        CalendarDayView(date: date, habit: habit)
                    } else {
                        Text("")
                            .frame(width: 32, height: 32)
                    }
                }
            }
        }
    }
    
    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: selectedMonth),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfYear, for: monthInterval.start),
              let monthLastWeek = calendar.dateInterval(of: .weekOfYear, for: monthInterval.end - 1) else {
            return []
        }
        
        var days: [Date?] = []
        var date = monthFirstWeek.start
        
        while date < monthLastWeek.end {
            if calendar.isDate(date, equalTo: selectedMonth, toGranularity: .month) {
                days.append(date)
            } else {
                days.append(nil)
            }
            date = calendar.date(byAdding: .day, value: 1, to: date) ?? date
        }
        
        return days
    }
}

struct CalendarDayView: View {
    let date: Date
    let habit: Habit
    
    private var isCompleted: Bool {
        habit.completedDates.contains { completedDate in
            Calendar.current.isDate(completedDate, inSameDayAs: date)
        }
    }
    
    private var isToday: Bool {
        Calendar.current.isDate(date, inSameDayAs: Date())
    }
    
    private var isFuture: Bool {
        date > Date()
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(backgroundColor)
                .frame(width: 32, height: 32)
            
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.system(size: 14, weight: isToday ? .bold : .medium))
                .foregroundColor(textColor)
        }
    }
    
    private var backgroundColor: Color {
        if isCompleted {
            return Color(hex: "#2DCC72")
        } else if isToday {
            return Color.black.opacity(0.1)
        } else {
            return Color.clear
        }
    }
    
    private var textColor: Color {
        if isCompleted {
            return .white
        } else if isFuture {
            return .gray.opacity(0.5)
        } else if isToday {
            return .black
        } else {
            return .black
        }
    }
}

struct HabitInsightsSection: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Insights")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            VStack(spacing: 12) {
                InsightCard(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Progress Trend",
                    description: progressTrendDescription,
                    color: Color(hex: "#2DCC72")
                )
                
                InsightCard(
                    icon: "calendar",
                    title: "Best Days",
                    description: bestDaysDescription,
                    color: Color(hex: "#007AFF")
                )
                
                InsightCard(
                    icon: "lightbulb.fill",
                    title: "Tip",
                    description: getTipForHabit(),
                    color: Color(hex: "#FFD700")
                )
            }
        }
    }
    
    private var progressTrendDescription: String {
        let completionRate = habit.completionRate
        if completionRate >= 0.8 {
            return "Excellent! You're consistently meeting your goals."
        } else if completionRate >= 0.6 {
            return "Good progress! Try to maintain this momentum."
        } else if completionRate >= 0.4 {
            return "You're making progress. Consider adjusting your target."
        } else {
            return "Let's work on building consistency. Start small!"
        }
    }
    
    private var bestDaysDescription: String {
        let calendar = Calendar.current
        let weekdays = habit.completedDates.map { calendar.component(.weekday, from: $0) }
        let weekdayCount = Dictionary(grouping: weekdays, by: { $0 }).mapValues { $0.count }
        
        if let bestDay = weekdayCount.max(by: { $0.value < $1.value })?.key {
            let dayName = calendar.weekdaySymbols[bestDay - 1]
            return "You complete this habit most often on \(dayName)s."
        } else {
            return "Complete this habit a few more times to see patterns."
        }
    }
    
    private func getTipForHabit() -> String {
        let tips = [
            "Try linking this habit to an existing routine.",
            "Set a specific time each day for this habit.",
            "Reward yourself when you complete your streak goals.",
            "Track your progress visually to stay motivated.",
            "Start with a smaller version if you're struggling.",
            "Find an accountability partner for this habit."
        ]
        return tips.randomElement() ?? tips[0]
    }
}

struct InsightCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        GlassmorphismCard {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text(description)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                        .lineLimit(nil)
                }
                
                Spacer()
            }
            .padding(16)
        }
    }
}

#Preview {
    HabitDetailView(
        habit: Habit(name: "Morning Meditation", description: "10 minutes of mindfulness", category: .mindfulness),
        habitViewModel: HabitViewModel()
    )
}
