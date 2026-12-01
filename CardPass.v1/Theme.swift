//
//  Theme.swift
//  CardAppTemplate
//
//  Colors, fonts, and shared components. Everything is grayscale by default:
//  swap the hex values in "Brand palette" and the tag shades in Models.swift
//  to give the app its own look.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Colors

extension Color {
    // MARK: Brand palette (grayscale placeholders)
    // "Ink" colors flip between light and dark mode so they stay readable.
    // Text/icons drawn ON TOP of them should use `brandOnPrimary`.

    /// Primary buttons, tab tint, selected pills, links.
    static let brandPrimary = Color.adaptive(light: "01436E", dark: "01436E")
    /// Secondary icons and supporting accents.
    static let brandSecondary = Color.adaptive(light: "6BB8CF", dark: "6BB8CF")
    /// Key moments only: star ratings, the big "goal complete" celebration.
    static let brandAccent = Color.adaptive(light: "000000", dark: "FFFFFF")
    /// Success / "available" / "done" states.
    static let brandSuccess = Color.adaptive(light: "3D3D3D", dark: "D6D6D6")
    /// Light tint for soft backgrounds (success screen gradient, etc).
    static let brandLight = Color.adaptive(light: "dbedf3", dark: "D9D9D9")
    /// Text and icons placed on brandPrimary / brandAccent / brandSuccess fills.
    static let brandOnPrimary = Color.adaptive(light: "EAF4F7", dark: "B7DCE7")
    /// Fixed mid-dark fill for icon badges that aren't tied to a tag. White
    /// glyphs read on it in both light and dark mode.
    static let badgeFill = Color(hex: "4A4A4A")

    // MARK: Neutral system colors
    #if canImport(UIKit)
    static let appBackground = Color(UIColor.systemGroupedBackground)
    static let appCard = Color.adaptive(light: "#CFE0E6", dark: "001625")
    static let appMuted = Color(UIColor.secondaryLabel)
    static let appTrack = Color(UIColor.systemGray5)
    #elseif canImport(AppKit)
    static let appBackground = Color(NSColor.windowBackgroundColor)
    static let appCard = Color(NSColor.controlBackgroundColor)
    static let appMuted = Color(NSColor.secondaryLabelColor)
    static let appTrack = Color(NSColor.quaternaryLabelColor)
    #endif

    init(hex: String) {
        let scanner = Scanner(string: hex.replacingOccurrences(of: "#", with: ""))
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255
        let g = Double((rgb & 0x00FF00) >> 8) / 255
        let b = Double(rgb & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }

    /// A color that uses `light` in light mode and `dark` in dark mode.
    static func adaptive(light: String, dark: String) -> Color {
        #if canImport(UIKit)
        return Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(Color(hex: dark)) : UIColor(Color(hex: light))
        })
        #elseif canImport(AppKit)
        return Color(NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor(Color(hex: dark))
                : NSColor(Color(hex: light))
        })
        #else
        return Color(hex: light)
        #endif
    }
}

// MARK: - Typography
// Uses the system font until you add your own. To use custom fonts:
//   1. Add the .ttf/.otf files to the Xcode target.
//   2. List them in Info.plist under "Fonts provided by application".
//   3. Set the family names below and flip `useCustomFonts` to true.
// Expected file naming: "<Family>-Regular", "<Family>-SemiBold", "<Family>-Bold".

enum AppFont {
    static let useCustomFonts = false
    static let headlineFamily = "YourHeadlineFont"
    static let bodyFamily = "YourBodyFont"
    static let quoteFamily = "YourSerifFont"

    /// Headlines, section titles
    static func headline(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        guard useCustomFonts else { return .system(size: size, weight: weight) }
        return .custom("\(headlineFamily)-\(suffix(for: weight))", size: size)
    }

    /// Body copy, forms, buttons, data
    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        guard useCustomFonts else { return .system(size: size, weight: weight) }
        return .custom("\(bodyFamily)-\(suffix(for: weight))", size: size)
    }

    /// Pull quotes, encouragement copy
    static func quote(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        guard useCustomFonts else { return .system(size: size, weight: weight, design: .serif) }
        return .custom("\(quoteFamily)-Regular", size: size).weight(weight)
    }

    private static func suffix(for weight: Font.Weight) -> String {
        switch weight {
        case .bold, .heavy, .black: return "Bold"
        case .semibold, .medium: return "SemiBold"
        default: return "Regular"
        }
    }
}

