//
//  HabitListView.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct HabitListView: View {
    @StateObject private var habitViewModel = HabitViewModel()
    @State private var showingSettings = false
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Today Tab
            TodayView(habitViewModel: habitViewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Today")
                }
                .tag(0)
            
            // Habits Tab
            HabitsView(habitViewModel: habitViewModel)
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Habits")
                }
                .tag(1)
            
            // Insights Tab
            InsightsView(habitViewModel: habitViewModel)
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Insights")
                }
                .tag(2)
            
            // Settings Tab
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(3)
        }
        .accentColor(Color(hex: "#2DCC72"))
        .onAppear {
            habitViewModel.loadHabits()
        }
    }
}

struct TodayView: View {
    @ObservedObject var habitViewModel: HabitViewModel
    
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
                    LazyVStack(spacing: 20) {
                        // Header with stats
                        TodayHeaderView(stats: habitViewModel.todayStats)
                        
                        // Motivational quote
                        MotivationalQuoteCard(quote: habitViewModel.getMotivationalQuote())
                        
                        // Today's habits
                        TodayHabitsSection(habitViewModel: habitViewModel)
                        
                        // Quick add suggestions
                        if habitViewModel.habits.isEmpty {
                            QuickStartSection(habitViewModel: habitViewModel)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        habitViewModel.isShowingAddHabit = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                    }
                }
            }
        }
        .sheet(isPresented: $habitViewModel.isShowingAddHabit) {
            AddHabitView(habitViewModel: habitViewModel)
        }
    }
}

struct TodayHeaderView: View {
    let stats: TodayStats
    
    var body: some View {
        VStack(spacing: 16) {
            // Greeting
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greetingText)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Let's make today count!")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                }
                Spacer()
            }
            
            // Progress card
            GlassmorphismCard {
                VStack(spacing: 12) {
                    HStack {
                        Text("Today's Progress")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                        Spacer()
                        Text("\(stats.completed)/\(stats.total)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#2DCC72"))
                    }
                    
                    ProgressView(value: stats.percentage)
                        .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#2DCC72")))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                    
                    HStack {
                        Text("\(Int(stats.percentage * 100))% Complete")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)
                        Spacer()
                    }
                }
                .padding(20)
            }
        }
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        default:
            return "Good Evening"
        }
    }
}

struct MotivationalQuoteCard: View {
    let quote: String
    
    var body: some View {
        GlassmorphismCard {
            HStack(spacing: 12) {
                Image(systemName: "quote.bubble.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "#2DCC72"))
                
                Text(quote)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)
                    .lineLimit(nil)
            }
            .padding(20)
        }
    }
}

struct TodayHabitsSection: View {
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Today's Habits")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                Spacer()
            }
            
            if habitViewModel.habits.isEmpty {
                EmptyStateView(
                    title: "No habits yet",
                    subtitle: "Create your first habit to get started",
                    imageName: "leaf.fill"
                )
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(habitViewModel.habits.filter { $0.isActive }) { habit in
                        TodayHabitCard(habit: habit, habitViewModel: habitViewModel)
                    }
                }
            }
        }
    }
}

struct TodayHabitCard: View {
    let habit: Habit
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        GlassmorphismCard {
            HStack(spacing: 16) {
                // Category icon
                ZStack {
                    Circle()
                        .fill(Color(hex: habit.category.color).opacity(0.2))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: habit.category.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(hex: habit.category.color))
                }
                
                // Habit info
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    if !habit.description.isEmpty {
                        Text(habit.description)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.gray)
                            .lineLimit(2)
                    }
                    
                    HStack(spacing: 8) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.orange)
                        
                        Text("\(habit.currentStreak) day streak")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Completion button
                Button {
                    withAnimation(.spring()) {
                        habitViewModel.toggleHabitCompletion(habit)
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(habit.isCompletedToday ? Color(hex: "#2DCC72") : Color.gray.opacity(0.2))
                            .frame(width: 32, height: 32)
                        
                        if habit.isCompletedToday {
                            Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(16)
        }
        .onTapGesture {
            habitViewModel.selectedHabit = habit
            habitViewModel.isShowingHabitDetail = true
        }
        .sheet(isPresented: $habitViewModel.isShowingHabitDetail) {
            if let selectedHabit = habitViewModel.selectedHabit {
                HabitDetailView(habit: selectedHabit, habitViewModel: habitViewModel)
            }
        }
    }
}

struct QuickStartSection: View {
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Quick Start")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                Spacer()
            }
            
            LazyVStack(spacing: 12) {
                ForEach(habitViewModel.getHabitRecommendations().prefix(3), id: \.name) { recommendation in
                    QuickStartCard(recommendation: recommendation, habitViewModel: habitViewModel)
                }
            }
        }
    }
}

struct QuickStartCard: View {
    let recommendation: HabitRecommendation
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        GlassmorphismCard {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color(hex: recommendation.category.color).opacity(0.2))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: recommendation.category.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(hex: recommendation.category.color))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(recommendation.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text(recommendation.description)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                        .lineLimit(2)
                    
                    HStack(spacing: 8) {
                        Text(recommendation.category.rawValue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: recommendation.category.color))
                        
                        Text("•")
                            .foregroundColor(.gray)
                        
                        Text(recommendation.difficulty.rawValue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(recommendation.difficulty.color)
                    }
                }
                
                Spacer()
                
                Button {
                    let newHabit = Habit(
                        name: recommendation.name,
                        description: recommendation.description,
                        category: recommendation.category
                    )
                    habitViewModel.addHabit(newHabit)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color(hex: "#2DCC72"))
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(16)
        }
    }
}

struct EmptyStateView: View {
    let title: String
    let subtitle: String
    let imageName: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: imageName)
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(.gray.opacity(0.6))
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
    }
}

struct GlassmorphismCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.8))
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
            )
    }
}

#Preview {
    HabitListView()
}
