//
//  FriendProfileView.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/21/26.
//

import SwiftUI

struct FriendProfileView: View {
    let username: String
    @StateObject private var viewModel = FriendProfileViewModel()

    var body: some View {
        ZStack {
            background

            if viewModel.isLoading {
                ProgressView()
                    .tint(.white)
            } else if let profile = viewModel.profile {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        header(profile)
                        quickStats(profile)
                        bestScoresSection(profile)
                        streaksSection(profile)
                        gameStatsSection(profile)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
                }
            } else {
                VStack(spacing: 12) {
                    Text(viewModel.errorMessage.isEmpty ? "User not found." : viewModel.errorMessage)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    Button("Retry") {
                        Task { await viewModel.load(username: username) }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                }
                .padding()
            }
        }
        .navigationTitle("\(username)'s Profile")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load(username: username)
        }
    }

    private func header(_ profile: UserProfile) -> some View {
        VStack(spacing: 12) {
            avatar(for: profile.username)

            VStack(spacing: 6) {
                Text(profile.username)
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                if let favorite = viewModel.favoriteCharacterDisplayName,
                   !favorite.isEmpty {
                    Text("Captain: \(favorite)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.yellow.opacity(0.95))
                } else {
                    Text("Pirate Profile")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.75))
                }
            }
        }
    }

    private func avatar(for username: String) -> some View {
        Group {
            if let imageURL = viewModel.favoriteCharacterImageURL,
               let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.10))
                            ProgressView()
                                .tint(.white)
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        defaultAvatar(for: username)
                    @unknown default:
                        defaultAvatar(for: username)
                    }
                }
            } else {
                defaultAvatar(for: username)
            }
        }
        .frame(width: 114, height: 114)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(Color.yellow.opacity(0.85), lineWidth: 3)
        )
        .shadow(color: .black.opacity(0.25), radius: 10, y: 5)
    }

    private func defaultAvatar(for username: String) -> some View {
        Circle()
            .fill(Color.white.opacity(0.10))
            .frame(width: 114, height: 114)
            .overlay(
                Text(String(username.prefix(1)).uppercased())
                    .font(.system(size: 38, weight: .heavy))
                    .foregroundStyle(Color.yellow)
            )
    }

    private func quickStats(_ profile: UserProfile) -> some View {
        HStack(spacing: 12) {
            quickStatCard(title: "Coins", value: "\(profile.coins)", icon: "bitcoinsign.circle.fill")
            quickStatCard(title: "Collected", value: "\(profile.totalCharactersCollected)", icon: "shippingbox.fill")
            quickStatCard(title: "Friends", value: "\(profile.friends.accepted.count)", icon: "person.2.fill")
        }
    }

    private func bestScoresSection(_ profile: UserProfile) -> some View {
        profileCard(title: "Best Scores") {
            VStack(spacing: 10) {
                scoreBlock(
                    title: "Bounty Challenge",
                    rows: [
                        ("All Time", viewModel.bountyDisplay(profile.highScores.bounty.allTime)),
                        ("Daily", viewModel.bountyDisplay(profile.highScores.bounty.daily)),
                        ("Weekly", viewModel.bountyDisplay(profile.highScores.bounty.weekly)),
                        ("Yearly", viewModel.bountyDisplay(profile.highScores.bounty.monthly))
                    ]
                )

                Divider().overlay(Color.white.opacity(0.10))

                scoreBlock(
                    title: "Crew Challenge",
                    rows: [
                        ("All Time", viewModel.crewDisplay(profile.highScores.crew.allTime)),
                        ("Daily", viewModel.crewDisplay(profile.highScores.crew.daily)),
                        ("Weekly", viewModel.crewDisplay(profile.highScores.crew.weekly)),
                        ("Yearly", viewModel.crewDisplay(profile.highScores.crew.monthly))
                    ]
                )
            }
        }
    }

    private func streaksSection(_ profile: UserProfile) -> some View {
        profileCard(title: "Streaks") {
            VStack(spacing: 10) {
                statRow("Connections", "\(profile.gameProgress.connections.currentStreak)")
                statRow("Bounty Challenge", "\(profile.gameProgress.bountyChallenge.currentStreak)")
                statRow("Bounty Sort", "\(profile.gameProgress.bountyOrder.currentStreak)")
                statRow("Trivia", "\(profile.gameProgress.trivia.currentStreak)")
                statRow("Crew Challenge", "\(profile.gameProgress.crewChallenge.currentStreak)")
            }
        }
    }

    private func gameStatsSection(_ profile: UserProfile) -> some View {
        profileCard(title: "Total Games Played") {
            VStack(spacing: 10) {
                statRow("Connections", "\(profile.gameProgress.connections.totalPlayed)")
                statRow("Bounty Challenge", "\(profile.gameProgress.bountyChallenge.totalPlayed)")
                statRow("Bounty Sort", "\(profile.gameProgress.bountyOrder.totalPlayed)")
                statRow("Trivia", "\(profile.gameProgress.trivia.totalPlayed)")
                statRow("Crew Challenge", "\(profile.gameProgress.crewChallenge.totalPlayed)")
            }
        }
    }

    private func quickStatCard(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.yellow)

            Text(value)
                .font(.system(size: 20, weight: .heavy))
                .foregroundStyle(.white)

            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.72))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.3)
        )
    }

    private func profileCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 20, weight: .heavy))
                .foregroundStyle(.white)

            content()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.5)
        )
    }

    private func statRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)

            Spacer()

            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.yellow)
        }
    }

    private func scoreBlock(title: String, rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.yellow)

            ForEach(rows, id: \.0) { row in
                statRow(row.0, row.1)
            }
        }
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.09, blue: 0.18),
                    Color(red: 0.18, green: 0.10, blue: 0.28),
                    Color(red: 0.10, green: 0.10, blue: 0.16)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Color.yellow.opacity(0.08),
                    .clear
                ],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()
        }
    }
}
