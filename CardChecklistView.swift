//
//  CardChecklistView.swift
//  CardAppTemplate
//
//  "Complete Your Card" — a checklist of what a strong business card
//  includes, with an "Add a Photo" action pinned below.
//

import SwiftUI

struct CardChecklistView: View {
    @State private var items: [CardChecklistItem] = SampleData.cardChecklist
    @State private var showingAddOptions = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                checklistCard
                addPhotoRow
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.appBackground)
        .navigationTitle(AppConfig.appName)
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .confirmationDialog("Add a Photo", isPresented: $showingAddOptions, titleVisibility: .visible) {
            Button("Take Photo") { /* TODO: wire to camera capture */ }
            Button("Choose from Library") { /* TODO: wire to PhotosPicker */ }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Complete Your Card")
                .font(.appLargeTitle)
            Text("Cards with these details get saved more often. Check off what you've added.")
                .font(.appBody)
                .foregroundStyle(.secondary)
        }
    }

    private var checklistCard: some View {
        VStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { index in
                ChecklistRow(
                    label: items[index].title,
                    sublabel: items[index].subtitle,
                    isChecked: items[index].isDone,
                    shape: .square,
                    tint: .brandSuccess
                ) {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        items[index].isDone.toggle()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                if index < items.count - 1 {
                    Divider().padding(.leading, 16)
                }
            }
        }
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var addPhotoRow: some View {
        Button {
            showingAddOptions = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.brandPrimary.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: "camera.fill")
                        .foregroundStyle(Color.brandPrimary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Add a Photo")
                        .font(.appBodyMedium.weight(.semibold))
                        .foregroundStyle(Color.brandPrimary)
                    Text("Take a photo or choose one from your library")
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color.brandPrimary.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        CardChecklistView()
    }
}
