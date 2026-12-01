//
//  SuccessView.swift
//  CardAppTemplate
//
//  Encouragement screen shown after completing a step, with a "Next Step"
//  callout. Finishing a whole goal "levels up" into a bigger celebration.
//

import SwiftUI

struct SuccessView: View {
    var nextStepTitle: String
    var nextStepDetail: String
    var progress: Double // 0...1
    var isBigCompletion: Bool
    var completedTitle: String
    var onKeepGoing: () -> Void
    var onViewPlan: () -> Void

    @State private var confettiAppeared = false
    @State private var badgeAppeared = false
    @State private var animatedProgress: Double = 0
    @State private var messageIndex: Int

    init(
        nextStepTitle: String = "Next Step",
        nextStepDetail: String = "Your next step goes here.",
        progress: Double = 1.0,
        isBigCompletion: Bool = false,
        completedTitle: String = "",
        onKeepGoing: @escaping () -> Void = {},
        onViewPlan: @escaping () -> Void = {}
    ) {
        self.nextStepTitle = nextStepTitle
        self.nextStepDetail = nextStepDetail
        self.progress = progress
        self.isBigCompletion = isBigCompletion
        self.completedTitle = completedTitle
        self.onKeepGoing = onKeepGoing
        self.onViewPlan = onViewPlan
        // Picked once so the message doesn't change mid-animation.
        _messageIndex = State(initialValue: Self.progressSubheadlines.indices.randomElement() ?? 0)
    }

    // Edit these pools to match your app's voice.
    private static let progressSubheadlines: [String] = [
        "Nice — that's one step closer to your goal.",
        "Every step forward counts.",
        "Small steps add up. You're building momentum.",
        "One more thing off your list. Keep going.",
        "Progress isn't always loud, but it always counts."
    ]

    private static let completionSubheadlines: [String] = [
        "You finished every step. Amazing work!",
        "Every step, done. That takes real follow-through.",
        "You showed up for yourself, and it paid off.",
        "That's a wrap on this goal. On to the next one!",
        "Goal complete. Time to celebrate."
    ]

    private var headline: String {
        isBigCompletion ? "\(completedTitle) Complete!" : "Progress Looks Good!"
    }

    private var subheadline: String {
        let pool = isBigCompletion ? Self.completionSubheadlines : Self.progressSubheadlines
        return pool[messageIndex % pool.count]
    }

    private var backgroundColors: [Color] {
        isBigCompletion
            ? [Color.brandLight.opacity(0.7), Color.appBackground]
            : [Color.brandLight.opacity(0.35), Color.appBackground]
    }

    private var badgeSize: CGFloat { isBigCompletion ? 108 : 84 }

