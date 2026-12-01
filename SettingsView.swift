//
//  SettingsView.swift
//  MyApp
//
//  Created by Aubri McEachern on 12/1/26.
//



import SwiftUI

struct SettingsView: View {
    let profile: UserProfile = SampleData.profile

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    profileHeader

                    myCardSection

                    // Rows with real destinations.
                    VStack(spacing: 0) {
                        linkRow(icon: "checklist", title: "Card Checklist", destination: CardChecklistView())
                        Divider().padding(.leading, 44)
                        linkRow(icon: "book.closed.fill", title: "Guide", destination: GuideView())
                        Divider().padding(.leading, 44)
                        linkRow(icon: "star.bubble", title: "Give Feedback", destination: FeedbackView()
                        )
                    }
                    .background(Color.appCard)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Placeholder rows — hook these up as you build screens.
                    menuSection(rows: [
                        ("person", "My Information", nil),
                        ("person.text.rectangle", "Edit My Card", nil),
                        ("bookmark", "Saved Cards", "\(profile.savedCardsCount)")
                    ])

                    menuSection(rows: [
                        ("bell", "Notifications", nil),
                        ("lock.shield", "Privacy & Security", nil),
                        ("globe", "Language", profile.language),
                        ("accessibility", "Accessibility", nil),
                        ("info.circle", "About \(AppConfig.appName)", nil)
                    ])

                    Text(AppConfig.footerQuote)
                        .font(.appQuote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .background(Color.appBackground)
            .navigationTitle("Settings")
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    private var profileHeader: some View {
        HStack(spacing: 14) {
            AvatarView(initials: profile.card.initials, color: profile.card.primaryTag.color, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text("Welcome back,")
                    .font(.appBody)
                    .foregroundStyle(.secondary)
                Text(profile.firstName)
                    .font(.appTitle)
            }
            Spacer()
            Image(systemName: "gearshape")
                .font(.system(size: 18))
                .foregroundStyle(.secondary)
        }
    }

    private var myCardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Card")
                .font(.appCaption.weight(.semibold))
                .foregroundStyle(.secondary)

            BusinessCardView(card: profile.card)

            ShareLink(item: profile.card.shareText) {
                Label("Share My Card", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private func linkRow<Destination: View>(icon: String, title: String, trailing: String? = nil, destination: Destination) -> some View {
        NavigationLink {
            destination
        } label: {
            ProfileMenuRowLabel(iconName: icon, title: title, trailingText: trailing)
        }
        .buttonStyle(.plain)
    }

    private func menuSection(rows: [(String, String, String?)]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                Button {
                    // TODO: navigation hook
                } label: {
                    ProfileMenuRowLabel(iconName: row.0, title: row.1, trailingText: row.2)
                }
                .buttonStyle(.plain)
                if index < rows.count - 1 {
                    Divider().padding(.leading, 44)
                }
            }
        }
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct ProfileMenuRowLabel: View {
    let iconName: String
    let title: String
    let trailingText: String?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.brandPrimary)
                .frame(width: 22)
            Text(title)
                .font(.appBody)
                .foregroundStyle(.primary)
            Spacer()
            if let trailingText {
                Text(trailingText)
                    .font(.appCaption)
                    .foregroundStyle(.secondary)
            }
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .contentShape(Rectangle())
    }
}

#Preview {
    ProfileView()
}
