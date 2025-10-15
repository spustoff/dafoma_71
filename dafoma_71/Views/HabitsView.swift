//
//  HabitsView.swift
//  HabitBloomDom
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct HabitsView: View {
    @ObservedObject var habitViewModel: HabitViewModel
    @State private var showingFilters = false
    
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
                
                VStack(spacing: 0) {
                    // Search and filter bar
                    SearchAndFilterBar(habitViewModel: habitViewModel, showingFilters: $showingFilters)
                    
                    // Habits list
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            if habitViewModel.filteredAndSortedHabits.isEmpty {
                                EmptyStateView(
                                    title: habitViewModel.searchText.isEmpty ? "No habits yet" : "No habits found",
                                    subtitle: habitViewModel.searchText.isEmpty ? "Create your first habit to get started" : "Try adjusting your search or filters",
                                    imageName: habitViewModel.searchText.isEmpty ? "leaf.fill" : "magnifyingglass"
                                )
                                .padding(.top, 60)
                            } else {
                                ForEach(habitViewModel.filteredAndSortedHabits) { habit in
                                    HabitRowCard(habit: habit, habitViewModel: habitViewModel)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    }
                }
            }
            .navigationTitle("Habits")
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
        .sheet(isPresented: $showingFilters) {
            HabitFiltersView(habitViewModel: habitViewModel)
        }
    }
}

struct SearchAndFilterBar: View {
    @ObservedObject var habitViewModel: HabitViewModel
    @Binding var showingFilters: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Search bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                    
                    TextField("Search habits...", text: $habitViewModel.searchText)
                        .font(.system(size: 16, weight: .regular))
                        .textFieldStyle(PlainTextFieldStyle())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.1))
                )
                
                // Filter button
                Button {
                    showingFilters = true
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(hasActiveFilters ? Color(hex: "#2DCC72") : Color.gray.opacity(0.1))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(hasActiveFilters ? .white : .gray)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Active filters
            if hasActiveFilters {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        if let selectedCategory = habitViewModel.selectedCategory {
                            FilterChip(
                                title: selectedCategory.rawValue,
                                isActive: true
                            ) {
                                habitViewModel.selectedCategory = nil
                            }
                        }
                        
                        FilterChip(
                            title: "Sort: \(habitViewModel.sortOption.rawValue)",
                            isActive: true
                        ) {
                            // Reset to default sort
                            habitViewModel.sortOption = .dateCreated
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
    
    private var hasActiveFilters: Bool {
        habitViewModel.selectedCategory != nil || habitViewModel.sortOption != .dateCreated
    }
}

struct FilterChip: View {
    let title: String
    let isActive: Bool
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isActive ? .white : .gray)
            
            if isActive {
                Button {
                    onRemove()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isActive ? Color(hex: "#2DCC72") : Color.gray.opacity(0.2))
        )
    }
}

struct HabitRowCard: View {
    let habit: Habit
    @ObservedObject var habitViewModel: HabitViewModel
    @State private var showingDeleteAlert = false
    
    var body: some View {
        let cardContent = GlassmorphismCard {
            VStack(spacing: 12) {
                HabitRowHeader(habit: habit, habitViewModel: habitViewModel)
                HabitRowProgress(habit: habit)
            }
            .padding(16)
        }
        
        cardContent
            .onTapGesture {
                habitViewModel.selectedHabit = habit
                habitViewModel.isShowingHabitDetail = true
            }
            .contextMenu {
                HabitContextMenu(habit: habit, habitViewModel: habitViewModel, showingDeleteAlert: $showingDeleteAlert)
            }
            .alert("Delete Habit", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    habitViewModel.deleteHabit(habit)
                }
            } message: {
                Text("Are you sure you want to delete '\(habit.name)'? This action cannot be undone.")
            }
            .sheet(isPresented: $habitViewModel.isShowingHabitDetail) {
                if let selectedHabit = habitViewModel.selectedHabit {
                    HabitDetailView(habit: selectedHabit, habitViewModel: habitViewModel)
                }
            }
    }
}