    var body: some View {
        ZStack {
            LinearGradient(colors: backgroundColors, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer(minLength: 40)

                badge

                VStack(spacing: 8) {
                    Text(headline)
                        .font(isBigCompletion ? .appTitle.weight(.bold) : .appLargeTitle)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                    Text(subheadline)
                        .font(.appBody)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                progressSection

                if !isBigCompletion {
                    nextStepCard
                }

                Spacer()

                VStack(spacing: 14) {
                    Button("Keep Going", action: onKeepGoing)
                        .buttonStyle(PrimaryButtonStyle(fill: isBigCompletion ? .brandAccent : .brandPrimary))

                    Button("View My Goals", action: onViewPlan)
                        .font(.appBodyMedium.weight(.semibold))
                        .foregroundStyle(Color.brandPrimary)

                    Text(AppConfig.footerQuote)
                        .font(.appQuote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 12)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }

    // MARK: - Badge + confetti

    private var badge: some View {
        ZStack {
            confetti

            Circle()
                .fill(badgeFill)
                .frame(width: badgeSize, height: badgeSize)
                .shadow(color: isBigCompletion ? Color.black.opacity(badgeAppeared ? 0.25 : 0) : .clear, radius: 20)

            Image(systemName: isBigCompletion ? "star.fill" : "checkmark")
                .font(.system(size: isBigCompletion ? 44 : 36, weight: .bold))
                .foregroundStyle(Color.brandOnPrimary)
        }
        .scaleEffect(badgeAppeared ? 1 : 0.4)
        .animation(.spring(response: isBigCompletion ? 0.7 : 0.5, dampingFraction: isBigCompletion ? 0.55 : 0.7), value: badgeAppeared)
        .onAppear { badgeAppeared = true }
    }

    private var badgeFill: AnyShapeStyle {
        isBigCompletion
            ? AnyShapeStyle(LinearGradient(colors: [.brandAccent, .brandSecondary], startPoint: .topLeading, endPoint: .bottomTrailing))
            : AnyShapeStyle(Color.brandSuccess)
    }

    private struct ConfettiSpec {
        let color: Color
        let x: CGFloat
        let y: CGFloat
        let rotation: Double
        let isCircle: Bool
        let delay: Double
        let scale: CGFloat
    }

    // Grayscale confetti — swap these for brand colors.
    private static let c1 = Color(hex: "1A1A1A")
    private static let c2 = Color(hex: "555555")
    private static let c3 = Color(hex: "8C8C8C")
    private static let c4 = Color(hex: "BDBDBD")

    private var confettiSpecs: [ConfettiSpec] {
        let base: [ConfettiSpec] = [
            .init(color: Self.c1, x: -68, y: -8, rotation: 15, isCircle: false, delay: 0.00, scale: 1),
            .init(color: Self.c2, x: 64, y: -22, rotation: -20, isCircle: true, delay: 0.05, scale: 1),
            .init(color: Self.c3, x: -54, y: 38, rotation: 35, isCircle: true, delay: 0.10, scale: 1),
            .init(color: Self.c4, x: 68, y: 34, rotation: -10, isCircle: false, delay: 0.15, scale: 1),
            .init(color: Self.c1, x: -18, y: -56, rotation: 5, isCircle: true, delay: 0.08, scale: 1),
            .init(color: Self.c2, x: 30, y: 56, rotation: 20, isCircle: false, delay: 0.18, scale: 1)
        ]
        guard isBigCompletion else { return base }
        let extra: [ConfettiSpec] = [
            .init(color: Self.c4, x: -112, y: 14, rotation: 40, isCircle: true, delay: 0.12, scale: 1.3),
            .init(color: Self.c3, x: 114, y: -12, rotation: -30, isCircle: false, delay: 0.20, scale: 1.3),
            .init(color: Self.c1, x: -46, y: 94, rotation: -45, isCircle: false, delay: 0.24, scale: 1.4),
            .init(color: Self.c2, x: 52, y: -98, rotation: 25, isCircle: true, delay: 0.02, scale: 1.2),
            .init(color: Self.c1, x: 100, y: 62, rotation: 60, isCircle: true, delay: 0.28, scale: 1.2),
            .init(color: Self.c2, x: -98, y: -62, rotation: -60, isCircle: false, delay: 0.06, scale: 1.3),
            .init(color: Self.c3, x: 4, y: -110, rotation: 10, isCircle: false, delay: 0.16, scale: 1.2),
            .init(color: Self.c4, x: -4, y: 110, rotation: -15, isCircle: true, delay: 0.30, scale: 1.3),
            .init(color: Self.c1, x: -132, y: -32, rotation: 80, isCircle: false, delay: 0.10, scale: 1.1),
            .init(color: Self.c2, x: 132, y: 32, rotation: -80, isCircle: true, delay: 0.26, scale: 1.1)
        ]
        return base + extra
    }

    private var confetti: some View {
        ZStack {
            ForEach(Array(confettiSpecs.enumerated()), id: \.offset) { _, spec in
                confettiPiece(spec)
            }
        }
        .onAppear {
            withAnimation(.spring(response: isBigCompletion ? 0.8 : 0.55, dampingFraction: isBigCompletion ? 0.5 : 0.6)) {
                confettiAppeared = true
            }
        }
    }

    private func confettiPiece(_ spec: ConfettiSpec) -> some View {
        Group {
            if spec.isCircle {
                Circle().fill(spec.color).frame(width: 8 * spec.scale, height: 8 * spec.scale)
            } else {
                RoundedRectangle(cornerRadius: 2, style: .continuous).fill(spec.color).frame(width: 10 * spec.scale, height: 6 * spec.scale)
            }
        }
        .rotationEffect(.degrees(confettiAppeared ? spec.rotation + (isBigCompletion ? 540 : 180) : spec.rotation))
        .offset(x: confettiAppeared ? spec.x : spec.x * 0.15, y: confettiAppeared ? spec.y : spec.y * 0.15 - 24)
        .opacity(confettiAppeared ? 1 : 0)
        .scaleEffect(confettiAppeared ? spec.scale : 0.4)
        .animation(
            .spring(response: isBigCompletion ? 0.85 : 0.6, dampingFraction: isBigCompletion ? 0.5 : 0.55).delay(spec.delay),
            value: confettiAppeared
        )
    }

    // MARK: - Progress + next step

    private var progressSection: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Goal Progress")
                    .font(.appCaption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int((animatedProgress * 100).rounded()))%")
                    .font(.appCaption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            AppProgressBar(progress: animatedProgress, fillColor: isBigCompletion ? .brandAccent : .brandSuccess)
        }
        .padding(.horizontal, 24)
        .onAppear {
            withAnimation(.easeOut(duration: 0.7).delay(0.15)) {
                animatedProgress = progress
            }
        }
    }

    private var nextStepCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.brandPrimary.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: "arrow.right.circle.fill")
                    .foregroundStyle(Color.brandPrimary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(nextStepTitle)
                    .font(.appCaption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(nextStepDetail)
                    .font(.appBodyMedium)
                    .foregroundStyle(.primary)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 24)
    }
}

#Preview {
    SuccessView(progress: 0.5)
}

#Preview("Big Completion") {
    SuccessView(progress: 1.0, isBigCompletion: true, completedTitle: "Complete Your Card")
}
