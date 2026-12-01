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
    static let appName = "AppName"
    /// One-line pitch shown under the app name on Home.
    static let tagline = "Your tagline goes here.\nA second line if you want one."
    /// Short sign-off shown at the bottom of Home, Profile, and the success screen.
    static let footerQuote = "Your footer quote goes here."
    /// Small line under the app name on the splash screen.
    static let splashSubtitle = "Connecting you with the people you need..."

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
