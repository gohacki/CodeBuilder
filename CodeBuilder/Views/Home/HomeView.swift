import SwiftUI

struct HomeView: View {
    @Environment(UserStatsViewModel.self) private var userStatsViewModel
    @State private var path = NavigationPath() // handles navigation within the view

    var body: some View {
        NavigationStack(path: $path) { // navigation container
            ScrollView {
                VStack(spacing: 20) {
                    ProfileHeaderView()

                    AutoScroller(path: $path) // carousel for navigation shortcuts

                    // progress cards section
                    VStack(spacing: 16) {
                        Text("Your Progress")
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)

                        HStack(spacing: 16) {
                            ProgressCardView(
                                title: "Problems Solved",
                                value: "\(userStatsViewModel.problemsSolved)",
                                iconName: "checkmark.seal.fill",
                                iconColor: .green
                            )
                            ProgressCardView(
                                title: "Lessons Completed",
                                value: "0", // update dynamically when lessons are tracked
                                iconName: "book.fill",
                                iconColor: .orange
                            )
                            ProgressCardView(
                                title: "Resume Tips Read",
                                value: "0", // update dynamically when resume tips are tracked
                                iconName: "briefcase.fill",
                                iconColor: .purple
                            )
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationDestination(for: TabDestination.self) { destination in
                switch destination {
                case .problems:
                    ProblemsView()
                case .learning:
                    LearningView()
                case .resumeTips:
                    ResumeView()
                }
            }
            .applyBackgroundGradient()
        }
    }
}

// profile header for the signed-in user
struct ProfileHeaderView: View {
    @Environment(AuthViewModel.self) private var authViewModel

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "person.fill")
                .resizable()
                .frame(width: 50, height: 50)
                .foregroundStyle(.blue)

            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome, \(authViewModel.displayName ?? "No Name")!")
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                Text("Ready to continue learning?")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .padding(.horizontal)
    }
}

// reusable progress card
struct ProgressCardView: View {
    var title: String
    var value: String
    var iconName: String
    var iconColor: Color
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: iconName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 30)
                .foregroundStyle(.white)
                .padding()
                .background(iconColor)
                .clipShape(Circle())

            Text(value)
                .font(.title2.bold())
                .foregroundStyle(.primary)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBackground)
                .shadow(
                    color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.1),
                    radius: 8, x: 0, y: 4
                )
        )
    }
}

#Preview {
    HomeView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
        .environment(ProblemsData())
}
