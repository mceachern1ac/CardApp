//
//  Models.swift
//  CardAppTemplate
//
//  Data types. Sample content to fill in lives in SampleData.swift.
//

import Foundation
import CoreLocation
import SwiftUI

// MARK: - Tags

/// What someone does. Drives map pin icons/colors, filters, and the chips
/// on each business card. Add, remove, or rename cases freely — everything
/// that lists tags reads from `allCases`.
enum CardTag: String, CaseIterable, Identifiable, Hashable {
    case programmer = "Programmer"
    case developer = "Developer"
    case tattooArtist = "Tattoo Artist"
    case cosplayer = "Cosplayer"
    case foodie = "Foodie"
    case photographer = "Photographer"

    var id: String { rawValue }

    var iconSystemName: String {
        switch self {
        case .programmer: return "chevron.left.forwardslash.chevron.right"
        case .developer: return "hammer.fill"
        case .tattooArtist: return "paintbrush.pointed.fill"
        case .cosplayer: return "theatermasks.fill"
        case .foodie: return "fork.knife"
        case .photographer: return "camera.fill"
        }
    }

    /// Grayscale placeholders, darkest to lightest, so white glyphs stay
    /// readable. Icons do the work of telling tags apart until you pick
    /// real colors.
    var color: Color {
        switch self {
        case .programmer: return Color(hex: "3aaffd")
        case .developer: return Color(hex: "6BB8CF")
        case .tattooArtist: return Color(hex: "01436E")
        case .cosplayer: return Color(hex: "001625")
        case .foodie: return Color(hex: "01385d")
        case .photographer: return Color(hex: "3aaffd")
        }
    }
}

// MARK: - Business cards (map + list)

/// One person's business card. Shown as a pin on the map, a row in the
/// list, and a full card in the detail sheet.
struct BusinessCard: Identifiable, Hashable {
    let id = UUID()
    var fullName: String
    var jobTitle: String
    var company: String = ""
    /// First tag is the "primary" one used for the map pin.
    var tags: [CardTag]
    var bio: String = ""
    var phone: String = ""
    var email: String = ""
    var websiteURLString: String = ""
    var socialHandle: String = ""
    /// Neighborhood or city shown on the card. Keep it general — this is a
    /// person, not a storefront.
    var locationLabel: String = ""
    /// Approximate pin location. For real users, round or offset this so the
    /// map never reveals someone's exact address.
    var coordinate: CLLocationCoordinate2D
    /// "Available Now" badge + filter (e.g. at an event, open to chat).
    var isAvailableNow: Bool = false
    /// "Open to Work" badge + filter.
    var isOpenToWork: Bool = false

    var primaryTag: CardTag { tags.first ?? .programmer }

    var initials: String {
        fullName
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }

    var phoneURL: URL? {
        let digits = phone.filter(\.isNumber)
        guard !digits.isEmpty else { return nil }
        return URL(string: "tel://\(digits)")
    }

    var emailURL: URL? {
        guard !email.isEmpty else { return nil }
        return URL(string: "mailto:\(email)")
    }

    var websiteURL: URL? {
        guard !websiteURLString.isEmpty else { return nil }
        if websiteURLString.hasPrefix("http") { return URL(string: websiteURLString) }
        return URL(string: "https://\(websiteURLString)")
    }

    /// Plain-text version of the card for the system share sheet.
    var shareText: String {
        var lines = [fullName, jobTitle]
        if !company.isEmpty { lines.append(company) }
        if !phone.isEmpty { lines.append("Phone: \(phone)") }
        if !email.isEmpty { lines.append("Email: \(email)") }
        if !websiteURLString.isEmpty { lines.append("Web: \(websiteURLString)") }
        if !socialHandle.isEmpty { lines.append("Social: \(socialHandle)") }
        return lines.joined(separator: "\n")
    }

    static func == (lhs: BusinessCard, rhs: BusinessCard) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Goals (checklists)

struct GoalStep: Identifiable, Hashable {
    let id = UUID()
    var title: String
    /// Longer explanation shown on the current-step card.
    var detail: String = ""
    var isDone: Bool
    /// Optional deadline, surfaced as a "My Goals" event on the Calendar.
    var dueDate: Date? = nil
    /// Optional extra note shown with an info icon (tips, wait times, etc).
    var noteText: String? = nil
}

enum GoalStatus: String {
    case inProgress = "In Progress"
    case completed = "Completed"
}

struct Goal: Identifiable, Hashable {
    let id = UUID()
    var iconSystemName: String
    var title: String
    /// Short encouraging phrase shown under the title.
    var tagline: String
    var steps: [GoalStep]
    var status: GoalStatus

