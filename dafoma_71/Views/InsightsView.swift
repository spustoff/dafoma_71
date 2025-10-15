//
//  InsightsView.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct InsightsView: View {
    @ObservedObject var habitViewModel: HabitViewModel
    @State private var selectedTimeRange: TimeRange = .week
    
    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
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
                        // Time range selector
                        TimeRangeSelector(selectedTimeRange: $selectedTimeRange)
                        
                        if habitViewModel.habits.isEmpty {
                            EmptyInsightsView()
                        } else {
                            // Overview stats
                            OverviewStatsSection(habitViewModel: habitViewModel, timeRange: selectedTimeRange)
                            
                            // Weekly progress chart
                            WeeklyProgressSection(habitViewModel: habitViewModel)
                            
                            // Category breakdown
                            CategoryBreakdownSection(habitViewModel: habitViewModel)
                            
                            // Habit performance
                            HabitPerformanceSection(habitViewModel: habitViewModel)
                            
                            // Achievements
                            AchievementsSection(habitViewModel: habitViewModel)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct TimeRangeSelector: View {
    @Binding var selectedTimeRange: InsightsView.TimeRange
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(InsightsView.TimeRange.allCases, id: \.self) { range in
                Button {
                    selectedTimeRange = range
                } label: {
                    Text(range.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selectedTimeRange == range ? .white : .black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedTimeRange == range ? Color.black : Color.clear)
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
        )
    }
}

struct EmptyInsightsView: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 64, weight: .medium))
                .foregroundColor(.gray.opacity(0.6))
            
            VStack(spacing: 12) {
                Text("No Insights Yet")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                
                Text("Create some habits and start tracking to see your progress and insights here.")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
    }
}

struct OverviewStatsSection: View {
    @ObservedObject var habitViewModel: HabitViewModel
    let timeRange: InsightsView.TimeRange
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overview")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                OverviewStatCard(
                    title: "Total Habits",
                    value: "\(habitViewModel.habits.filter { $0.isActive }.count)",
                    subtitle: "Active",
                    icon: "list.bullet",
                    color: Color(hex: "#007AFF")
                )
                
                OverviewStatCard(
                    title: "Completed Today",
                    value: "\(habitViewModel.todayStats.completed)",
                    subtitle: "out of \(habitViewModel.todayStats.total)",
                    icon: "checkmark.circle.fill",
                    color: Color(hex: "#2DCC72")
                )
                
                OverviewStatCard(
                    title: "Current Streaks",
                    value: "\(totalCurrentStreaks)",
                    subtitle: "Combined",
                    icon: "flame.fill",
                    color: .orange
                )
                
                OverviewStatCard(
                    title: "Best Streak",
                    value: "\(bestStreak)",
                    subtitle: "Days",
                    icon: "trophy.fill",
                    color: Color(hex: "#FFD700")
                )
            }
        }
    }
    
    private var totalCurrentStreaks: Int {
        habitViewModel.habits.reduce(0) { $0 + $1.currentStreak }
    }
    
    private var bestStreak: Int {
        habitViewModel.habits.map { $0.longestStreak }.max() ?? 0
    }
}

struct OverviewStatCard: View {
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

struct WeeklyProgressSection: View {
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Progress")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 16) {
                    HStack {
                        Text("Last 7 Days")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Text("\(habitViewModel.weeklyStats.totalCompletions) completions")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                    WeeklyProgressChart(weeklyStats: habitViewModel.weeklyStats)
                    
                    HStack {
                        Text("Daily Average: \(String(format: "%.1f", habitViewModel.weeklyStats.averageDaily))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)
                        
                        Spacer()
                    }
                }
                .padding(20)
            }
        }
    }
}

struct WeeklyProgressChart: View {
    let weeklyStats: WeeklyStats
    
    private let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                VStack(spacing: 8) {
                    // Bar
                    RoundedRectangle(cornerRadius: 4)
                        .fill(barColor(for: index))
                        .frame(width: 32, height: barHeight(for: index))
                        .animation(.easeInOut(duration: 0.5), value: weeklyStats.dailyCompletions)
                    
                    // Day label
                    Text(weekdays[index])
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    
                    // Count
                    Text("\(weeklyStats.dailyCompletions[index])")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.black)
                }
            }
        }
        .frame(height: 120)
    }
    
    private func barHeight(for index: Int) -> CGFloat {
        let maxHeight: CGFloat = 80
        let maxValue = weeklyStats.dailyCompletions.max() ?? 1
        let value = weeklyStats.dailyCompletions[index]
        
        if maxValue == 0 {
            return 4
        }
        
        return max(4, CGFloat(value) / CGFloat(maxValue) * maxHeight)
    }
    
    private func barColor(for index: Int) -> Color {
        let value = weeklyStats.dailyCompletions[index]
        if value == 0 {
            return Color.gray.opacity(0.3)
        } else if value <= 2 {
            return Color(hex: "#FFD700")
        } else if value <= 4 {
            return Color(hex: "#2DCC72")
        } else {
            return Color(hex: "#007AFF")
        }
    }
}

