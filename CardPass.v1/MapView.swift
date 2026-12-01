//
//  MapView.swift
//  CardAppTemplate
//
//  People with business cards, shown on a map or as a list. Filter by tag,
//  "Available Now", or "Open to Work". Tapping someone opens their full
//  card with Call / Email / Website / Share / Save actions.
//
//  Also used as a picker: pass `onChoose` to let a Goal link to a person.
//

import SwiftUI
import MapKit
import CoreLocation

private enum PeopleViewMode: String, CaseIterable {
    case list = "List"
    case map = "Map"
}

struct MapView: View {
    let title: String
    /// Pre-filter to one tag (e.g. when opened from a Goal). Nil = all tags.
    var filterTag: CardTag? = nil
    /// When set, each card's detail sheet gets a "Choose This Person" action.
    var onChoose: ((BusinessCard) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var mode: PeopleViewMode = .map
    @State private var cards: [BusinessCard] = SampleData.cards
    @State private var selectedTags: Set<CardTag> = []
    @State private var availableNowOnly = false
    @State private var openToWorkOnly = false
    @State private var searchText = ""
    @State private var selected: BusinessCard?
    @State private var sheetCard: BusinessCard?
    @State private var showChosenConfirmation = false
    /// Where "X.X miles away" is measured from.
    @State private var userLocation: CLLocationCoordinate2D = AppConfig.defaultLocation
    @State private var showSetLocation = false
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: AppConfig.defaultLocation,
            span: MKCoordinateSpan(latitudeDelta: AppConfig.defaultMapSpan, longitudeDelta: AppConfig.defaultMapSpan)
        )
    )

    /// Nearest first.
    private var filteredCards: [BusinessCard] {
        cards
            .filter { card in
                !selectedTags.isDisjoint(with: card.tags)
                    && (!availableNowOnly || card.isAvailableNow)
                    && (!openToWorkOnly || card.isOpenToWork)
                    && matchesSearch(card)
            }
            .sorted { distanceMeters(to: $0) < distanceMeters(to: $1) }
    }

    private func matchesSearch(_ card: BusinessCard) -> Bool {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return true }
        return card.fullName.localizedCaseInsensitiveContains(query)
            || card.jobTitle.localizedCaseInsensitiveContains(query)
            || card.company.localizedCaseInsensitiveContains(query)
            || card.bio.localizedCaseInsensitiveContains(query)
            || card.tags.contains { $0.rawValue.localizedCaseInsensitiveContains(query) }
    }

    private func distanceMeters(to card: BusinessCard) -> Double {
        let from = CLLocation(latitude: userLocation.latitude, longitude: userLocation.longitude)
        let to = CLLocation(latitude: card.coordinate.latitude, longitude: card.coordinate.longitude)
        return from.distance(from: to)
    }

    private func distanceText(for card: BusinessCard) -> String {
        String(format: "%.1f miles away", distanceMeters(to: card) / 1609.344)
    }

    private var userLocationLabel: String {
        if userLocation.latitude == AppConfig.defaultLocation.latitude,
           userLocation.longitude == AppConfig.defaultLocation.longitude {
            return AppConfig.defaultLocationName
        }
        return String(format: "%.4f, %.4f", userLocation.latitude, userLocation.longitude)
    }

    var body: some View {
        VStack(spacing: 0) {
            modeToggle
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 12)

            setLocationBar
                .padding(.horizontal, 20)
                .padding(.bottom, 12)

            switch mode {
            case .list:
                listContent
            case .map:
                mapContent
            }
        }
        .background(Color.appBackground)
        .navigationTitle(title)
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .searchable(text: $searchText, prompt: "Search people, e.g. \"photographer\"")
        .searchSuggestions {
            filterDropdown
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
        }
        .onChange(of: selectedTags) { _, _ in reconcileSelection() }
        .onChange(of: availableNowOnly) { _, _ in reconcileSelection() }
        .onChange(of: openToWorkOnly) { _, _ in reconcileSelection() }
        .onAppear {
            if selectedTags.isEmpty {
                if let filterTag {
                    selectedTags = [filterTag]
                } else {
                    selectedTags = Set(CardTag.allCases)
                }
            }
            selected = filteredCards.first
        }
        .sheet(item: $sheetCard) { card in
            CardDetailSheet(
                card: card,
                onChoose: onChoose.map { callback in
                    { chosen in
                        callback(chosen)
                        showChosenConfirmation = true
                    }
                }
            )
        }
        .alert("Linked to your goal", isPresented: $showChosenConfirmation) {
            Button("OK") { dismiss() }
        }
        .sheet(isPresented: $showSetLocation) {
            SetLocationSheet(coordinate: $userLocation)
        }
    }

    private func reconcileSelection() {
        if let current = selected, !filteredCards.contains(current) {
            selected = filteredCards.first
        }
    }

    // MARK: Location bar

    private var setLocationBar: some View {
        Button {
            showSetLocation = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "location.fill")
                    .font(.footnote)
                    .foregroundStyle(Color.brandPrimary)
                Text("Distances from: \(userLocationLabel)")
                    .font(.appCaption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Text("Change")
                    .font(.appCaption.weight(.semibold))
                    .foregroundStyle(Color.brandPrimary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.appCard)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: Filters

    private var filterDropdown: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Filters")
                    .font(.appHeadline)
                Spacer()
                Button("Reset") {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        selectedTags = Set(CardTag.allCases)
                        availableNowOnly = false
                        openToWorkOnly = false
                    }
                }
                .font(.appCaption.weight(.semibold))
                .foregroundStyle(Color.brandPrimary)
            }

            filterGroup(title: "Tags") {
                ForEach(Array(CardTag.allCases.enumerated()), id: \.offset) { index, tag in
                    ChecklistRow(
                        label: tag.rawValue,
                        sublabel: nil,
                        isChecked: selectedTags.contains(tag),
                        shape: .square,
                        tint: tag.color,
                        strikethroughWhenChecked: false
                    ) {
                        toggleTag(tag)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    if index < CardTag.allCases.count - 1 {
                        Divider().padding(.leading, 44)
                    }
                }
            }

            filterGroup(title: "More Filters") {
                ChecklistRow(
                    label: "Available now",
                    sublabel: nil,
                    isChecked: availableNowOnly,
                    shape: .square,
                    strikethroughWhenChecked: false
                ) {
                    availableNowOnly.toggle()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                Divider().padding(.leading, 44)
                ChecklistRow(
                    label: "Open to work",
                    sublabel: nil,
                    isChecked: openToWorkOnly,
                    shape: .square,
                    strikethroughWhenChecked: false
                ) {
                    openToWorkOnly.toggle()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
            }
        }
        .padding(16)
    }

    private func toggleTag(_ tag: CardTag) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
    }

    @ViewBuilder
    private func filterGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.appCaption.weight(.semibold))
                .foregroundStyle(.secondary)
            VStack(spacing: 0) {
                content()
            }
            .background(Color.appCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: Mode toggle

    private var modeToggle: some View {
        HStack(spacing: 8) {
            ForEach(PeopleViewMode.allCases, id: \.self) { m in
                modePill(m)
            }
        }
    }

    private func modePill(_ m: PeopleViewMode) -> some View {
        let isSelected = mode == m
        return Button {
            withAnimation(.easeInOut(duration: 0.15)) { mode = m }
        } label: {
            Text(m.rawValue)
                .font(.appBodyMedium.weight(.semibold))
                .foregroundStyle(isSelected ? Color.brandOnPrimary : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isSelected ? Color.brandPrimary : Color.appCard)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: List / Map

    private var listContent: some View {
        Group {
            if filteredCards.isEmpty {
                emptyFilterState
                    .padding(.horizontal, 20)
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(filteredCards) { card in
                            Button {
                                sheetCard = card
                            } label: {
                                PersonRow(card: card, distanceText: distanceText(for: card))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            }
        }
    }

    private var mapContent: some View {
        ZStack(alignment: .bottom) {
            Map(position: $cameraPosition, selection: $selected) {
                ForEach(filteredCards) { card in
                    Marker(card.fullName, systemImage: card.primaryTag.iconSystemName, coordinate: card.coordinate)
                        .tint(card.primaryTag.color)
                        .tag(card)
                }
                UserAnnotation()
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }

            if let selected {
                Button {
                    sheetCard = selected
                } label: {
                    PersonDock(card: selected, distanceText: distanceText(for: selected))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if filteredCards.isEmpty {
                emptyFilterState
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selected)
    }

    private var emptyFilterState: some View {
        VStack(spacing: 8) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            Text("No one matches your filters")
                .font(.appBody)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Rows

/// Shared availability badges.
private struct AvailabilityBadges: View {
    let card: BusinessCard

    var body: some View {
        HStack(spacing: 6) {
            if card.isAvailableNow {
                StatusBadge(text: "Available Now", color: .brandSuccess)
            }
            if card.isOpenToWork {
                StatusBadge(text: "Open to Work", color: .brandSecondary)
            }
        }
    }
}

private struct PersonRow: View {
    let card: BusinessCard
    let distanceText: String

    var body: some View {
        AppCard {
            HStack(alignment: .top, spacing: 12) {
                AvatarView(initials: card.initials, color: card.primaryTag.color, size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.fullName)
                        .font(.appHeadline)
                    Text(card.company.isEmpty ? card.jobTitle : "\(card.jobTitle) · \(card.company)")
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                    Text(distanceText)
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                    AvailabilityBadges(card: card)
                        .padding(.top, 2)
                    TagChipRow(tags: card.tags)
                        .padding(.top, 2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

private struct PersonDock: View {
    let card: BusinessCard
    let distanceText: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AvatarView(initials: card.initials, color: card.primaryTag.color, size: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(card.fullName)
                    .font(.appHeadline)
                Text(card.jobTitle)
                    .font(.appCaption)
                    .foregroundStyle(.secondary)
                Text(distanceText)
                    .font(.appCaption)
                    .foregroundStyle(.secondary)
                AvailabilityBadges(card: card)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Detail sheet

/// Full card with contact actions. Opened from a list row or map dock.
struct CardDetailSheet: View {
    let card: BusinessCard
    /// When set, shows "Choose This Person" (used when linking to a Goal).
    var onChoose: ((BusinessCard) -> Void)? = nil

    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @State private var showChooseConfirmation = false
    // TODO: persist saved cards (SwiftData, CloudKit, your backend...).
    @State private var isSaved = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    BusinessCardView(card: card)

                    AvailabilityBadges(card: card)

                    if !card.bio.isEmpty {
                        AppCard {
                            Text("About")
                                .font(.appHeadline)
                            Text(card.bio)
                                .font(.appBody)
                                .foregroundStyle(.secondary)
                        }
                    }

                    actionButtons
                }
                .padding(20)
            }
            .background(Color.appBackground)
            .navigationTitle(card.fullName)
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { isSaved.toggle() }
                    } label: {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    }
                    .accessibilityLabel(isSaved ? "Remove saved card" : "Save card")
                }
            }
            .confirmationDialog("Link this person to your goal?", isPresented: $showChooseConfirmation, titleVisibility: .visible) {
                Button("Choose \(card.fullName)") {
                    onChoose?(card)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            if onChoose != nil {
                Button {
                    showChooseConfirmation = true
                } label: {
                    Label("Choose This Person", systemImage: "checkmark.circle.fill")
                }
                .buttonStyle(PrimaryButtonStyle())
            }

            ShareLink(item: card.shareText) {
                Label("Share Card", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(onChoose == nil ? AnyButtonStyle(PrimaryButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))

            HStack(spacing: 12) {
                if let phoneURL = card.phoneURL {
                    Button {
                        openURL(phoneURL)
                    } label: {
                        Label("Call", systemImage: "phone.fill")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                if let emailURL = card.emailURL {
                    Button {
                        openURL(emailURL)
                    } label: {
                        Label("Email", systemImage: "envelope.fill")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }

            if let websiteURL = card.websiteURL {
                Button {
                    openURL(websiteURL)
                } label: {
                    Label("Visit Website", systemImage: "safari")
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
    }
}

/// Type-erased ButtonStyle so one button can switch styles conditionally.
struct AnyButtonStyle: ButtonStyle {
    private let makeBodyClosure: (ButtonStyleConfiguration) -> AnyView

    init<S: ButtonStyle>(_ style: S) {
        makeBodyClosure = { AnyView(style.makeBody(configuration: $0)) }
    }

    func makeBody(configuration: Configuration) -> some View {
        makeBodyClosure(configuration)
    }
}

// MARK: - Set location

/// Tap anywhere on the map to set where distances are measured from.
private struct SetLocationSheet: View {
    @Binding var coordinate: CLLocationCoordinate2D

    @Environment(\.dismiss) private var dismiss
    @State private var draftCoordinate: CLLocationCoordinate2D
    @State private var cameraPosition: MapCameraPosition

    init(coordinate: Binding<CLLocationCoordinate2D>) {
        _coordinate = coordinate
        let start = coordinate.wrappedValue
        _draftCoordinate = State(initialValue: start)
        _cameraPosition = State(initialValue: .region(
            MKCoordinateRegion(center: start, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
        ))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Tap anywhere on the map to set your location")
                    .font(.appCaption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)

                MapReader { proxy in
                    Map(position: $cameraPosition) {
                        Marker("My Location", coordinate: draftCoordinate)
                            .tint(Color.brandPrimary)
                    }
                    .onTapGesture { screenPoint in
                        if let newCoordinate = proxy.convert(screenPoint, from: .local) {
                            draftCoordinate = newCoordinate
                        }
                    }
                }

                Button {
                    draftCoordinate = AppConfig.defaultLocation
                    cameraPosition = .region(
                        MKCoordinateRegion(center: AppConfig.defaultLocation, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
                    )
                } label: {
                    Label("Reset to \(AppConfig.defaultLocationName)", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(SecondaryButtonStyle())
                .padding(16)
            }
            .background(Color.appBackground)
            .navigationTitle("Set My Location")
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Use This Location") {
                        coordinate = draftCoordinate
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        MapView(title: "Nearby")
    }
}