struct HabitRowHeader: View {
    let habit: Habit
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            HabitCategoryIcon(habit: habit)
            HabitInfoSection(habit: habit)
            Spacer()
            HabitCompletionButton(habit: habit, habitViewModel: habitViewModel)
        }
    }
}

struct HabitCategoryIcon: View {
    let habit: Habit
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: habit.category.color).opacity(0.2))
                .frame(width: 44, height: 44)
            
            Image(systemName: habit.category.icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(hex: habit.category.color))
        }
    }
}

struct HabitInfoSection: View {
    let habit: Habit
    
    var body: some View {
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
            
            HabitStatsRow(habit: habit)
        }
    }
}

struct HabitStatsRow: View {
    let habit: Habit
    
    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.orange)
                
                Text("\(habit.currentStreak)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
            
            HStack(spacing: 4) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#2DCC72"))
                
                Text("\(Int(habit.completionRate * 100))%")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
            
            Text(habit.category.rawValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(hex: habit.category.color))
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: habit.category.color).opacity(0.1))
                )
        }
    }
}

struct HabitCompletionButton: View {
    let habit: Habit
    @ObservedObject var habitViewModel: HabitViewModel
    
    var body: some View {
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
}

struct HabitRowProgress: View {
    let habit: Habit
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Weekly Progress")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
                Spacer()
                Text("\(Int(habit.completionRate * Double(habit.targetFrequency)))/\(habit.targetFrequency)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
            
            ProgressView(value: habit.completionRate)
                .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#2DCC72")))
                .scaleEffect(x: 1, y: 1.5, anchor: .center)
        }
    }
}

struct HabitContextMenu: View {
    let habit: Habit
    @ObservedObject var habitViewModel: HabitViewModel
    @Binding var showingDeleteAlert: Bool
    
    var body: some View {
        Group {
            Button {
                habitViewModel.selectedHabit = habit
                habitViewModel.isShowingHabitDetail = true
            } label: {
                Label("View Details", systemImage: "info.circle")
            }
            
            Button {
                habitViewModel.toggleHabitCompletion(habit)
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
        }
    }
}

struct HabitFiltersView: View {
    @ObservedObject var habitViewModel: HabitViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Category filter
                VStack(alignment: .leading, spacing: 16) {
                    Text("Category")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            CategoryFilterButton(
                                category: category,
                                isSelected: habitViewModel.selectedCategory == category
                            ) {
                                if habitViewModel.selectedCategory == category {
                                    habitViewModel.selectedCategory = nil
                                } else {
                                    habitViewModel.selectedCategory = category
                                }
                            }
                        }
                    }
                }
                
                // Sort options
                VStack(alignment: .leading, spacing: 16) {
                    Text("Sort By")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                    
                    VStack(spacing: 8) {
                        ForEach(HabitViewModel.SortOption.allCases, id: \.self) { option in
                            SortOptionButton(
                                option: option,
                                isSelected: habitViewModel.sortOption == option
                            ) {
                                habitViewModel.sortOption = option
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Clear filters button
                Button("Clear All Filters") {
                    habitViewModel.selectedCategory = nil
                    habitViewModel.sortOption = .dateCreated
                    habitViewModel.searchText = ""
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#2DCC72"))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#2DCC72"), lineWidth: 1)
                )
            }
            .padding(20)
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                }
            }
        }
    }
}

struct CategoryFilterButton: View {
    let category: HabitCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: category.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(isSelected ? .white : Color(hex: category.color))
                
                Text(category.rawValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(isSelected ? .white : .black)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: category.color) : Color.gray.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SortOptionButton: View {
    let option: HabitViewModel.SortOption
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(option.rawValue)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#2DCC72"))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: "#2DCC72").opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    HabitsView(habitViewModel: HabitViewModel())
}
