//
//  GoalDetailView.swift
//  CardAppTemplate
//
//  Detail page for one goal: the current step shown large, the full
//  checklist below, an optional linked contact chosen from the map, and
//  personal notes.
//
//  `goal` is owned locally as @State (seeded once on push) and every change
//  is sent back to GoalsView via `onUpdate`. Don't swap this for a Binding
//  across the NavigationLink — that combo with `.fullScreenCover(item:)` is
//  what makes checkboxes revert after the success screen is dismissed.
//

import SwiftUI

/// Which celebration screen to show after a step is completed. One
/// `Identifiable` value + one `.fullScreenCover(item:)` avoids stale views
/// that stacked `isPresented:` covers can cause.
private enum StepCompletionEvent: Identifiable {
    case stepDone(nextStepTitle: String, progress: Double)
    case goalDone(progress: Double)

    var id: String {
        switch self {
        case .stepDone(let title, _): return "step-\(title)"
        case .goalDone: return "goal-done"
        }
    }
}

struct GoalDetailView: View {
    @State private var goal: Goal
    let onUpdate: (Goal) -> Void

    @Environment(\.openURL) private var openURL

    @State private var completionEvent: StepCompletionEvent?
    @State private var showAskForHelp = false

    init(goal: Goal, onUpdate: @escaping (Goal) -> Void) {
        _goal = State(initialValue: goal)
        self.onUpdate = onUpdate
    }

    /// First step not yet done; nil when everything is checked off.
    private var currentStepIndex: Int? {
        goal.steps.firstIndex(where: { !$0.isDone })
    }

