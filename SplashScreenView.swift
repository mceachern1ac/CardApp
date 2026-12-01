//
//  SplashScreenView.swift
//  CardAppTemplate
//
//  Launch moment: a logo tile fades and scales in on a dark backdrop, the
//  background lifts to light, and the logo gives a little double "pop".
//  Replace `logoArt` with your own artwork (an Image asset, or a vector
//  path via `svgPath(_:)` in SVGPath.swift).
//

import SwiftUI

struct SplashScreenView: View {
    var onFinished: () -> Void = {}

    @State private var backgroundIsLight = false
    @State private var logoOpacity: Double = 0
    @State private var logoScale: CGFloat = 0.82
    @State private var pulseScale: CGFloat = 1.0
    @State private var glyphOpacity: Double = 0
    @State private var wordmarkOpacity: Double = 0

    private let darkBackground = Color(hex: "0D0D0D")
    private let lightBackground = Color(hex: "F2F2F2")
    private let logoSize: CGFloat = 150

    var body: some View {
        ZStack {
            (backgroundIsLight ? lightBackground : darkBackground)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 1.2), value: backgroundIsLight)

            VStack(spacing: 28) {
                Spacer()

                logoArt
                    .scaleEffect(logoScale * pulseScale)
                    .opacity(logoOpacity)

                VStack(spacing: 6) {
                    Text(AppConfig.appName)
                        .font(.appLargeTitle)
                        .foregroundStyle(backgroundIsLight ? Color(hex: "1F1F1F") : Color.white)

                    Text(AppConfig.splashSubtitle)
                        .font(.appCaption)
                        .foregroundStyle(backgroundIsLight ? Color(hex: "6B6B6B") : Color.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .opacity(wordmarkOpacity)

                Spacer()
                Spacer()
            }
            .padding()
        }
        .onAppear(perform: runSequence)
    }

    /// Placeholder logo: a dark rounded tile with a business-card glyph.
    private var logoArt: some View {
        ZStack {
            RoundedRectangle(cornerRadius: logoSize * 0.24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "3A3A3A"), Color(hex: "0A0A0A")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: logoSize, height: logoSize)

            Image(systemName: "person.text.rectangle.fill")
                .font(.system(size: logoSize * 0.42, weight: .semibold))
                .foregroundStyle(.white)
                .opacity(glyphOpacity)
        }
        .frame(width: logoSize, height: logoSize)
    }

    private func runSequence() {
        withAnimation(.easeOut(duration: 0.7)) {
            logoOpacity = 1
            logoScale = 1.0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.45)) {
            glyphOpacity = 1
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.9)) {
            wordmarkOpacity = 1
        }
        withAnimation(.easeInOut(duration: 1.3).delay(1.0)) {
            backgroundIsLight = true
        }

        pulse(after: 1.0)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.9) {
            onFinished()
        }
    }

    /// One double "pop" pulse.
    private func pulse(after delay: Double) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(.easeOut(duration: 0.12)) { pulseScale = 1.09 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.easeIn(duration: 0.12)) { pulseScale = 1.0 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeOut(duration: 0.12)) { pulseScale = 1.06 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.42) {
                withAnimation(.easeIn(duration: 0.30)) { pulseScale = 1.0 }
            }
        }
    }
}

#Preview {
    SplashScreenView()
}
