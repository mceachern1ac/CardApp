//
//  AppConfig.swift
//  CardAppTemplate
//
//  START HERE. App-wide names, links, and the default map location all live
//  in this one file, so renaming the app is a single edit.
//

import Foundation
import CoreLocation

enum AppConfig {
    // MARK: Branding text
    /// Shown in nav bars, the splash screen, and the Home tab.
    static let appName = "Cardpass"
    /// One-line pitch shown under the app name on Home.
    static let tagline = "Share your card.\nA Collect nearby cards!"
    /// Short sign-off shown at the bottom of Home, Profile, and the success screen.
    static let footerQuote = ""
    /// Small line under the app name on the splash screen.
    static let splashSubtitle = "Collect cards, share cards, build community"

    // MARK: Links
    /// "Email Support" action on the goal detail page.
    static let supportEmail = "support@example.com"
    /// External page opened from Feedback → "Share Your Story".
    static let storyURL = URL(string: "https://example.com/stories")!

    // MARK: Map defaults
    /// Where "X.X miles away" is measured from until the person sets their
    /// own location, and where the map first opens.
    static let defaultLocationName = "Downtown Detroit"
    static let defaultLocation = CLLocationCoordinate2D(latitude: 42.331958, longitude: -83.047700)
    /// How far the map is zoomed out on first open (degrees of lat/long).
    static let defaultMapSpan: Double = 0.06
}
