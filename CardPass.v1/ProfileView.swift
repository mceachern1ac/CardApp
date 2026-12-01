//
//  ProfileView.swift
//  CardAppTemplate
//
//  Profile tab — your own card with a share button, links to the card
//  checklist / guide / feedback, and settings rows.
//

import SwiftUI

struct ProfileView: View {
    let profile: UserProfile = SampleData.profile

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    profileHeader

                    myCardSection

                    // Rows with real destinations.
                    VStack(spacing: 0) {
                       
                    }
                    .background(Color.appCard)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Placeholder rows — hook these up as you build screens.
                   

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
            NavigationLink {
                   AddCardView()
               } label: {
                   Spacer()
                   Image(systemName: "plus")
                       .font(.system(size: 30))
                       .foregroundStyle(.secondary)
               }
               .buttonStyle(.plain)
            NavigationLink {
                   NotificationsView()
               } label: {
                   Image(systemName: "bell.fill")
                       .font(.system(size: 18))
                       .foregroundStyle(.secondary)
               }
               .buttonStyle(.plain)
            NavigationLink {
                   SettingsView()
               } label: {
                   Image(systemName: "gearshape")
                       .font(.system(size: 18))
                       .foregroundStyle(.secondary)
               }
               .buttonStyle(.plain)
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
}

#Preview {
    ProfileView()
}
