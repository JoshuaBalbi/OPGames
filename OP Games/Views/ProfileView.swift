//
//  ProfileView.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/21/26.
//


import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showEditUsername = false

    @State private var showConnectionsBreakdown = false
    @State private var showBountySortBreakdown = false
    @State private var showTriviaBreakdown = false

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
                        totalGamesPlayedSection(profile)

                        expandableCard(
                            title: "Connections Breakdown",
                            isExpanded: $showConnectionsBreakdown
                        ) {
                            VStack(spacing: 10) {
                                statRow("Perfect", "\(profile.gameProgress.connections.perfectCount)")
                                statRow("1 Try", "\(profile.gameProgress.connections.oneTryCount)")
                                statRow("2 Tries", "\(profile.gameProgress.connections.twoTryCount)")
                                statRow("3 Tries", "\(profile.gameProgress.connections.threeTryCount)")
                                statRow("Failed", "\(profile.gameProgress.connections.failedCount)")
                            }
                        }

                        expandableCard(
                            title: "Bounty Sort Breakdown",
                            isExpanded: $showBountySortBreakdown
                        ) {
                            VStack(spacing: 10) {
                                statRow("Perfect Orders", "\(profile.gameProgress.bountyOrder.perfectOrderCount)")
                                statRow("Total Played", "\(profile.gameProgress.bountyOrder.totalPlayed)")
                                statRow("Current Streak", "\(profile.gameProgress.bountyOrder.currentStreak)")
                            }
                        }

                        expandableCard(
                            title: "Trivia Breakdown",
                            isExpanded: $showTriviaBreakdown
                        ) {
                            VStack(spacing: 10) {
                                statRow("10 / 10", "\(profile.gameProgress.trivia.tenOutOfTenCount)")
                                statRow("9 / 10", "\(profile.gameProgress.trivia.nineOutOfTenCount)")
                                statRow("8 / 10", "\(profile.gameProgress.trivia.eightOutOfTenCount)")
                                statRow("7 / 10", "\(profile.gameProgress.trivia.sevenOutOfTenCount)")
                                statRow("6 / 10", "\(profile.gameProgress.trivia.sixOutOfTenCount)")
                                statRow("5 / 10", "\(profile.gameProgress.trivia.fiveOutOfTenCount)")
                                statRow("4 / 10", "\(profile.gameProgress.trivia.fourOutOfTenCount)")
                                statRow("3 / 10", "\(profile.gameProgress.trivia.threeOutOfTenCount)")
                                statRow("2 / 10", "\(profile.gameProgress.trivia.twoOutOfTenCount)")
                                statRow("1 / 10", "\(profile.gameProgress.trivia.oneOutOfTenCount)")
                                statRow("0 / 10", "\(profile.gameProgress.trivia.zeroOutOfTenCount)")
                            }
                        }

                        crewSection(profile)
                        achievementsSection(profile)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
                }
            } else {
                VStack(spacing: 12) {
                    Text(viewModel.errorMessage.isEmpty ? "Could not load profile." : viewModel.errorMessage)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    Button("Retry") {
                        Task {
                            await viewModel.loadProfile()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadProfile()
        }
        .alert("Edit Username", isPresented: $showEditUsername) {
            TextField("Username", text: $viewModel.usernameDraft)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            Button("Cancel", role: .cancel) { }

            Button(viewModel.isSavingUsername ? "Saving..." : "Save") {
                Task {
                    await viewModel.updateUsername()
                }
            }
            .disabled(viewModel.isSavingUsername)
        } message: {
            Text("Choose a unique username for your pirate profile.")
        }
    }

    // MARK: - Sections

    private func header(_ profile: UserProfile) -> some View {
        VStack(spacing: 12) {
            avatar

            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text(profile.username)
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Button {
                        showEditUsername = true
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Color.yellow)
                    }
                }

                if let favorite = viewModel.favoriteCharacterDisplayName,
                   !favorite.isEmpty {
                    Text("Captain: \(favorite)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.yellow.opacity(0.95))
                }

                Text(profile.email)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.75))
            }

            if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var avatar: some View {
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
                        defaultAvatar
                    @unknown default:
                        defaultAvatar
                    }
                }
            } else {
                defaultAvatar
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

    private var defaultAvatar: some View {
        Circle()
            .fill(Color.white.opacity(0.10))
            .overlay(
                Image(systemName: "person.fill")
                    .font(.system(size: 38, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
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

    private func totalGamesPlayedSection(_ profile: UserProfile) -> some View {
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

    private func crewSection(_ profile: UserProfile) -> some View {
        profileCard(title: "Current Crew") {
            if profile.currentCrewCharacterIDs.isEmpty {
                Text("No crew has been set yet.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.75))
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
                    ForEach(profile.currentCrewCharacterIDs, id: \.self) { crewID in
                        Text(crewID)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.08))
                            )
                    }
                }
            }
        }
    }

    private func achievementsSection(_ profile: UserProfile) -> some View {
        profileCard(title: "Achievements") {
            if profile.achievements.isEmpty {
                Text("Achievements coming soon.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.75))
            } else {
                VStack(spacing: 10) {
                    ForEach(profile.achievements) { achievement in
                        HStack(spacing: 10) {
                            Image(systemName: achievement.unlocked ? "checkmark.seal.fill" : "lock.fill")
                                .foregroundStyle(achievement.unlocked ? Color.yellow : Color.gray)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(achievement.title)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(.white)

                                Text(achievement.description)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(Color.white.opacity(0.72))
                            }

                            Spacer()
                        }
                    }
                }
            }
        }
    }

    // MARK: - Reusable UI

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
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.2)
        )
    }

    private func expandableCard<Content: View>(
        title: String,
        isExpanded: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.22)) {
                    isExpanded.wrappedValue.toggle()
                }
            } label: {
                HStack {
                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)

                    Spacer()

                    Image(systemName: isExpanded.wrappedValue ? "chevron.up" : "chevron.down")
                        .foregroundStyle(Color.yellow)
                }
                .padding(16)
            }
            .buttonStyle(.plain)

            if isExpanded.wrappedValue {
                VStack(alignment: .leading, spacing: 10) {
                    Divider().overlay(Color.white.opacity(0.10))
                    content()
                        .padding(.top, 12)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.2)
        )
    }

    private func statRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.78))

            Spacer()

            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
        }
    }

    private func scoreBlock(title: String, rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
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
                colors: [Color.yellow.opacity(0.08), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()

            PiratePatternOverlay()
                .ignoresSafeArea()
                .opacity(0.14)
        }
    }
}
