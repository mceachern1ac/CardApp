//
//  SampleData.swift
//  CardAppTemplate
//
//  Placeholder content for previews and first launch. Replace with your own
//  data (or a network/database layer). All names, numbers, and emails here
//  are fake — 555 phone numbers and example.com addresses.
//

import Foundation
import CoreLocation

enum SampleData {
    // MARK: People on the map

    /// Offsets from AppConfig.defaultLocation so the sample pins always
    /// cluster around wherever you set the default map center.
    private static func near(_ dLat: Double, _ dLon: Double) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: AppConfig.defaultLocation.latitude + dLat,
            longitude: AppConfig.defaultLocation.longitude + dLon
        )
    }

    static let cards: [BusinessCard] = [
        BusinessCard(
            fullName: "Marcus Sample",
            jobTitle: "Backend Programmer",
            company: "Company Name",
            tags: [.programmer, .developer],
            bio: "Short bio goes here. One or two sentences about what this person does.",
            phone: "555-0101",
            email: "marcus@example.com",
            websiteURLString: "example.com/alex",
            socialHandle: "@marcussss",
            locationLabel: "Neighborhood A",
            coordinate: near(0.004, -0.006),
            isAvailableNow: true,
            isOpenToWork: true
        ),
        BusinessCard(
            fullName: "Jordan Placeholder",
            jobTitle: "iOS Developer",
            company: "Studio Name",
            tags: [.developer],
            bio: "Short bio goes here.",
            phone: "555-0102",
            email: "jordan@example.com",
            websiteURLString: "example.com/jordan",
            locationLabel: "Neighborhood B",
            coordinate: near(-0.008, 0.010),
            isAvailableNow: false,
            isOpenToWork: true
        ),
        BusinessCard(
            fullName: "Sam Template",
            jobTitle: "Tattoo Artist",
            company: "Shop Name",
            tags: [.tattooArtist],
            bio: "Short bio goes here. Styles, specialties, booking info.",
            phone: "555-0103",
            email: "sam@example.com",
            websiteURLString: "example.com/sam",
            socialHandle: "@samtattoos",
            locationLabel: "Neighborhood C",
            coordinate: near(0.012, 0.004),
            isAvailableNow: true
        ),
        BusinessCard(
            fullName: "Riley Example",
            jobTitle: "Cosplayer & Prop Maker",
            tags: [.cosplayer, .photographer],
            bio: "Short bio goes here.",
            email: "riley@example.com",
            socialHandle: "@rileycos",
            locationLabel: "Neighborhood D",
            coordinate: near(-0.014, -0.012),
            isAvailableNow: false
        ),
        BusinessCard(
            fullName: "Casey Demo",
            jobTitle: "Food Writer",
            company: "Blog Name",
            tags: [.foodie],
            bio: "Short bio goes here.",
            phone: "555-0105",
            email: "casey@example.com",
            websiteURLString: "example.com/casey",
            locationLabel: "Neighborhood A",
            coordinate: near(0.002, 0.014),
            isAvailableNow: true,
            isOpenToWork: true
        ),
        BusinessCard(
            fullName: "Morgan Filler",
            jobTitle: "Portrait Photographer",
            company: "Photo Studio Name",
            tags: [.photographer],
            bio: "Short bio goes here.",
            phone: "555-0106",
            email: "morgan@example.com",
            websiteURLString: "example.com/morgan",
            socialHandle: "@morganshoots",
            locationLabel: "Neighborhood E",
            coordinate: near(0.018, -0.016),
            isOpenToWork: true
        ),
        BusinessCard(
            fullName: "Taylor Stand-In",
            jobTitle: "Game Programmer",
            tags: [.programmer, .cosplayer],
            bio: "Short bio goes here.",
            email: "taylor@example.com",
            locationLabel: "Neighborhood B",
            coordinate: near(-0.006, 0.020),
            isAvailableNow: true
        ),
        BusinessCard(
            fullName: "Jamie Mock",
            jobTitle: "Chef & Food Photographer",
            company: "Kitchen Name",
            tags: [.foodie, .photographer],
            bio: "Short bio goes here.",
            phone: "555-0108",
            email: "jamie@example.com",
            websiteURLString: "example.com/jamie",
            locationLabel: "Neighborhood F",
            coordinate: near(-0.020, 0.002)
        )
    ]

    // MARK: Goals

    static let goals: [Goal] = [
        Goal(
            iconSystemName: "person.text.rectangle.fill",
            title: "Complete Your Card",
            tagline: "Make a great first impression.",
            steps: [
                .init(title: "Add a profile photo", detail: "Detail text for this step goes here.", isDone: true),
                .init(title: "Write a one-line bio", detail: "Detail text for this step goes here.", isDone: false, dueDate: daysFromNow(1), noteText: "Keep it under 120 characters so it fits on the card."),
                .init(title: "Add your contact details", detail: "Detail text for this step goes here.", isDone: false),
                .init(title: "Share your card with one person", detail: "Detail text for this step goes here.", isDone: false, dueDate: daysFromNow(3))
            ],
            status: .inProgress
        ),
        Goal(
            iconSystemName: "hands.sparkles.fill",
            title: "Photo Shoot Collab",
            tagline: "Build something together.",
            steps: [
                .init(title: "Choose a photographer", detail: "Detail text for this step goes here.", isDone: true),
                .init(title: "Reach out with a short pitch", detail: "Detail text for this step goes here.", isDone: false, dueDate: daysFromNow(2)),
                .init(title: "Agree on a date and location", detail: "Detail text for this step goes here.", isDone: false, dueDate: daysFromNow(5)),
                .init(title: "Share the finished photos", detail: "Detail text for this step goes here.", isDone: false)
            ],
            status: .inProgress,
            tag: .photographer,
            linkedCard: cards[5]
        )
    ]

    // MARK: Card checklist

    static let cardChecklist: [CardChecklistItem] = [
        .init(title: "Profile photo", subtitle: "A clear, friendly headshot", isDone: true),
        .init(title: "Name & title", subtitle: "What people should call you and what you do", isDone: true),
        .init(title: "Contact details", subtitle: "Phone, email, or both", isDone: false),
        .init(title: "Portfolio or website", subtitle: "Somewhere to see your work", isDone: false),
        .init(title: "Tags", subtitle: "So people can find you on the map", isDone: false)
    ]

    // MARK: Profile

    static let profile = UserProfile(
        firstName: "Aubri",
        card: BusinessCard(
            fullName: "Aubri McEachern",
            jobTitle: "Your Title",
            company: "Your Company",
            tags: [.developer, .tattooArtist],
            bio: "Your bio goes here.",
            phone: "555-0100",
            email: "you@example.com",
            websiteURLString: "example.com",
            socialHandle: "@yourhandle",
            locationLabel: "Your City",
            coordinate: AppConfig.defaultLocation,
            isAvailableNow: true
        ),
        savedCardsCount: 4,
        language: "English"
    )

    // MARK: Feedback

    /// People the user recently connected with, offered for rating.
    static let rateableExperiences: [RateableExperience] = cards.prefix(4).map { card in
        RateableExperience(
            iconSystemName: card.primaryTag.iconSystemName,
            tag: card.primaryTag,
            title: card.fullName,
            subtitle: card.jobTitle
        )
    }

    // MARK: Calendar

    /// `days` from now at a fixed hour, so sample dates look tidy.
    private static func daysFromNow(_ days: Int, hour: Int = 17, minute: Int = 0) -> Date {
        let calendar = Calendar.current
        let base = calendar.date(byAdding: .day, value: days, to: Date()) ?? Date()
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
    }

    static let communityEvents: [CalendarEvent] = [
        CalendarEvent(
            title: "Developer Meetup",
            date: daysFromNow(2, hour: 18),
            kind: .community,
            detail: "Event description goes here.",
            location: "Venue Name, Street Address",
            iconSystemName: CardTag.developer.iconSystemName
        ),
        CalendarEvent(
            title: "Flash Tattoo Day",
            date: daysFromNow(4, hour: 12),
            kind: .community,
            detail: "Event description goes here.",
            location: "Venue Name, Street Address",
            iconSystemName: CardTag.tattooArtist.iconSystemName
        ),
        CalendarEvent(
            title: "Cosplay Photo Walk",
            date: daysFromNow(6, hour: 10),
            kind: .community,
            detail: "Event description goes here.",
            location: "Venue Name, Street Address",
            iconSystemName: CardTag.cosplayer.iconSystemName
        ),
        CalendarEvent(
            title: "Food Truck Night",
            date: daysFromNow(9, hour: 19),
            kind: .community,
            detail: "Event description goes here.",
            location: "Venue Name, Street Address",
            iconSystemName: CardTag.foodie.iconSystemName
        )
    ]

    /// Deadlines pulled from the goals' own steps so the Calendar always
    /// matches the checklist.
    static var personalEvents: [CalendarEvent] {
        goals.flatMap { goal in
            goal.steps.compactMap { step -> CalendarEvent? in
                guard let dueDate = step.dueDate, !step.isDone else { return nil }
                return CalendarEvent(
                    title: step.title,
                    date: dueDate,
                    kind: .personal,
                    detail: goal.title,
                    location: goal.linkedCard?.locationLabel ?? "",
                    iconSystemName: goal.iconSystemName
                )
            }
        }
    }
}
