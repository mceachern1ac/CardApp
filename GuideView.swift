//
//  GuideView.swift
//  CardAppTemplate
//
//  Profile → "Guide" — expandable Q&A sections. All content lives in
//  `GuideData` at the bottom of this file; edit or add sections there.
//  Answers support **bold** and *italic* markdown. Multi-line answers
//  render as a bulleted list.
//

import SwiftUI

struct GuideView: View {
    private let categories = GuideData.categories

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                VStack(spacing: 12) {
                    ForEach(categories) { category in
                        NavigationLink {
                            GuideCategoryDetailView(category: category)
                        } label: {
                            AppCard {
                                HStack(spacing: 12) {
                                    CategoryBadge(systemName: category.iconSystemName, color: category.color, size: 44)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(category.title)
                                            .font(.appHeadline)
                                            .foregroundStyle(.primary)
                                        Text(category.subtitle)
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
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.appBackground)
        .navigationTitle("Guide")
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Guide")
                .font(.appLargeTitle)
                .foregroundStyle(.primary)
            Text("Tips for making connections and getting the most out of your card.")
                .font(.appBody)
                .foregroundStyle(.secondary)
        }
    }
}

private struct GuideCategoryDetailView: View {
    let category: GuideCategory

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(category.subtitle)
                    .font(.appBody)
                    .foregroundStyle(.secondary)

                VStack(spacing: 12) {
                    ForEach(category.questions) { question in
                        GuideQuestionCard(question: question)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.appBackground)
        .navigationTitle(category.title)
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

private struct GuideQuestionCard: View {
    let question: GuideQuestion

    @State private var isExpanded = false

    var body: some View {
        AppCard {
            DisclosureGroup(isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(question.answerLines.enumerated()), id: \.offset) { _, line in
                        answerRow(for: line)
                    }
                }
                .padding(.top, 8)
            } label: {
                Text(question.question)
                    .font(.appHeadline)
                    .foregroundStyle(.primary)
            }
            .tint(Color.brandPrimary)
        }
    }

    @ViewBuilder
    private func answerRow(for line: String) -> some View {
        if question.answerLines.count == 1 {
            markdownText(line)
                .font(.appBody)
                .foregroundStyle(.primary)
        } else {
            HStack(alignment: .top, spacing: 8) {
                Circle()
                    .fill(Color.brandSecondary)
                    .frame(width: 5, height: 5)
                    .padding(.top, 7)
                markdownText(line)
                    .font(.appBody)
                    .foregroundStyle(.primary)
            }
        }
    }

    private func markdownText(_ raw: String) -> Text {
        if let attributed = try? AttributedString(markdown: raw) {
            return Text(attributed)
        }
        return Text(raw)
    }
}

struct GuideCategory: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let iconSystemName: String
    var color: Color = .badgeFill
    let questions: [GuideQuestion]
}

struct GuideQuestion: Identifiable {
    let id = UUID()
    let question: String
    let answerLines: [String]
}

// MARK: - Content (edit me)

enum GuideData {
    static let categories: [GuideCategory] = [
        GuideCategory(
            title: "Networking Basics",
            subtitle: "Starting conversations and following up.",
            iconSystemName: "person.3.fill",
            questions: [
                GuideQuestion(
                    question: "How do I start a conversation with someone new?",
                    answerLines: [
                        "Open with something specific to them — their work, a tag on their card, or the event you're both at.",
                        "Ask a question before you pitch yourself.",
                        "Offer your card at the end, not the start."
                    ]
                ),
                GuideQuestion(
                    question: "When should I follow up?",
                    answerLines: [
                        "Within **48 hours** while the conversation is still fresh. Mention one detail from your chat so they remember you."
                    ]
                )
            ]
        ),
        GuideCategory(
            title: "Designing Your Card",
            subtitle: "What to include and what to leave off.",
            iconSystemName: "person.text.rectangle.fill",
            color: CardTag.photographer.color,
            questions: [
                GuideQuestion(
                    question: "What makes a strong card?",
                    answerLines: [
                        "**A clear photo** — people remember faces better than names.",
                        "**A short title** that says what you do in a few words.",
                        "**One way to see your work** — a portfolio, site, or social handle.",
                        "**Accurate tags** so the right people find you on the map."
                    ]
                )
            ]
        ),
        GuideCategory(
            title: "Meeting Safely",
            subtitle: "Sharing your info with care.",
            iconSystemName: "lock.shield.fill",
            color: CardTag.programmer.color,
            questions: [
                GuideQuestion(
                    question: "How do I keep my info safe?",
                    answerLines: [
                        "Share a general area on your card, never your home address.",
                        "Meet new contacts in public places the first time.",
                        "Turn off **Available Now** when you're done for the day."
                    ]
                )
            ]
        ),
        GuideCategory(
            title: "Your Section Title",
            subtitle: "Placeholder section — duplicate this block to add more.",
            iconSystemName: "square.dashed",
            questions: [
                GuideQuestion(
                    question: "Your question goes here?",
                    answerLines: [
                        "First answer line.",
                        "Second answer line."
                    ]
                )
            ]
        )
    ]
}

#Preview {
    NavigationStack {
        GuideView()
    }
}