    private var askForHelpTitle: String {
        if let currentStepIndex {
            return "Get help with \"\(goal.steps[currentStepIndex].title)\""
        }
        return "How would you like to get help?"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                linkedContactCard
                progressSection
                stepsSection
                checklistLink
                notesSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.appBackground)
        .navigationTitle(goal.title)
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .confirmationDialog(askForHelpTitle, isPresented: $showAskForHelp, titleVisibility: .visible) {
            if let card = goal.linkedCard, let phoneURL = card.phoneURL {
                Button("Call \(card.fullName)") { openURL(phoneURL) }
            }
            if let card = goal.linkedCard, let emailURL = card.emailURL {
                Button("Email \(card.fullName)") { openURL(emailURL) }
            }
            if let url = URL(string: "mailto:\(AppConfig.supportEmail)") {
                Button("Email \(AppConfig.appName) Support") { openURL(url) }
            }
            Button("Cancel", role: .cancel) {}
        }
        #if os(macOS)
        .sheet(item: $completionEvent) { event in
            completionView(for: event)
                .frame(minWidth: 360, minHeight: 560)
        }
        #else
        .fullScreenCover(item: $completionEvent) { event in
            completionView(for: event)
        }
        #endif
        .onChange(of: goal.notes) { _, _ in onUpdate(goal) }
    }

    private func toggleStep(at index: Int) {
        goal.steps[index].isDone.toggle()
        onUpdate(goal)
        guard goal.steps[index].isDone else { return }
        let progress = goal.progress
        if goal.steps.allSatisfy(\.isDone) {
            completionEvent = .goalDone(progress: progress)
        } else if let next = goal.steps.first(where: { !$0.isDone }) {
            completionEvent = .stepDone(nextStepTitle: next.title, progress: progress)
        }
    }

    private func markGoalCompleted() {
        completionEvent = nil
        goal.status = .completed
        onUpdate(goal)
    }

    @ViewBuilder
    private func completionView(for event: StepCompletionEvent) -> some View {
        switch event {
        case .stepDone(let nextStepTitle, let progress):
            SuccessView(
                nextStepDetail: nextStepTitle,
                progress: progress,
                onKeepGoing: { completionEvent = nil },
                onViewPlan: { completionEvent = nil }
            )
        case .goalDone(let progress):
            SuccessView(
                progress: progress,
                isBigCompletion: true,
                completedTitle: goal.title,
                onKeepGoing: markGoalCompleted,
                onViewPlan: markGoalCompleted
            )
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            CategoryBadge(systemName: goal.iconSystemName, color: goal.badgeColor, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(goal.title)
                    .font(.appLargeTitle)
                    .foregroundStyle(.primary)
                Text(goal.tagline)
                    .font(.appBody)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: Linked contact

    private func applyChosenCard(_ card: BusinessCard) {
        goal.linkedCard = card
        onUpdate(goal)
    }

    private var pickerDestination: some View {
        MapView(
            title: "Choose a Contact",
            filterTag: goal.tag,
            onChoose: applyChosenCard
        )
    }

    private var linkedContactCard: some View {
        AppCard {
            if let card = goal.linkedCard {
                HStack(alignment: .top, spacing: 12) {
                    AvatarView(initials: card.initials, color: card.primaryTag.color, size: 44)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(card.fullName)
                            .font(.appHeadline)
                        Text(card.jobTitle)
                            .font(.appCaption)
                            .foregroundStyle(.secondary)
                        if card.isAvailableNow {
                            StatusBadge(text: "Available Now", color: .brandSuccess)
                        }
                    }
                    Spacer()
                }

                NavigationLink {
                    pickerDestination
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "map")
                        Text("Change Contact")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption2.weight(.semibold))
                    }
                    .font(.appCaption.weight(.semibold))
                    .foregroundStyle(Color.brandPrimary)
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            } else {
                Text("Link someone you're working with on this goal (optional).")
                    .font(.appBody)
                    .foregroundStyle(.secondary)

                NavigationLink {
                    pickerDestination
                } label: {
                    Text("Choose a Contact")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 4)
            }
        }
    }

    private var progressSection: some View {
        HStack(spacing: 8) {
            Text(goal.progressPercentText)
                .font(.appCaption.weight(.semibold))
                .foregroundStyle(.secondary)
            AppProgressBar(progress: goal.progress)
            Text("\(goal.steps.filter(\.isDone).count)/\(goal.steps.count)")
                .font(.appCaption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Steps

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Steps")
                .font(.appHeadline)

            if let currentStepIndex {
                currentStepCard(at: currentStepIndex)
            } else {
                allDoneCard
            }

            if goal.steps.count > 1 {
                stepsList
            }
        }
    }

    private func currentStepCard(at index: Int) -> some View {
        let step = goal.steps[index]
        return AppCard {
            HStack(spacing: 8) {
                Text("Current Step")
                    .font(.appCaption.weight(.bold))
                    .foregroundStyle(Color.brandOnPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.brandPrimary)
                    .clipShape(Capsule())
                Spacer()
                if let dueDate = step.dueDate {
                    Text("Due \(dueDate.formatted(.dateTime.month(.abbreviated).day()))")
                        .font(.appCaption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }

            Text(step.title)
                .font(.appTitle)
                .foregroundStyle(.primary)
                .padding(.top, 2)

            if !step.detail.isEmpty {
                Text(step.detail)
                    .font(.appBody)
                    .foregroundStyle(.secondary)
            }

            if let noteText = step.noteText {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.brandSecondary)
                    Text(noteText)
                        .font(.appCaption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 6)
            }

            Button {
                toggleStep(at: index)
            } label: {
                Label("Mark as Done", systemImage: "checkmark.circle.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 8)

            Button {
                showAskForHelp = true
            } label: {
                Label("Ask for Help with This", systemImage: "questionmark.circle")
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.brandPrimary.opacity(0.3), lineWidth: 2)
                .allowsHitTesting(false)
        )
    }

    private var stepsList: some View {
        VStack(spacing: 2) {
            ForEach(goal.steps.indices, id: \.self) { index in
                let isCurrent = index == currentStepIndex
                ChecklistRow(
                    label: goal.steps[index].title,
                    sublabel: rowSublabel(isCurrent: isCurrent, noteText: goal.steps[index].noteText),
                    isChecked: goal.steps[index].isDone
                ) {
                    toggleStep(at: index)
                }
                .padding(.horizontal, isCurrent ? 8 : 0)
                .padding(.vertical, isCurrent ? 4 : 0)
                .background(isCurrent ? Color.brandPrimary.opacity(0.08) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(12)
        .background(Color.appCard.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func rowSublabel(isCurrent: Bool, noteText: String?) -> String? {
        var parts: [String] = []
        if isCurrent { parts.append("Current step") }
        if let noteText { parts.append(noteText) }
        return parts.isEmpty ? nil : parts.joined(separator: "\n")
    }

    private var allDoneCard: some View {
        AppCard {
            HStack(spacing: 12) {
                CategoryBadge(systemName: "checkmark.seal.fill", size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("All steps complete!")
                        .font(.appHeadline)
                    Text("Nice work — this goal is done.")
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
    }

    private var checklistLink: some View {
        NavigationLink {
            CardChecklistView()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "person.text.rectangle")
                Text("Open your card checklist")
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
            }
            .font(.appCaption.weight(.semibold))
            .foregroundStyle(Color.brandPrimary)
        }
        .buttonStyle(.plain)
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("My Notes")
                .font(.appHeadline)
            TextEditor(text: $goal.notes)
                .font(.appBody)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 120)
                .padding(8)
                .background(Color.appCard)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

#Preview {
    NavigationStack {
        GoalDetailView(goal: SampleData.goals[0], onUpdate: { _ in })
    }
}
