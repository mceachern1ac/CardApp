//
//  FeedbackView.swift
//  CardAppTemplate
//
//  Profile → "Give Feedback" — overall ratings, per-connection ratings,
//  comments, and an invite to share a longer story on an external site.
//

import SwiftUI

struct FeedbackView: View {
    @State private var feedback = AppFeedback()
    @State private var experiences: [RateableExperience] = SampleData.rateableExperiences
    @State private var wantsToShareStory: Bool?
    @State private var showThankYou = false

    private var canSubmit: Bool {
        feedback.usefulRating > 0
            || feedback.recommendRating > 0
            || !feedback.improvementComments.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || experiences.contains { $0.rating > 0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                overallRatingsCard
               
                commentsCard
                storyCard

                Button("Submit Feedback") {
                    // TODO: send `feedback` + `experiences` to your backend.
                    withAnimation(.easeInOut(duration: 0.15)) {
                        showThankYou = true
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!canSubmit)
                .opacity(canSubmit ? 1 : 0.5)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.appBackground)
        .navigationTitle("Feedback")
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .alert("Thanks for your feedback!", isPresented: $showThankYou) {
            Button("Done", role: .cancel) {}
        } message: {
            Text("Your input helps us make \(AppConfig.appName) better.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Share Your Feedback")
                .font(.appLargeTitle)
            Text("Tell us how we're doing.")
                .font(.appBody)
                .foregroundStyle(.secondary)
        }
    }

    private var overallRatingsCard: some View {
        AppCard {
            ratingQuestion(title: "How useful has the app been?", rating: $feedback.usefulRating)
            Divider().padding(.vertical, 4)
            ratingQuestion(title: "How likely are you to recommend it to a friend?", rating: $feedback.recommendRating)
        }
    }

    private func ratingQuestion(title: String, rating: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.appHeadline)
            StarRatingView(rating: rating)
        }
    }

    private var experiencesSection: some View {
        VStack(alignment: .leading, spacing: 25) {
            Text("Work with any recent connections? Rate your experience!")
                .font(.appCaption.weight(.semibold))
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                ForEach($experiences) { $experience in
                    ExperienceRatingRow(experience: $experience)
                }
            }
        }
    }

    private var commentsCard: some View {
        AppCard {
            Text("What can we improve on?")
                .font(.appHeadline)
            TextEditor(text: $feedback.improvementComments)
                .font(.appBody)
                .frame(minHeight: 100)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(Color.appBackground)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .onChange(of: feedback.improvementComments) { _, newValue in
                    if newValue.count > 500 {
                        feedback.improvementComments = String(newValue.prefix(500))
                    }
                }
            Text("\(feedback.improvementComments.count)/500")
                .font(.appCaption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private var storyCard: some View {
        AppCard {
            HStack(spacing: 10) {
                Image(systemName: "quote.bubble.fill")
                    .foregroundStyle(Color.brandSecondary)
                Text("Share Your Story")
                    .font(.appHeadline)
            }
            Text("Made a great connection through the app? We'd love to hear about it.")
                .font(.appBody)
                .foregroundStyle(.secondary)

            switch wantsToShareStory {
            case .none:
                HStack(spacing: 12) {
                    Button("Yes, I'd Like to Share") {
                        withAnimation(.easeInOut(duration: 0.15)) { wantsToShareStory = true }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    Button("Not Right Now") {
                        withAnimation(.easeInOut(duration: 0.15)) { wantsToShareStory = false }
                    }
                    .font(.appBodyMedium.weight(.semibold))
                    .foregroundStyle(.secondary)
                }

            case .some(true):
                VStack(alignment: .leading, spacing: 10) {
                    Text("Great — the link below opens our story page in your browser.")
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                    Link(destination: AppConfig.storyURL) {
                        HStack {
                            Text("Share My Story")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }

            case .some(false):
                HStack {
                    Text("No problem — you can share anytime.")
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Change My Mind") {
                        withAnimation(.easeInOut(duration: 0.15)) { wantsToShareStory = nil }
                    }
                    .font(.appCaption.weight(.semibold))
                    .foregroundStyle(Color.brandPrimary)
                }
            }
        }
    }
}

private struct ExperienceRatingRow: View {
    @Binding var experience: RateableExperience

    var body: some View {
        AppCard {
            HStack(spacing: 12) {
                CategoryBadge(systemName: experience.iconSystemName, color: experience.color, size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(experience.title)
                        .font(.appBodyMedium)
                    Text(experience.subtitle)
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            StarRatingView(rating: $experience.rating, size: 18, spacing: 4)
        }
    }
}

#Preview {
    NavigationStack {
        FeedbackView()
    }
}