    /// Optional tag used to pre-filter the map when linking a contact.
    var tag: CardTag? = nil
    /// Person tied to this goal (chosen from the map). Nil until picked.
    var linkedCard: BusinessCard? = nil
    /// Free-form notes.
    var notes: String = ""

    var badgeColor: Color { tag?.color ?? .badgeFill }

    var progress: Double {
        guard !steps.isEmpty else { return 0 }
        return Double(steps.filter(\.isDone).count) / Double(steps.count)
    }

    var progressPercentText: String {
        "\(Int((progress * 100).rounded()))%"
    }

    static func == (lhs: Goal, rhs: Goal) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// Starter goals offered by the "Add New Goal" sheet. Edit the titles,
/// taglines, and steps to fit your app.
enum GoalTemplate: String, CaseIterable, Identifiable {
    case completeCard = "Complete Your Card"
    case growNetwork = "Grow Your Network"
    case attendMeetup = "Attend a Meetup"
    case collaborate = "Collaborate With Someone"
    case followUp = "Follow Up With Contacts"

    var id: String { rawValue }

    var iconSystemName: String {
        switch self {
        case .completeCard: return "person.text.rectangle.fill"
        case .growNetwork: return "person.3.fill"
        case .attendMeetup: return "calendar.badge.plus"
        case .collaborate: return "hands.sparkles.fill"
        case .followUp: return "envelope.fill"
        }
    }

    var tagline: String {
        switch self {
        case .completeCard: return "Make a great first impression."
        case .growNetwork: return "Meet people who do what you do."
        case .attendMeetup: return "Show up and say hello."
        case .collaborate: return "Build something together."
        case .followUp: return "Turn hellos into connections."
        }
    }

    var defaultSteps: [GoalStep] {
        let items: [(title: String, note: String?)]
        switch self {
        case .completeCard:
            items = [
                ("Add a profile photo", nil),
                ("Write a one-line bio", "Keep it under 120 characters so it fits on the card."),
                ("Add your contact details", nil),
                ("Pick your tags", nil),
                ("Share your card with one person", nil)
            ]
        case .growNetwork:
            items = [
                ("Browse people near you on the map", nil),
                ("Save three cards that interest you", nil),
                ("Send one introduction message", nil),
                ("Swap cards with someone new", nil)
            ]
        case .attendMeetup:
            items = [
                ("Find a meetup on the Calendar", nil),
                ("Turn on a reminder", nil),
                ("Set yourself to Available Now while you're there", nil),
                ("Swap cards with at least two people", nil)
            ]
        case .collaborate:
            items = [
                ("Choose someone to work with", nil),
                ("Reach out with a short pitch", nil),
                ("Agree on a project and timeline", nil),
                ("Share the finished work", nil)
            ]
        case .followUp:
            items = [
                ("Review the cards you saved this week", nil),
                ("Send a follow-up to each new contact", "A follow-up within 48 hours is the most likely to get a reply."),
                ("Schedule a coffee or call", nil)
            ]
        }
        return items.map { GoalStep(title: $0.title, isDone: false, noteText: $0.note) }
    }

    func makeGoal() -> Goal {
        Goal(
            iconSystemName: iconSystemName,
            title: rawValue,
            tagline: tagline,
            steps: defaultSteps,
            status: .inProgress
        )
    }
}

// MARK: - Calendar

enum CalendarEventKind: String, CaseIterable, Identifiable {
    case personal = "My Goals"
    case community = "Meetups"

    var id: String { rawValue }

    /// Fixed fills (white text sits on top) — change to your own colors.
    var color: Color {
        switch self {
        case .personal: return Color(hex: "2B2B2B")
        case .community: return Color(hex: "7A7A7A")
        }
    }
}

struct CalendarEvent: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var date: Date
    var kind: CalendarEventKind
    var detail: String = ""
    var location: String = ""
    var iconSystemName: String = "calendar"

    static func == (lhs: CalendarEvent, rhs: CalendarEvent) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Card checklist

struct CardChecklistItem: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var subtitle: String
    var isDone: Bool
}

// MARK: - Profile

struct UserProfile {
    var firstName: String
    var card: BusinessCard
    var savedCardsCount: Int
    var language: String
}

// MARK: - Feedback

/// A person or feature the user can rate on the Feedback screen.
struct RateableExperience: Identifiable, Hashable {
    let id = UUID()
    var iconSystemName: String
    var tag: CardTag?
    var title: String
    var subtitle: String
    var rating: Int = 0 // 0 = not rated yet

    var color: Color { tag?.color ?? .badgeFill }
}

struct AppFeedback {
    var usefulRating: Int = 0
    var recommendRating: Int = 0
    var improvementComments: String = ""
}
