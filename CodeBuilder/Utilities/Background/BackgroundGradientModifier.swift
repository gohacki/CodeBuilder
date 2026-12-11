//
//  BackgroundGradientModifier.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/24/24.
//

import SwiftUI

extension LinearGradient {
    /// The app's blue-to-purple background.
    static let appBackground = LinearGradient(
        colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct BackgroundGradientModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient.appBackground
                    .ignoresSafeArea()
            )
    }
}

extension View {
    func applyBackgroundGradient() -> some View {
        modifier(BackgroundGradientModifier())
    }
}