extension Font {
    static let appLargeTitle = AppFont.headline(28, weight: .bold)
    static let appTitle = AppFont.headline(22, weight: .bold)
    static let appHeadline = AppFont.headline(17, weight: .semibold)
    static let appBody = AppFont.body(15, weight: .regular)
    static let appBodyMedium = AppFont.body(15, weight: .medium)
    static let appCaption = AppFont.body(13, weight: .regular)
    static let appQuote = AppFont.quote(16, weight: .regular)
}

// MARK: - Shared component styles

/// Primary filled call-to-action button.
struct PrimaryButtonStyle: ButtonStyle {
    var fill: Color = .brandPrimary
    var foreground: Color = .brandOnPrimary
    var fullWidth: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appBodyMedium.weight(.semibold))
            .foregroundStyle(foreground)
            .padding(.vertical, 14)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.horizontal, fullWidth ? 0 : 20)
            .background(fill.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Secondary tinted button, e.g. "Call", "Visit Website".
struct SecondaryButtonStyle: ButtonStyle {
    var tint: Color = .brandPrimary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appBodyMedium.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(tint.opacity(configuration.isPressed ? 0.14 : 0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Small status pill ("Available Now", "Open to Work", ...).
struct StatusBadge: View {
    let text: String
    var color: Color = .brandSuccess

    var body: some View {
        Text(text)
            .font(.appCaption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }
}

/// Rounded card container shared by list rows across the app.
struct AppCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content
        }
        .padding(16)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

/// Checkbox row used in goal checklists, the card checklist, and filters.
struct ChecklistRow: View {
    enum Shape {
        case circle, square
    }

    let label: String
    let sublabel: String?
    let isChecked: Bool
    var shape: Shape = .circle
    var tint: Color = .brandPrimary
    var strikethroughWhenChecked: Bool = true
    var onToggle: (() -> Void)? = nil

    private var symbolName: String {
        switch shape {
        case .circle: return isChecked ? "checkmark.circle.fill" : "circle"
        case .square: return isChecked ? "checkmark.square.fill" : "square"
        }
    }

    var body: some View {
        Button {
            onToggle?()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbolName)
                    .font(.system(size: 20))
                    .foregroundStyle(isChecked ? tint : Color.secondary.opacity(0.5))
                    .padding(.top, 1)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.appBodyMedium)
                        .foregroundStyle(.primary)
                        .strikethrough(isChecked && strikethroughWhenChecked, color: .secondary)
                    if let sublabel {
                        Text(sublabel)
                            .font(.appCaption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .frame(minHeight: 44, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Solid-fill icon badge: a filled circle with a glyph.
struct CategoryBadge: View {
    let systemName: String
    var color: Color = .badgeFill
    var size: CGFloat = 44
    var glyphColor: Color = .white

    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: size, height: size)
            Image(systemName: systemName)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(glyphColor)
        }
    }
}

/// Tappable 1...5 star rating control.
struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating: Int = 5
    var size: CGFloat = 22
    var tint: Color = .brandAccent
    var spacing: CGFloat = 6

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(1...maxRating, id: \.self) { star in
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        rating = star
                    }
                } label: {
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .font(.system(size: size))
                        .foregroundStyle(star <= rating ? tint : Color.secondary.opacity(0.35))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(star) star\(star == 1 ? "" : "s")")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityValue(rating == 0 ? "Not rated" : "\(rating) out of \(maxRating) stars")
    }
}

/// Slim progress bar.
struct AppProgressBar: View {
    let progress: Double // 0...1
    var trackColor: Color = .appTrack
    var fillColor: Color = .brandSuccess

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(trackColor)
                Capsule()
                    .fill(fillColor)
                    .frame(width: max(6, geo.size.width * progress))
            }
        }
        .frame(height: 8)
    }
}
