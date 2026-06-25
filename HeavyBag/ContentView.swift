//
//  ContentView.swift
//  HeavyBag
//
//  Created by Allen Russell on 6/12/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var workoutStore = WorkoutStore()
    @State private var selectedWorkoutID: Workout.ID?
    @State private var lastWorkoutID: Workout.ID?
    @State private var plannerWorkout = Workout.blank()
    @State private var plannerMode: PlannerMode = .creating
    @State private var selectedTab: AppTab = .dashboard

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(
                featuredWorkout: featuredWorkout,
                recentWorkouts: recentWorkouts,
                onStartFeaturedWorkout: {
                    startWorkout(featuredWorkout)
                },
                onEditWorkout: editWorkout,
                onCreateWorkout: createWorkout,
                onSelectWorkout: {
                    selectedTab = .workout
                }
            )
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .tag(AppTab.dashboard)

            SavedWorkoutsView(
                store: workoutStore,
                selectedWorkoutID: $selectedWorkoutID,
                onCreateWorkout: createWorkout,
                onEditWorkout: editWorkout,
                onStartWorkout: startWorkout
            )
            .tabItem {
                Label("Workout", systemImage: "books.vertical")
            }
            .tag(AppTab.workout)

            WorkoutPlannerView(
                workout: $plannerWorkout,
                mode: plannerMode,
                onSave: savePlannerWorkout,
                onWorkoutChanged: plannerWorkoutChanged
            )
                .tabItem {
                    Label("Fight Plan", systemImage: "list.bullet.clipboard")
                }
                .tag(AppTab.planner)

            WorkoutPlayerView(workout: selectedWorkout)
                .tabItem {
                    Label("Train", systemImage: "timer")
                }
                .tag(AppTab.player)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(AppTab.settings)
        }
        .onAppear {
            selectedWorkoutID = selectedWorkoutID ?? workoutStore.workouts.first?.id
            plannerWorkout = selectedWorkout
            plannerMode = .editing
        }
    }

    private var selectedWorkout: Workout {
        workoutStore.workout(withID: selectedWorkoutID) ?? workoutStore.workouts.first ?? Workout.blank()
    }

    private var featuredWorkout: Workout {
        workoutStore.workout(withID: lastWorkoutID) ?? selectedWorkout
    }

    private var recentWorkouts: [Workout] {
        Array(
            workoutStore.workouts
                .sorted { $0.updatedAt > $1.updatedAt }
                .prefix(5)
        )
    }

    private func createWorkout() {
        plannerWorkout = Workout.blank()
        plannerMode = .creating
        selectedTab = .planner
    }

    private func editWorkout(_ workout: Workout) {
        plannerWorkout = workout
        plannerMode = .editing
        selectedWorkoutID = workout.id
        selectedTab = .planner
    }

    private func startWorkout(_ workout: Workout) {
        selectedWorkoutID = workout.id
        lastWorkoutID = workout.id
        selectedTab = .player
    }

    private func savePlannerWorkout() {
        switch plannerMode {
        case .creating:
            selectedWorkoutID = workoutStore.saveNew(plannerWorkout)
            plannerWorkout = selectedWorkout
            plannerMode = .editing
        case .editing:
            workoutStore.update(plannerWorkout)
            selectedWorkoutID = plannerWorkout.id
            plannerWorkout = selectedWorkout
        }
    }

    private func plannerWorkoutChanged() {
        guard plannerMode == .editing else { return }
        workoutStore.update(plannerWorkout)
    }
}

private enum AppTab {
    case dashboard
    case workout
    case planner
    case player
    case settings
}

enum PlannerMode {
    case creating
    case editing

    var title: String {
        switch self {
        case .creating:
            "Create Fight Plan"
        case .editing:
            "Edit Fight Plan"
        }
    }

    var saveButtonTitle: String {
        switch self {
        case .creating:
            "Save Fight Plan"
        case .editing:
            "Saved"
        }
    }
}
