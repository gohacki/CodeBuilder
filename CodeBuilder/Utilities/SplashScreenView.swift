//
//  SplashScreenView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/24/24.
//

import SwiftUI

struct SplashScreenView: View {
    @State private var isActive = false // tracks whether to transition to the main content view

    var body: some View {
        if isActive {
            ContentView() // transition to the main content view
        } else {
            VStack {
                // displays the app's logo
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                    .clipShape(.rect(cornerRadius: 40))

                // displays the app's title
                Text("CodeBuilder")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity) // centers content
            .applyBackgroundGradient()
            .task {
                // transitions to the main content view after 2 seconds
                try? await Task.sleep(for: .seconds(2))
                withAnimation {
                    isActive = true
                }
            }
        }
    }
}

#Preview {
    SplashScreenView()
}