struct CategoryBreakdownSection: View {
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Category Breakdown")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            GlassmorphismCard {
                VStack(spacing: 12) {
                    ForEach(categoryStats, id: \.category) { stat in
                        CategoryStatRow(stat: stat)
                    }
                }
                .padding(20)
            }
        }
    }
    
    private var categoryStats: [CategoryStat] {
        let categories = Dictionary(grouping: habitViewModel.habits.filter { $0.isActive }, by: { $0.category })
        
        return categories.map { category, habits in
            let totalCompletions = habits.reduce(0) { $0 + $1.completedDates.count }
            let averageCompletion = habits.isEmpty ? 0.0 : habits.reduce(0.0) { $0 + $1.completionRate } / Double(habits.count)
            
            return CategoryStat(
                category: category,
                habitCount: habits.count,
                totalCompletions: totalCompletions,
                averageCompletion: averageCompletion
            )
        }.sorted { $0.totalCompletions > $1.totalCompletions }
    }
}

struct CategoryStat {
    let category: HabitCategory
    let habitCount: Int
    let totalCompletions: Int
    let averageCompletion: Double
}

struct CategoryStatRow: View {
    let stat: CategoryStat
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: stat.category.color).opacity(0.2))
                    .frame(width: 32, height: 32)
                
                Image(systemName: stat.category.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: stat.category.color))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(stat.category.rawValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
                
                Text("\(stat.habitCount) habits • \(stat.totalCompletions) completions")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(stat.averageCompletion * 100))%")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(hex: stat.category.color))
                
                Text("avg rate")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.gray)
            }
        }
    }
}

struct HabitPerformanceSection: View {
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Habit Performance")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            VStack(spacing: 8) {
                ForEach(topPerformingHabits.prefix(5), id: \.id) { habit in
                    HabitPerformanceRow(habit: habit)
                }
            }
        }
    }
    
    private var topPerformingHabits: [Habit] {
        habitViewModel.habits
            .filter { $0.isActive }
            .sorted { $0.completionRate > $1.completionRate }
    }
}

struct HabitPerformanceRow: View {
    let habit: Habit
    
    var body: some View {
        GlassmorphismCard {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(hex: habit.category.color).opacity(0.2))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: habit.category.icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: habit.category.color))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text("\(habit.currentStreak) day streak")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(Int(habit.completionRate * 100))%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(completionRateColor(habit.completionRate))
                    
                    ProgressView(value: habit.completionRate)
                        .progressViewStyle(LinearProgressViewStyle(tint: completionRateColor(habit.completionRate)))
                        .frame(width: 60)
                        .scaleEffect(x: 1, y: 0.8, anchor: .center)
                }
            }
            .padding(12)
        }
    }
    
    private func completionRateColor(_ rate: Double) -> Color {
        if rate >= 0.8 {
            return Color(hex: "#2DCC72")
        } else if rate >= 0.6 {
            return Color(hex: "#FFD700")
        } else {
            return .orange
        }
    }
}

struct AchievementsSection: View {
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Achievements")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(achievements, id: \.title) { achievement in
                    AchievementCard(achievement: achievement)
                }
            }
        }
    }
    
    private var achievements: [Achievement] {
        var achievements: [Achievement] = []
        
        // First habit achievement
        if !habitViewModel.habits.isEmpty {
            achievements.append(Achievement(
                title: "First Step",
                description: "Created your first habit",
                icon: "star.fill",
                color: Color(hex: "#FFD700"),
                isUnlocked: true
            ))
        }
        
        // Streak achievements
        let maxStreak = habitViewModel.habits.map { $0.longestStreak }.max() ?? 0
        if maxStreak >= 7 {
            achievements.append(Achievement(
                title: "Week Warrior",
                description: "7-day streak achieved",
                icon: "flame.fill",
                color: .orange,
                isUnlocked: true
            ))
        }
        
        if maxStreak >= 30 {
            achievements.append(Achievement(
                title: "Month Master",
                description: "30-day streak achieved",
                icon: "crown.fill",
                color: Color(hex: "#FFD700"),
                isUnlocked: true
            ))
        }
        
        // Completion achievements
        let totalCompletions = habitViewModel.habits.reduce(0) { $0 + $1.completedDates.count }
        if totalCompletions >= 50 {
            achievements.append(Achievement(
                title: "Consistent",
                description: "50 total completions",
                icon: "checkmark.circle.fill",
                color: Color(hex: "#2DCC72"),
                isUnlocked: true
            ))
        }
        
        // Category achievements
        let categories = Set(habitViewModel.habits.map { $0.category })
        if categories.count >= 3 {
            achievements.append(Achievement(
                title: "Well-Rounded",
                description: "Habits in 3+ categories",
                icon: "circle.grid.3x3.fill",
                color: Color(hex: "#007AFF"),
                isUnlocked: true
            ))
        }
        
        // Add locked achievements
        if maxStreak < 7 {
            achievements.append(Achievement(
                title: "Week Warrior",
                description: "Achieve a 7-day streak",
                icon: "flame.fill",
                color: .gray,
                isUnlocked: false
            ))
        }
        
        if maxStreak < 30 {
            achievements.append(Achievement(
                title: "Month Master",
                description: "Achieve a 30-day streak",
                icon: "crown.fill",
                color: .gray,
                isUnlocked: false
            ))
        }
        
        return achievements
    }
}

struct Achievement {
    let title: String
    let description: String
    let icon: String
    let color: Color
    let isUnlocked: Bool
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        GlassmorphismCard {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(achievement.color.opacity(achievement.isUnlocked ? 0.2 : 0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: achievement.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(achievement.isUnlocked ? achievement.color : .gray)
                }
                
                VStack(spacing: 4) {
                    Text(achievement.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(achievement.isUnlocked ? .black : .gray)
                    
                    Text(achievement.description)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
            .padding(16)
            .opacity(achievement.isUnlocked ? 1.0 : 0.6)
        }
    }
}

#Preview {
    InsightsView(habitViewModel: HabitViewModel())
}
