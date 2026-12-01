//
//  GoalsView.swift
//  CardAppTemplate
//
//  "My Goals" tab — each goal shown as a title, tagline, and progress bar.
//  Tapping one opens GoalDetailView, where the checklist lives.
//

import SwiftUI

struct GoalsView: View {
    @State private var goals: [Goal] = SampleData.goals
    @State private var selectedTab: GoalStatus = .inProgress
    @State private var showAddGoal = false

    private var inProgressCount: Int { goals.filter { $0.status == .inProgress }.count }
    private var completedCount: Int { goals.filter { $0.status == .completed }.count }

    private var visibleGoals: [Goal] {
        goals.filter { $0.status == selectedTab }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    segmentedFilter

                    if visibleGoals.isEmpty {
                        emptyState
                    } else {
                        VStack(spacing: 16) {
                            ForEach(visibleGoals) { goal in
                                GoalCard(goal: goal, onUpdate: update(_:))
                            }
                        }
                    }

                    addGoalButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .background(Color.appBackground)
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(AppConfig.appName)
                        .font(.appHeadline)
                        .foregroundStyle(.primary)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddGoal = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("Add a new goal")
                }
            }
            .sheet(isPresented: $showAddGoal) {
                AddGoalSheet(
                    existingInProgressTitles: Set(goals.filter { $0.status == .inProgress }.map(\.title))
                ) { template in
                    goals.append(template.makeGoal())
                    selectedTab = .inProgress
                }
            }
        }
    }

    /// Writes an edited goal back into `goals` by matching its stable `id`.
    /// The detail page owns its own copy and reports every change here.
    private func update(_ updated: Goal) {
        guard let index = goals.firstIndex(where: { $0.id == updated.id }) else { return }
        goals[index] = updated
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("My Goals")
                .font(.appLargeTitle)
                .foregroundStyle(.primary)
            Text("Small steps to build your network.")
                .font(.appBody)
                .foregroundStyle(.secondary)
        }
    }

    private var segmentedFilter: some View {
        HStack(spacing: 8) {
            filterPill(title: "In Progress (\(inProgressCount))", tab: .inProgress)
            filterPill(title: "Completed (\(completedCount))", tab: .completed)
            Spacer()
        }
    }

    private func filterPill(title: String, tab: GoalStatus) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.easeInOut(duration: 0.15)) { selectedTab = tab }
        } label: {
            Text(title)
                .font(.appCaption.weight(.semibold))
                .foregroundStyle(isSelected ? Color.brandOnPrimary : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.brandPrimary : Color.appCard)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var addGoalButton: some View {
        Button {
            showAddGoal = true
        } label: {
            Label("Add New Goal", systemImage: "plus")
        }
        .buttonStyle(SecondaryButtonStyle())
        .padding(.top, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: selectedTab == .completed ? "checkmark.seal" : "checklist")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            Text(selectedTab == .completed ? "Nothing completed yet." : "Nothing in progress right now.")
                .font(.appBody)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}

/// Goal summary card. Deliberately passes a value + `onUpdate` callback
/// rather than a `@Binding` across the NavigationLink push — that avoids
/// checkbox state reverting after the full-screen success view dismisses.
private struct GoalCard: View {
    let goal: Goal
    let onUpdate: (Goal) -> Void

    var body: some View {
        NavigationLink {
            GoalDetailView(goal: goal, onUpdate: onUpdate)
        } label: {
            AppCard {
                HStack(spacing: 12) {
                    CategoryBadge(systemName: goal.iconSystemName, color: goal.badgeColor, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(goal.title)
                            .font(.appHeadline)
                            .foregroundStyle(.primary)
                        Text(goal.tagline)
                            .font(.appCaption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }

                HStack(spacing: 8) {
                    Text(goal.progressPercentText)
                        .font(.appCaption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    AppProgressBar(progress: goal.progress)
                    Text("\(goal.steps.filter(\.isDone).count)/\(goal.steps.count)")
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 4)
            }
        }
        .buttonStyle(.plain)
    }
}

/// "Add New Goal" sheet. Templates already in progress are hidden so the
/// same goal isn't duplicated.
private struct AddGoalSheet: View {
    let existingInProgressTitles: Set<String>
    let onSelect: (GoalTemplate) -> Void

    @Environment(\.dismiss) private var dismiss

    private var availableTemplates: [GoalTemplate] {
        GoalTemplate.allCases.filter { !existingInProgressTitles.contains($0.rawValue) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("What do you want to work on?")
                        .font(.appBody)
                        .foregroundStyle(.secondary)

                    if availableTemplates.isEmpty {
                        Text("You already have every goal in progress. Finish one to start it again.")
                            .font(.appBody)
                            .foregroundStyle(.secondary)
                            .padding(.top, 24)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(availableTemplates) { template in
                                Button {
                                    onSelect(template)
                                    dismiss()
                                } label: {
                                    AppCard {
                                        HStack(spacing: 12) {
                                            CategoryBadge(systemName: template.iconSystemName, size: 44)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(template.rawValue)
                                                    .font(.appHeadline)
                                                    .foregroundStyle(.primary)
                                                Text(template.tagline)
                                                    .font(.appCaption)
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.footnote.weight(.semibold))
                                                .foregroundStyle(.tertiary)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.appBackground)
            .navigationTitle("Add New Goal")
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    GoalsView()
}
