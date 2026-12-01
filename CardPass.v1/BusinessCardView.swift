//
//  BusinessCardView.swift
//  CardAppTemplate
//
//  The visual business card plus small reusable pieces (avatar, tag chips)
//  used on the map, in lists, in the detail sheet, and on Profile.
//

import SwiftUI

/// Full business card. Restyle this one view to change how every card in
/// the app looks.
struct BusinessCardView: View {
    let card: BusinessCard

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                AvatarView(initials: card.initials, color: card.primaryTag.color, size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(card.fullName)
                        .font(.appTitle)
                        .foregroundStyle(.primary)
                    Text(card.jobTitle)
                        .font(.appBodyMedium)
                        .foregroundStyle(.secondary)
                    if !card.company.isEmpty {
                        Text(card.company)
                            .font(.appCaption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Image(systemName: card.primaryTag.iconSystemName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.secondary)
            }

            TagChipRow(tags: card.tags)

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                if !card.phone.isEmpty { contactLine(icon: "phone.fill", text: card.phone) }
                if !card.email.isEmpty { contactLine(icon: "envelope.fill", text: card.email) }
                if !card.websiteURLString.isEmpty { contactLine(icon: "link", text: card.websiteURLString) }
                if !card.socialHandle.isEmpty { contactLine(icon: "at", text: card.socialHandle) }
                if !card.locationLabel.isEmpty { contactLine(icon: "mappin.and.ellipse", text: card.locationLabel) }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
    }

    private func contactLine(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(Color.brandSecondary)
                .frame(width: 18)
            Text(text)
                .font(.appCaption)
                .foregroundStyle(.primary)
        }
    }
}

/// Circle with initials. Swap for an AsyncImage once you have photos.
struct AvatarView: View {
    let initials: String
    var color: Color = .badgeFill
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: size, height: size)
            Text(initials)
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

/// Single tag pill with its icon.
struct TagChip: View {
    let tag: CardTag

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: tag.iconSystemName)
                .font(.system(size: 10, weight: .semibold))
            Text(tag.rawValue)
                .font(.appCaption.weight(.semibold))
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(tag.color.opacity(0.15))
        .clipShape(Capsule())
    }
}

/// Horizontally scrolling row of tag chips.
struct TagChipRow: View {
    let tags: [CardTag]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(tags) { tag in
                    TagChip(tag: tag)
                }
            }
        }
    }
}

#Preview {
    BusinessCardView(card: SampleData.cards[0])
        .padding()
        .background(Color.appBackground)
}
